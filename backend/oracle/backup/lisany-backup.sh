#!/usr/bin/env bash
# Lisany DB yedəyi: pg_dump → age (yalnız public açar) → Oracle Object Storage (PAR URL, curl -T).
#
#   sudo lisany-backup            # yedək al + yüklənməmişləri yüklə + köhnələri sil
#   sudo lisany-backup --check    # yalnız vəziyyət (son yedək neçə saat əvvəl)
#
# Konfiqurasiya: /etc/lisany/backup.env (root, 600) — bax backup.env.example və README.md.
# Serverdə şifrəni açan açar YOXDUR: yedəyi yalnız private açarı olan (istifadəçi) aça bilir.
# Açıq mətn (dump, .env) yalnız iş qovluğunda, 077 umask ilə və trap ilə silinir.
#
# Saxlama: lokalda ən yeni 14 gündəlik + 4 həftəlik (sayla); Object Storage-da bucket-in
# lifecycle qaydaları (`daily/` 15 gün, `weekly/` 29 gün) — PAR yalnız yazır, silə bilmir.
set -euo pipefail
umask 077

ENV_FILE="${LISANY_BACKUP_ENV:-/etc/lisany/backup.env}"
# shellcheck source=/dev/null
[[ -f "$ENV_FILE" ]] && . "$ENV_FILE"

STACK_DIR="${STACK_DIR:-/opt/lisany}"
BACKUP_DIR="${BACKUP_DIR:-/var/backups/lisany}"
AGE_RECIPIENTS="${AGE_RECIPIENTS:-/etc/lisany/backup-recipients.txt}"
KEEP_DAILY="${KEEP_DAILY:-14}"
KEEP_WEEKLY="${KEEP_WEEKLY:-4}"
WEEKLY_DAY="${WEEKLY_DAY:-7}"           # date +%u: 1 = bazar ertəsi … 7 = bazar
BACKUP_PAR_URL="${BACKUP_PAR_URL:-}"     # boşdursa yalnız lokal yedək (xəbərdarlıqla)
BACKUP_PING_URL="${BACKUP_PING_URL:-}"   # istəyə bağlı: uğurda GET, xətada <url>/fail
STALE_HOURS="${STALE_HOURS:-30}"
# Sınaq üçün: dump əmrini əvəz etmək (README → «Lokal quru sınaq»). Serverdə boş qalır.
DUMP_CMD="${LISANY_BACKUP_DUMP_CMD:-}"
ROLES_CMD="${LISANY_BACKUP_ROLES_CMD:-}"
LIST_CMD="${LISANY_BACKUP_LIST_CMD:-}"

log() { printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }

ping_url() { # $1 = "" və ya "/fail"; URL heç vaxt loga yazılmır
  [[ -n "$BACKUP_PING_URL" ]] || return 0
  curl -fsS -m 20 --retry 2 -o /dev/null "${BACKUP_PING_URL%/}$1" || true
}

fail() {
  log "XƏTA: $*"
  ping_url /fail
  exit 1
}

mkdir -p "$BACKUP_DIR/daily" "$BACKUP_DIR/weekly"
chmod 700 "$BACKUP_DIR"

newest() { find "$BACKUP_DIR/daily" -maxdepth 1 -name 'lisany-db-*.tar.age' | sort | tail -1; }

if [[ "${1:-}" == "--check" ]]; then
  f="$(newest)"
  [[ -n "$f" ]] || { log "hələ yedək yoxdur ($BACKUP_DIR/daily)"; exit 1; }
  age_h=$(( ( $(date +%s) - $(stat -c %Y "$f" 2>/dev/null || stat -f %m "$f") ) / 3600 ))
  pending=$(find "$BACKUP_DIR/daily" "$BACKUP_DIR/weekly" -maxdepth 1 -name '*.tar.age' \
    | while read -r x; do [[ -e "$x.uploaded" ]] || echo "$x"; done | wc -l | tr -d ' ')
  log "son yedək: $(basename "$f") ($age_h saat əvvəl), yüklənməmiş: $pending"
  [[ $age_h -le $STALE_HOURS && $pending -eq 0 ]]
  exit
fi

# Eyni anda iki işləmə olmasın (timer + əl ilə).
if command -v flock >/dev/null; then
  exec 9>"$BACKUP_DIR/.lock"
  flock -n 9 || fail "başqa yedək işləyir"
fi

command -v age >/dev/null || fail "age quraşdırılmayıb (sudo apt install age)"
[[ -s "$AGE_RECIPIENTS" ]] || fail "public açar faylı yoxdur: $AGE_RECIPIENTS"
grep -q '^age1' "$AGE_RECIPIENTS" || fail "$AGE_RECIPIENTS-də age1… public açarı yoxdur"
if grep -q 'AGE-SECRET-KEY' "$AGE_RECIPIENTS"; then
  fail "$AGE_RECIPIENTS-də PRIVATE açar var — serverdə yalnız public açar (age1…) olmalıdır"
fi

compose() { (cd "$STACK_DIR" && docker compose -p lisany "$@"); }

# ── 1. Dump ──────────────────────────────────────────────────────────────────
STAMP="$(date '+%Y-%m-%d')"
NAME="lisany-db-$STAMP.tar.age"
OUT="$BACKUP_DIR/daily/$NAME"
WORK="$(mktemp -d "$BACKUP_DIR/.work.XXXXXX")"
trap 'rm -rf "$WORK" "$OUT.partial"' EXIT

if [[ -e "$OUT" ]]; then
  log "bu günün yedəyi artıq var: $NAME (yalnız yükləmə/təmizlik)"
else
  log "dump: postgres bazası (supabase_admin, custom format)"
  if [[ -n "$DUMP_CMD" ]]; then
    bash -c "$DUMP_CMD" > "$WORK/postgres.dump" || fail "dump alınmadı"
  else
    compose exec -T db pg_dump -U supabase_admin -d postgres -Fc -Z 6 \
      > "$WORK/postgres.dump" || fail "pg_dump alınmadı"
  fi
  # Rollar (parolsuz) — bərpada yeni stack-da olmayan rol olarsa lazım olur.
  if [[ -n "$ROLES_CMD" ]]; then
    bash -c "$ROLES_CMD" > "$WORK/roles.sql" || fail "rollar alınmadı"
  else
    compose exec -T db pg_dumpall -U supabase_admin --roles-only --no-role-passwords \
      > "$WORK/roles.sql" || fail "pg_dumpall --roles-only alınmadı"
  fi

  # Dump-ın oxunduğunu və əsas cədvəllərin içində olduğunu yoxla (pg_restore -l konteynerdə).
  if [[ -n "$LIST_CMD" ]]; then
    bash -c "$LIST_CMD" < "$WORK/postgres.dump" > "$WORK/toc.txt" || fail "dump oxunmur"
  else
    compose exec -T db pg_restore -l < "$WORK/postgres.dump" > "$WORK/toc.txt" \
      || fail "dump oxunmur (pg_restore -l)"
  fi
  for t in 'auth users' 'public lisany_accounts'; do
    grep -q "TABLE DATA $t " "$WORK/toc.txt" || fail "dump-da '$t' cədvəli yoxdur"
  done

  # Stack-ın .env-i (JWT sirri, anon/publishable açar): app-ın build-inə yazılmış açar ondan
  # törəyir — itərsə yeni stack köhnə app-larla danışa bilmir. Şifrəli olduğu üçün yedəyə qoşulur.
  [[ -f "$STACK_DIR/.env" ]] && cp "$STACK_DIR/.env" "$WORK/stack.env"

  {
    echo "created_utc=$(date -u '+%Y-%m-%dT%H:%M:%SZ')"
    echo "host=$(hostname -s)"
    echo "dump_bytes=$(wc -c < "$WORK/postgres.dump" | tr -d ' ')"
    echo "toc_entries=$(grep -cv '^;' "$WORK/toc.txt" || true)"
    if [[ -z "$DUMP_CMD" ]]; then
      echo "db_image=$(compose images db 2>/dev/null | tail -n +2 | awk '{print $2 ":" $3}' || true)"
    fi
  } > "$WORK/meta.txt"

  log "şifrələmə: age → $NAME"
  (cd "$WORK" && tar -cf - postgres.dump roles.sql toc.txt meta.txt $( [[ -f stack.env ]] && echo stack.env )) \
    | age -R "$AGE_RECIPIENTS" -o "$OUT.partial" || fail "şifrələmə alınmadı"
  mv "$OUT.partial" "$OUT"
  rm -rf "$WORK"   # açıq mətn diskdə qalmasın
  log "hazırdır: $NAME ($(wc -c < "$OUT" | tr -d ' ') bayt)"
fi

# Həftəlik nüsxə (eyni fayla hard link — yer tutmur).
if [[ "$(date +%u)" == "$WEEKLY_DAY" ]]; then
  WNAME="lisany-db-$(date '+%G-W%V').tar.age"
  [[ -e "$BACKUP_DIR/weekly/$WNAME" ]] || ln "$OUT" "$BACKUP_DIR/weekly/$WNAME" \
    || cp "$OUT" "$BACKUP_DIR/weekly/$WNAME"
fi

# ── 2. Yükləmə (hələ yüklənməmiş hər fayl — dünən yıxılan da) ────────────────
UPLOAD_FAILED=0
if [[ -z "$BACKUP_PAR_URL" ]]; then
  log "XƏBƏRDARLIQ: BACKUP_PAR_URL boşdur — yedək yalnız bu serverdədir"
  UPLOAD_FAILED=1
else
  [[ "$BACKUP_PAR_URL" == */ ]] || BACKUP_PAR_URL="$BACKUP_PAR_URL/"
  for kind in daily weekly; do
    for f in "$BACKUP_DIR/$kind"/lisany-db-*.tar.age; do
      [[ -e "$f" && ! -e "$f.uploaded" ]] || continue
      obj="$kind/$(basename "$f")"
      # URL-də token var — loga, `ps`-ə düşməsin: curl onu konfiqurasiya faylından (stdin) oxuyur.
      if printf 'url = "%s"\n' "$BACKUP_PAR_URL$obj" | curl -fsS --retry 3 --retry-delay 10 \
          -m 1800 -T "$f" -H 'Content-Type: application/octet-stream' -o /dev/null -K -; then
        touch "$f.uploaded"
        log "yükləndi: $obj"
      else
        log "XƏTA: yüklənmədi: $obj (növbəti işləmədə yenə cəhd ediləcək)"
        UPLOAD_FAILED=1
      fi
    done
  done
fi

# ── 3. Lokal saxlama: ən yeni N fayl qalır (tarix adda — sıralama xronolojidir) ─
prune() { # $1 qovluq, $2 saxlanacaq say
  find "$1" -maxdepth 1 -name 'lisany-db-*.tar.age' | sort -r | tail -n +"$(( $2 + 1 ))" \
    | while read -r old; do
        # Yüklənməmiş faylı silmə — bulud nüsxəsi yoxdursa yeganə nüsxədir.
        if [[ -e "$old.uploaded" || -z "$BACKUP_PAR_URL" ]]; then
          rm -f "$old" "$old.uploaded"
          log "silindi (lokal): $(basename "$old")"
        fi
      done
}
prune "$BACKUP_DIR/daily" "$KEEP_DAILY"
prune "$BACKUP_DIR/weekly" "$KEEP_WEEKLY"

if [[ $UPLOAD_FAILED -ne 0 ]]; then
  ping_url /fail
  exit 2
fi
ping_url ""
log "bitdi"
