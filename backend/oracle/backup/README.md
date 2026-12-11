# DB yedəyi — Oracle Object Storage (2026-12-11)

Hər gecə serverdə:

```
pg_dump (lisany-db konteyneri, supabase_admin, custom format)
  + rollar (parolsuz) + stack-ın .env-i + TOC + meta
  → tar → age (yalnız PUBLIC açar) → /var/backups/lisany/daily/lisany-db-YYYY-MM-DD.tar.age
  → curl -T → Object Storage: daily/…  (bazar günü həm də weekly/lisany-db-YYYY-Www.tar.age)
```

| Fayl | Nə edir |
|---|---|
| `lisany-backup.sh` | yedək + yükləmə + lokal saxlama; serverdə `/usr/local/sbin/lisany-backup` |
| `lisany-backup.service`, `.timer` | systemd: hər gecə 04:15 (Bakı), server bağlı idisə açılanda bir dəfə |
| `backup.env.example` | `/etc/lisany/backup.env` şablonu (PAR URL buraya, 600) |
| `install.sh` | serverdə bir dəfəlik quraşdırma (təkrar işlətmək təhlükəsizdir) |

**Repo açıqdır:** PAR URL-i (içində giriş tokeni var), bucket namespace-i, server IP-si, private açarı
heç bir repo faylına yazma. Hamısı yalnız serverdəki `/etc/lisany/` fayllarında və parol menecerindədir.

Niyə belə:
- **age, yalnız public açar serverdə** — server ələ keçsə də köhnə yedəkləri oxumaq olmur. Private açar
  yalnız səndədir (parol menecerində). Açarı itirsən, bütün yedəklər açılmaz olur.
- **PAR yalnız yazma** (listing söndürülmüş) — serverdəki URL ilə bucket-dəki faylları nə oxumaq, nə
  siyahılamaq, nə silmək olur. OCI CLI/API açarı serverdə lazım deyil.
- **Saxlama:** lokalda ən yeni 14 gündəlik + 4 həftəlik (sayla, skript silir; yüklənməmiş faylı silmir).
  Bulud tərəfdə PAR silə bilmir — bunu bucket-in **lifecycle qaydaları** edir (aşağıda).
- **Yedəyə `.env` də daxildir** (şifrəli): app build-lərinə yazılmış publishable/anon açar və JWT sirri
  ondan gəlir. Server itib stack yenidən qurulanda yeni açarlar yaranır və **bütün quraşdırılmış app-lar
  backend-ə qoşula bilmir** — köhnə `.env`-i bərpa etmək bunun qarşısını alır.
- **Daxil deyil:** Storage faylları (`volumes/storage`: APK-lar, səs paketləri) — böyükdür və buraxılış
  artefaktlarından yenidən yüklənir; sayt/admin faylları repodadır.

## Quraşdırma (istifadəçi, bir dəfə)

### 1. Açar cütü (Mac-da)

```bash
brew install age
```

```bash
age-keygen -o ~/lisany-backup-key.txt
```

Çıxışdakı `Public key: age1…` sətrini kopyala (sirr deyil). `~/lisany-backup-key.txt`-in **bütün
məzmununu** (`AGE-SECRET-KEY-1…`) Bitwarden / Google Parol Menecerində qeyd kimi saxla, sonra faylı ya
şifrəli yerə köçür, ya da sil. İstəsən ikinci (ehtiyat) açar yarat və onun da public açarını
`backup-recipients.txt`-ə ikinci sətir kimi yaz — istənilən biri yedəyi açır.

### 2. Oracle Cloud (konsolda)

1. **Bucket:** Storage → Buckets → Create: ad məs. `lisany-backups`, *Standard*, **Private** (public
   deyil), serverlə eyni region. Always Free 20 GB-a sığır (dump bir neçə MB-dır).
2. **Lifecycle üçün IAM siyasəti** (onsuz lifecycle qaydası saxlanmır): Identity → Policies → Create,
   bucket-in compartment-ində:
   `Allow service objectstorage-<region-identifier> to manage object-family in compartment <compartment>`
   (`<region-identifier>` — məs. `eu-frankfurt-1`).
3. **Lifecycle Policy Rules** (bucket → Lifecycle Policy Rules → Create), iki qayda:
   - `daily` — *Delete*, prefix `daily/`, **15 gün** sonra;
   - `weekly` — *Delete*, prefix `weekly/`, **29 gün** sonra.
4. **Pre-Authenticated Request** (bucket → Pre-Authenticated Requests → Create): *Bucket*,
   **Permit object writes**, *Enable Object Listing* **söndürülmüş**, son tarix — məs. 1 il (təqvimə
   xatırlatma qoy: PAR vaxtı bitəndə yükləmə yıxılır, `--check`/ping bunu göstərir). URL yalnız bir dəfə
   göstərilir — onu birbaşa serverə yazacaqsan (3-cü addım), repoya/söhbətə yapışdırma.

### 3. Server

```bash
scp -r backend/oracle/backup lisany:/tmp/lisany-backup
```

```bash
ssh lisany 'sudo bash /tmp/lisany-backup/install.sh && rm -rf /tmp/lisany-backup'
```

Sonra serverdə (`ssh lisany`):

```bash
sudo nano /etc/lisany/backup.env
```

`BACKUP_PAR_URL=` sətrinə PAR URL-i yaz (`/o/` ilə bitən). Public açar:

```bash
echo 'age1...' | sudo tee /etc/lisany/backup-recipients.txt
```

Sınaq:

```bash
sudo systemctl start lisany-backup && sudo journalctl -u lisany-backup -n 30 --no-pager
```

```bash
sudo lisany-backup --check
```

OCI konsolunda bucket-də `daily/lisany-db-….tar.age` görünməlidir. Sonra yedəyi bir dəfə Mac-da açıb
yoxla (aşağıda «Bərpa → 1») — açılmayan yedək yedək deyil.

İstəyə bağlı: `BACKUP_PING_URL` (məs. healthchecks.io «gündə bir» yoxlaması) — gecə yedək alınmasa
e-poçt gəlir. Bunsuz xətanı yalnız `journalctl`/`--check` göstərir.

## Monitorinq

- `sudo lisany-backup --check` — son yedək neçə saat əvvəl, yüklənməmiş fayl varmı; 30 saatdan köhnə
  və ya yüklənməmiş varsa exit 1.
- `systemctl list-timers lisany-backup.timer`, `journalctl -u lisany-backup`.
- Exit kodları: `0` uğur, `1` yedək alınmadı (dump, şifrə, konfiqurasiya), `2` yedək lokalda var, amma
  yüklənmədi (növbəti gecə yenə cəhd edir — PAR vaxtı bitibsə yenisini yarat).

## Bərpa

Yedəkdə: `postgres.dump` (pg_dump custom format), `roles.sql`, `stack.env`, `toc.txt`, `meta.txt`
(`db_image` — bərpada eyni Supabase Postgres versiyasını işlət).

### 1. Faylı açmaq (Mac-da)

OCI konsolunda bucket → obyekt → *Download*. Sonra private açarla (parol menecerindən müvəqqəti fayla):

```bash
mkdir -p ~/lisany-restore && age -d -i ~/lisany-backup-key.txt lisany-db-YYYY-MM-DD.tar.age | tar -xf - -C ~/lisany-restore
```

`~/lisany-restore` açıq mətndir (`stack.env`-də sirlər, dump-da hesablar) — işin sonunda sil, açar faylını da.

### 2. Məşq bərpası (ayda bir, serverə toxunmadan)

`meta.txt`-dəki `db_image` ilə eyni image-də müvəqqəti konteyner:

```bash
docker run -d --name lisany-restore-test -e POSTGRES_PASSWORD=test supabase/postgres:<versiya>
```

```bash
docker exec -i lisany-restore-test pg_restore -U supabase_admin -d postgres --clean --if-exists < ~/lisany-restore/postgres.dump
```

Extension/rol obyektlərinə aid bir neçə xəta normaldır. Yoxla:

```bash
docker exec lisany-restore-test psql -U supabase_admin -d postgres -c 'select count(*) from auth.users' -c 'select count(*) from public.lisany_accounts'
```

```bash
docker rm -f lisany-restore-test
```

### 3. Serverdə tam bərpa

**Server sağdır, məlumat korlanıb** (səhv miqrasiya, silinmə): əvvəl indiki vəziyyətin yedəyini al
(`sudo lisany-backup`, bu günün faylı varsa onu başqa ada köçür), sonra app trafikini dayandır və bərpa et.
Açıq mətn serverin diskinə düşmür — Mac-dan axınla gedir:

```bash
ssh lisany 'cd /opt/lisany && sudo docker compose -p lisany stop auth rest storage realtime lisany-web'
```

```bash
age -d -i ~/lisany-backup-key.txt lisany-db-YYYY-MM-DD.tar.age | tar -xOf - postgres.dump | ssh lisany 'sudo docker exec -i lisany-db pg_restore -U supabase_admin -d postgres --clean --if-exists'
```

```bash
ssh lisany 'cd /opt/lisany && sudo docker compose -p lisany up -d'
```

Sonra `smoke_test.py` (`backend/README.md` → «Yoxlama»).

`could not find block ID` xətası çıxsa (axından oxunan arxivdə sıra fərqi), dump-ı konteynerin içinə
köçür və fayldan bərpa et, sonra sil: `… | ssh lisany 'sudo docker exec -i lisany-db sh -c "cat > /tmp/r.dump"'`,
`sudo docker exec lisany-db pg_restore -U supabase_admin -d postgres --clean --if-exists /tmp/r.dump`,
`sudo docker exec lisany-db rm /tmp/r.dump`.

**Server itib** (yeni VM):
1. `setup-stack.sh` ilə stack-ı qur (`backend/README.md` → «Server»), amma **ilk `up`-dan sonra**:
   `docker compose -p lisany down`, `/opt/lisany/.env`-i yedəkdəki `stack.env` ilə əvəz et
   (`install -m 600`), `volumes/db/data`-nı sil (köhnə `POSTGRES_PASSWORD` ilə yenidən yaransın),
   `docker compose -p lisany up -d db`.
2. Yuxarıdakı axınla `pg_restore`, sonra `docker compose -p lisany up -d`.
3. Domen/DNS, Caddyfile, sayt və admin faylları — `backend/README.md`; APK və səs paketlərini admin
   panelindən yenidən yüklə (Storage yedəkdə yoxdur).
4. `smoke_test.py`, app-da giriş açarı ilə giriş (`WEBAUTHN_RP_ID` eyni qalır, açarlar işləyir).

## Lokal quru sınaq (docker/age olmadan)

Skript dump/TOC əmrlərini mühit dəyişəni ilə əvəz etməyə imkan verir; `BACKUP_PAR_URL` `file://`
ola bilər (curl yerli qovluğa «yükləyir», `daily/` və `weekly/` qovluqları əvvəlcədən olmalıdır).
2026-12-11-də belə yoxlanıb (age əvəzinə şim): yedək + həftəlik link + yükləmə, ikinci işləmə (yalnız
yükləmə), 14/4 saxlama (yüklənməmiş köhnə fayl əvvəl yüklənir, sonra silinir), `--check`, və xəta yolları
(dump yıxılır → 1, TOC-da `auth.users` yoxdur → 1, recipients faylında private açar → 1, yükləmə
yıxılır → 2, fayl saxlanır). Nümunə env:

```bash
STACK_DIR=/tmp/x/stack  BACKUP_DIR=/tmp/x/backups  AGE_RECIPIENTS=/tmp/x/recipients.txt
BACKUP_PAR_URL=file:///tmp/x/remote
LISANY_BACKUP_DUMP_CMD='printf "PGDMP fake"'
LISANY_BACKUP_ROLES_CMD='echo "-- roles"'
LISANY_BACKUP_LIST_CMD='cat >/dev/null; printf "1; TABLE DATA auth users x\n2; TABLE DATA public lisany_accounts x\n"'
```

## Tələlər

- **PAR URL-i loga/`ps`-ə çıxarma:** skript onu curl-a `-K -` (stdin konfiqurasiyası) ilə verir, arqument
  kimi yox. URL-i `set -x` ilə debug etmə.
- **Lifecycle qaydası IAM siyasətsiz yaranmır** (Object Storage servisinin özünə icazə lazımdır).
- **PAR-ın son tarixi var** — bitəndə exit 2 və `--check` xəta verir; yenisini yaradıb `backup.env`-i yenilə.
- **Private açar serverə düşməsin:** skript `AGE-SECRET-KEY` görən kimi dayanır.
- Server saat qurşağı UTC ola bilər — timer `Asia/Baku` ilə yazılıb; həftəlik nüsxə `date +%u` ilə
  serverin saat qurşağına görədir (bazar).
