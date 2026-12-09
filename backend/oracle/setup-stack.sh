#!/bin/bash
# Lisany Supabase stack-ını Oracle serverində yaradır: /opt/lisany (bir dəfəlik, sudo ilə).
#   scp -r backend/oracle lisany:/tmp/lisany-oracle
#   ssh lisany 'sudo bash /tmp/lisany-oracle/setup-stack.sh'
#
# Nümunə /opt/paramedik-dir (eyni Supabase versiyası, şəkillər artıq serverdədir). Sirlər oradan
# KÖÇÜRÜLMÜR: .env təmiz şablondan (.env.example) yaranır və bütün açarlar yenidən generasiya olunur.
# Heç bir sirr çap olunmur.
set -euo pipefail

SRC=/opt/paramedik
DST=/opt/lisany
HERE="$(cd "$(dirname "$0")" && pwd)"

[[ $EUID -eq 0 ]] || { echo "sudo ilə işlət"; exit 1; }
[[ -e $DST ]] && { echo "$DST artıq var — dayandım"; exit 1; }

echo "1/6 konfiqurasiya fayllarını köçürürəm (məlumat və sirlər olmadan)"
rsync -a \
  --exclude='.env' --exclude='.env.old' --exclude='*.bak*' --exclude='*.old' \
  --exclude='docker-compose.local.yml*' --exclude='volumes/db/data' \
  --exclude='volumes/storage/*' --exclude='volumes/web' --exclude='volumes/logs/*.log' \
  "$SRC/" "$DST/"
install -m 644 "$HERE/docker-compose.local.yml" "$DST/docker-compose.local.yml"
# ⚠️ Paramedik öz docker-compose.yml-inə `name: paramedik` yazıb. Kopyada qalsa `docker compose up`
# PARAMEDİK layihəsini idarə edir (2026-12-08-də belə oldu: konteynerləri "Recreate" etməyə başladı,
# şəbəkə xətası dayandırdı). Ad dəyişir və aşağıda hər compose əmri `-p lisany` ilə + yoxlama ilə gedir.
sed -i 's/^name: .*/name: lisany/' "$DST/docker-compose.yml"
mkdir -p "$DST/volumes/web/site" "$DST/volumes/storage"
install -m 644 "$HERE/web/Caddyfile" "$DST/volumes/web/Caddyfile"

echo "2/6 .env — təmiz şablon + yeni açarlar"
cd "$DST"
install -m 600 .env.example .env
sh utils/generate-keys.sh --update-env >/dev/null
sh utils/add-new-auth-keys.sh --update-env >/dev/null
rm -f .env.old

setenv() { # açar=dəyər (sirr deyil)
  if grep -q "^$1=" .env; then sed -i "s|^$1=.*|$1=$2|" .env; else echo "$1=$2" >> .env; fi
}
setenv COMPOSE_FILE docker-compose.yml:docker-compose.local.yml
setenv SUPABASE_PUBLIC_URL https://lisany.invalid   # domen bəlli olanda dəyişir (README)
setenv API_EXTERNAL_URL https://lisany.invalid
setenv SITE_URL https://lisany.invalid
setenv DISABLE_SIGNUP true
setenv ENABLE_EMAIL_SIGNUP true
setenv ENABLE_EMAIL_AUTOCONFIRM false
setenv ENABLE_ANONYMOUS_USERS false
setenv ENABLE_PHONE_SIGNUP false
setenv POOLER_TENANT_ID lisany
setenv STUDIO_DEFAULT_PROJECT Lisany

# Şablonun nümunə sirlərindən heç biri qalmamalıdır.
for k in POSTGRES_PASSWORD JWT_SECRET ANON_KEY SERVICE_ROLE_KEY DASHBOARD_PASSWORD SECRET_KEY_BASE \
         VAULT_ENC_KEY PG_META_CRYPTO_KEY SUPABASE_PUBLISHABLE_KEY SUPABASE_SECRET_KEY JWT_KEYS; do
  new="$(grep "^$k=" .env | cut -d= -f2-)"
  old="$(grep "^$k=" .env.example | cut -d= -f2- || true)"
  if [[ -z "$new" || "$new" == "$old" ]]; then echo "✗ $k yenilənmədi — dayandım"; exit 1; fi
done
# Paramedik-in sirləri ilə də üst-üstə düşməməlidir.
for k in JWT_SECRET POSTGRES_PASSWORD ANON_KEY; do
  [[ "$(grep "^$k=" .env | cut -d= -f2-)" != "$(grep "^$k=" $SRC/.env | cut -d= -f2-)" ]] \
    || { echo "✗ $k Paramedik-lə eynidir — dayandım"; exit 1; }
done
echo "   ✓ bütün sirlər yenidir"

echo "3/6 storage: fayl həddi 250 MB, envoy storage marşrutu 3600s (APK ~130 MB)"
sed -i 's/FILE_SIZE_LIMIT: 52428800/FILE_SIZE_LIMIT: 262144000/' docker-compose.yml
grep -q 'FILE_SIZE_LIMIT: 262144000' docker-compose.yml || { echo "✗ FILE_SIZE_LIMIT dəyişmədi"; exit 1; }
python3 - <<'EOF'
import re
p = 'volumes/api/envoy/lds.template.yaml'
s = open(p).read()
new, n = re.subn(r'(cluster: storage\n(\s+)prefix_rewrite: /\n\s+timeout: )30s', r'\g<1>3600s', s)
assert n == 1, f'storage timeout tapılmadı ({n})'
open(p, 'w').write(new)
EOF

echo "4/6 stack-ı qaldırıram"
# Qoruyucu: konfiqurasiya YALNIZ lisany layihəsini və lisany-* konteynerlərini təsvir etməlidir.
DC=(docker compose -p lisany)
"${DC[@]}" config --format json | python3 -c '
import json, sys
c = json.load(sys.stdin)
assert c["name"] == "lisany", c["name"]
bad = [s["container_name"] for s in c["services"].values() if not s.get("container_name", "").startswith("lisany-")]
assert not bad, bad
nets = {n.get("name", k) for k, n in c.get("networks", {}).items()}
assert not any("paramedik" in n or n.startswith("supabase") for n in nets), nets
print("   ✓ compose: layihə lisany, konteynerlər lisany-*, şəbəkələr", sorted(nets))
'
"${DC[@]}" up -d
for i in $(seq 1 60); do
  unhealthy="$("${DC[@]}" ps --format '{{.Name}} {{.Health}}' | awk '$2!="healthy" && $2!="" {print $1}')"
  [[ -z "$unhealthy" ]] && break
  sleep 5
done
"${DC[@]}" ps --format '{{.Name}}\t{{.Status}}'
[[ -z "$unhealthy" ]] || { echo "✗ sağlam olmayanlar: $unhealthy"; exit 1; }

echo "5/6 supabase-caddy-ni lisany_edge-ə qoşuram (canlı, restartsız) və bunu yadda saxlayıram"
docker network inspect lisany_edge --format '{{range .Containers}}{{.Name}} {{end}}' | grep -q supabase-caddy \
  || docker network connect lisany_edge supabase-caddy
LOCAL=/opt/supabase/docker-compose.local.yml
if ! grep -q lisany_edge "$LOCAL"; then
  cp "$LOCAL" "$LOCAL.bak-$(date +%F)-lisany"
  python3 - "$LOCAL" <<'EOF'
import sys
p = sys.argv[1]; s = open(p).read()
s = s.replace("      paramedik_edge: {}\n",
  "      paramedik_edge: {}\n"
  "      # Lisany (2026-12-08): Caddy Lisany domenini lisany-web-ə ötürür (/opt/lisany).\n"
  "      # ⚠️ /opt/lisany silinsə bu sətir və aşağıdakı şəbəkə də silinməlidir.\n"
  "      lisany_edge: {}\n", 1)
s = s.replace("  paramedik_edge:\n    external: true\n",
  "  paramedik_edge:\n    external: true\n  lisany_edge:\n    external: true\n", 1)
assert s.count("lisany_edge") == 2, "docker-compose.local.yml gözlənilən formada deyil"
open(p, 'w').write(s)
EOF
fi

echo "6/6 admin paneli üçün config.js (anon açar public-dir, amma çap olunmur)"
ANON="$(grep '^ANON_KEY=' .env | cut -d= -f2-)"
printf "window.LISANY_ADMIN = { url: '', anonKey: '%s', packageName: 'com.cafarovceyxun.lisany' };\n" "$ANON" \
  > volumes/web/site/config.js
chmod 644 volumes/web/site/config.js
echo "✓ hazırdır. Panel faylları: volumes/web/site/{index.html,app.js,apk.js}"
