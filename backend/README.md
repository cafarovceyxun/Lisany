# Backend — APK yeniləmə sistemi

Lisany-nin **öz** backend-i: ayrı Supabase, ayrı domen — **https://lisany.cafarovceyxun.com**
(API və admin paneli eyni domendədir). AnaMuslim-in bazasına
(`anamuslim.cafarovceyxun.com`, `app_releases`, `apk` bucket-i) heç bir bağlılığı yoxdur.

```
admin/index.html (/admin/) ──(admin girişi, APK yükləmə)──► Supabase (ayrı domen)
oracle/web/index.html (/) ──(yükləmə saytı, Dərs 1 demosu, son APK linki)──► Supabase (anon oxuma)
                                                   ├─ lisany_releases       hər build bir sətir
                                                   ├─ lisany_update_policy  məcburi yeniləmə həddi
                                                   ├─ lisany_admins         kim admindir
                                                   └─ storage: lisany-apk   APK faylları (public oxu)
app (Android) ──(anon açar, yalnız oxu)──► REST + public storage ──► endir → SHA/imza yoxla → quraşdır
```

## Server (Oracle, `/opt/lisany`) — artıq qurulub (2026-12-08)

APK ~130 MB-dır, Supabase Cloud pulsuz planında fayl həddi 50 MB-dır. Ona görə Lisany-nin **öz**
self-host Supabase stack-ı Oracle serverindədir (SSH adı `lisany`, aşağıya bax), AnaMuslim (`/opt/supabase`) və
Paramedik (`/opt/paramedik`) ilə yanaşı, amma onlardan ayrı:

| Nə | Harada |
|---|---|
| Stack | `/opt/lisany`, layihə adı `lisany`, konteynerlər `lisany-*` (realtime/functions/pooler söndürülüb) |
| Trafik | internet → `supabase-caddy` (TLS) → `lisany_edge` şəbəkəsi → `lisany-web` → `api-gw` / admin paneli |
| İnternetə açıq yollar | yalnız `/auth/v1/*` (admin API-si 404), `/rest/v1/*`, `/storage/v1/*` və panel (`/`) |
| Studio | `127.0.0.1:3002` — yalnız SSH tuneli ilə |
| DB | `127.0.0.1:54324` — yalnız SSH tuneli ilə |
| Fayl həddi | storage 250 MB, envoy storage marşrutu 3600 s |

Fayllar: `oracle/setup-stack.sh` (stack-ı Paramedik nümunəsindən qurur, bütün sirləri yenidən
generasiya edir), `oracle/docker-compose.local.yml`, `oracle/web/Caddyfile`, `oracle/smoke_test.py`.

> ⚠️ **Serverdə compose əmrini həmişə `-p lisany` ilə yaz:** `cd /opt/lisany && sudo docker compose -p lisany ...`
> Kopyalanan `docker-compose.yml`-də `name: paramedik` qalmışdı və `up` Paramedik-i "Recreate" etməyə
> başlamışdı (CLAUDE.md-dəki tələ).

### SSH

Repoda serverin IP-si və açar yolu yazılmır — bütün əmrlər `~/.ssh/config`-dəki `lisany` adını işlədir:
```
Host lisany
  HostName <serverin IP-si>
  User ubuntu
  IdentityFile ~/.ssh/<oracle açarı>
  IdentitiesOnly yes
```
Yoxla: `ssh lisany 'echo ok'`. Başqa ad işlədirsənsə skriptlərə `LISANY_SSH=<ad>` ver.

### Studio-ya giriş və admin istifadəçi

**Admin paneli hesabı (asan yol):** `zsh backend/oracle/create_admin.sh <email>` — parolu özün yazırsan (ekranda
görünmür, serverə ssh stdin-i ilə gedir). Hesab yoxdursa yaradır və `lisany_admins`-ə qoşur, varsa parolunu dəyişir.
E-poçt `lisany_admin_emails`-ə yalnız yaranma anında yazılır, sonra silinir (açıq qeydiyyat qapısı qalmasın).
`--check` parolsuz yoxlamadır. Aşağıdakı Studio yolu da işləyir.

1. Tunel: `ssh -L 3002:127.0.0.1:3002 lisany`,
   sonra brauzerdə http://localhost:3002. İstifadəçi adı `supabase`, parol serverdə:
   `sudo grep ^DASHBOARD_PASSWORD= /opt/lisany/.env` (özün oxu, heç yerə yapışdırma).
2. Studio → Authentication → Add user (email + parol; açıq qeydiyyat söndürülüb).
3. Admin et:
   ```bash
   sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -c \
     "insert into public.lisany_admins (user_id) select id from auth.users where email = '<admin email>';"
   ```

### Admin girişi: giriş açarı (2026-12-09)

Panel giriş açarı (passkey, WebAuthn) ilə açılır: «Giriş açarı ilə daxil ol» → parol meneceri / Touch ID. Kod
`admin/passkey.js` (GoTrue-nun beta `/auth/v1/passkeys` API-si, app hesabları da onu işlədir; supabase-js-də hələ yoxdur),
açarlar panelin aşağısındakı «Giriş açarları» bölməsində əlavə olunur/silinir. Web origin
`https://lisany.cafarovceyxun.com` artıq `WEBAUTHN_RP_ORIGINS`-dədir — panel başqa domendə (lokal) açarla işləməz.
Ən azı iki açar saxla (Mac + telefon və ya sinxronlanan parol meneceri).

Parol oğurlanmasın deyə iki server qapısı (klientdəki yoxlama heç nəyi qorumur). **Hər ikisi 2026-12-09-da tətbiq olunub**:
admin hesabında 2 açar var (Apple Passwords, Google Password Manager), parol bağlıdır. Köhnə funksiyanın ehtiyatı
serverdə `/opt/lisany/is_lisany_admin.bak-2026-12-09.sql`.
1. **`20261209170000_lisany_admin_passkey_only.sql`** — `is_lisany_admin()` admin siyahısından əlavə JWT-nin `amr`-ında
   `passkey` tələb edir. Bütün yazma RLS-i və storage siyasətləri bu funksiyadan keçir, yəni parolla açılmış sessiya
   heç nə dəyişə bilmir. Test: `tests/lisany_admin_passkey_only_test.sql`.
2. **Parolu bağlamaq** — `zsh backend/oracle/create_admin.sh --lock <email>`: parol heç yerə yazılmayan təsadüfi
   dəyərlə əvəz olunur, bütün sessiyalar bağlanır. Hesabda açar yoxdursa skript imtina edir. Bu lazımdır, çünki
   parolla girmiş sessiya GoTrue API-si ilə özünə **yeni açar** bağlaya bilər (bu RLS deyil, 1-ci qapı onu tutmur).
   Sonra parol menecerindəki köhnə admin parolunu sil.

`create_admin.sh --check` adminlərin açar sayını da göstərir.

**Bərpa (bütün açarlar itib)** — SSH girişi olan hər kəs admindir, başqa yol yoxdur:
1. `zsh backend/oracle/create_admin.sh <email>` — müvəqqəti parol qoyur.
2. Paneldə «Parolla daxil ol» → «Giriş açarları» → «Açar əlavə et» (admin hüququ olmadan da işləyir; panel
   «parolla girmisən» xəbərdarlığı göstərir — normaldır).
3. Çıx, «Giriş açarı ilə daxil ol» ilə yoxla.
4. `zsh backend/oracle/create_admin.sh --lock <email>` — parolu yenidən bağla.

SSH də yoxdursa Oracle konsolundan serverə gir (bax «SSH»). Açarın şifrəsi yoxdur ki, «unudasan» — itən cihaz /
parol meneceridir; itən açarı paneldən sil.

### Miqrasiya

`supabase/migrations/20261208120000_lisany_releases.sql` artıq tətbiq olunub. Yeni miqrasiya:
```bash
scp backend/supabase/migrations/<fayl>.sql lisany:/tmp/
ssh lisany 'sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -v ON_ERROR_STOP=1 < /tmp/<fayl>.sql'
```

### Domen qoşmaq (bir dəfə; `lisany.cafarovceyxun.com` üçün edilib)

Cloudflare-da qeyd **DNS only** (boz bulud) olmalıdır: proksili Cloudflare pulsuz planda 100 MB-dan
böyük yükləməni kəsir, sertifikatı da Caddy özü alır.

1. DNS: `<domen>` → A → serverin IP-si (`~/.ssh/config`-dəki `HostName`).
2. `/opt/supabase/volumes/proxy/caddy/Caddyfile`-a (əvvəl yedək) blok əlavə et:
   ```
   <domen> {
   	reverse_proxy lisany-web:80
   	header -server
   }
   ```
   `docker exec supabase-caddy caddy validate --config /etc/caddy/Caddyfile` →
   `docker exec supabase-caddy caddy reload --config /etc/caddy/Caddyfile` (restartsız).
3. `/opt/lisany/.env`-də `SUPABASE_PUBLIC_URL`, `API_EXTERNAL_URL`, `SITE_URL` = `https://<domen>`,
   sonra `sudo docker compose -p lisany up -d auth storage`.
4. Mac-də `~/.lisany-release.env` → `UPDATE_API_URL=https://<domen>` (`UPDATE_API_KEY` artıq yazılıb).
5. Yoxla: `sudo python3 -I /tmp/lisany-oracle/smoke_test.py --base https://<domen>`.

### Yoxlama (smoke test)

```bash
scp -r backend/oracle lisany:/tmp/lisany-oracle
ssh lisany 'sudo python3 -I /tmp/lisany-oracle/smoke_test.py'
```
RLS, 135 MB yükləmə, public link, Range, bağlı auth admin API, bağlı qeydiyyat, panel. Müvəqqəti
istifadəçiləri və faylı özü silir, sirr çap etmir. Supabase-i yeniləyəndə (`update.sh`) fayl həddi və
envoy timeout-u itə bilər — bu testlə yoxla.

### Sayt və admin panelini yeniləmək

Domenin kökü (`/`) yükləmə saytıdır (`oracle/web/index.html`, `media/`, `demo/`), admin paneli `/admin/`-dədir
(`admin/` → serverdə `/opt/lisany/volumes/web/site/admin/`). `/download` köhnə link kimi `/`-a yönlənir.
`config.js` (anon açar) kökdədir, serverdə `setup-stack.sh` yaradıb — üstünə yazma; sayt da, panel də onu oxuyur.
Sayt APK linkini `lisany_releases`-dən götürür (dərc olunmuş, rollout 100%), ona görə yeni buraxılışda saytı dəyişmək lazım deyil.
Saytdakı Dərs 1 demosu app-ın məlumatından yaranır: `cd app && dart run tool/build_web_demo.dart` → `oracle/web/demo/`.
Yerləşdirmə (əvvəl `sudo cp -a site site.bak-<tarix>`):
```bash
scp admin/index.html admin/app.js admin/apk.js admin/passkey.js admin/vendor/supabase-2.119.2.js lisany:/tmp/
ssh lisany 'sudo install -d /opt/lisany/volumes/web/site/admin/vendor && \
  sudo install -m 644 /tmp/{index.html,app.js,apk.js,passkey.js} /opt/lisany/volumes/web/site/admin/ && \
  sudo install -m 644 /tmp/supabase-2.119.2.js /opt/lisany/volumes/web/site/admin/vendor/'
ssh lisany "rm -rf /tmp/site-new && mkdir /tmp/site-new"
scp -r backend/oracle/web/index.html backend/oracle/web/media backend/oracle/web/demo lisany:/tmp/site-new/
ssh lisany 'sudo cp -r /tmp/site-new/* /opt/lisany/volumes/web/site/'
```
supabase-js CDN-dən gəlmir — `admin/vendor/`-dadır (versiya, SHA-256: `admin/vendor/README.md`); Caddyfile `/admin/`-ə
`Content-Security-Policy` (`script-src 'self'`, `connect-src 'self'`) qoyur, ona görə panelə xarici skript/sorğu əlavə etsən CSP-ni də dəyiş.
Lokal baxmaq: `site/` qovluğu qur (kökdə `index.html`, `media/`, `demo/`, `config.js`; `admin/` altında panel),
`python3 -m http.server -d site`. `config.js`-də `url`-ə domeni yaz. Brauzer paneli `~/Desktop`-u oxumur — scratchpad-a köçür.

Panelin üç sekməsi var: **Android APK** (fayl yüklənir), **Google Play** və **App Store** (yalnız versiya +
build nömrəsi; app istifadəçini `lisany_update_policy.store_url`-ə göndərir). App Store linki
(`https://apps.apple.com/app/id…`) App Store Connect-də app yarananda App Store sekməsinin «Məcburi yeniləmə»
bölməsinə yazılır. Kanallar: `migrations/20261209150000_lisany_store_channels.sql`, test `tests/lisany_store_channels_test.sql`.

Məxfilik (`/privacy`), dəstək (`/support`) səhifələri, iOS giriş açarı faylı və Caddyfile:
```bash
scp oracle/web/privacy.html oracle/web/support.html oracle/web/Caddyfile \
  oracle/web/well-known/apple-app-site-association lisany:/tmp/
ssh lisany 'sudo install -m 644 /tmp/privacy.html /tmp/support.html /opt/lisany/volumes/web/site/ && \
  sudo install -m 644 /tmp/apple-app-site-association /opt/lisany/volumes/web/site/.well-known/ && \
  sudo install -m 644 /tmp/Caddyfile /opt/lisany/volumes/web/Caddyfile && \
  sudo docker restart lisany-web'   # Caddyfile-da `admin off` — `caddy reload` işləmir
curl -sI https://lisany.cafarovceyxun.com/.well-known/apple-app-site-association   # 200, application/json
```
AASA faylı olmasa `try_files` `/index.html`-i (HTML) qaytarır və iOS-da giriş açarı «domen təsdiqi» xətası verir.
App ID: `G442RZYG7Y.com.cafarovceyxun.lisany` (Team ID + bundle id) — Team dəyişsə faylı da dəyiş.

Hüquq serverdə (RLS) yoxlanır, admin səhifəsi heç nəyi qorumur.

### Şəxsi sayt: `cafarovceyxun.com` (2026-12-09)

Kök domen — layihələr səhifəsi (`oracle/home/index.html`), `/anamuslim/` — AnaMuslim səhifəsi
(`oracle/home/anamuslim/`). Statikdir: skript, xarici şrift, izləmə yoxdur. `www` köklə yönlənir.
Lisany stack-ı ilə əlaqəsi yoxdur: faylları **AnaMuslim Caddy-si** (`supabase-caddy`) birbaşa verir,
`/opt/supabase/volumes/proxy/caddy/home/` → konteynerdə `/etc/caddy/home` (`duzelis` saytı kimi).
Caddy bloku `oracle/home/Caddyfile.snippet`-dədir; serverdəki Caddyfile-ın sonuna əlavə olunub
(ehtiyat: `Caddyfile.bak-2026-12-09-home`). O Caddyfile-da AnaMuslim API-si və başqa xidmətlər var —
onu bütöv repoya köçürmə (sirr yollar var), yalnız öz blokunu dəyiş.
Cloudflare: `@` və `www` A yazısı server IP-sinə, **DNS only** (boz bulud) — Caddy sertifikatı özü alır.

Ekran görüntüləri AnaMuslim reposundan (`fastlane/screenshots/ios/6.9`) JPEG-ə çevrilib:
`sips -s format jpeg -s formatOptions 78 -Z 1200 <png> --out oracle/home/anamuslim/media/<ad>.jpg`.
Mağaza/GitHub/məxfilik linkləri AnaMuslim-in `fastlane/metadata/ios/*_url.txt`-i ilə eynidir.

**«APK yüklə» düyməsi** ən son APK-nı AnaMuslim-in öz serverindən **yalnız oxuyur**: `app_releases`-in `android_apk`
sətri (Play-siz `direct` build-in kanalı) → `apk` bucket-indəki `anamuslim-<versionCode>.apk` (adı `ApkStorage.kt`-dakı
kimi), ölçüsü HEAD ilə. Yeni APK AnaMuslim-in admin panelindən (Ayarlar → «Buraxılış Bildirişi» → APK) dərc olunanda
sayt özü yenilənir — burada heç nə dəyişmək lazım deyil. Sətir 0-dırsa və ya fayl yoxdursa düymə gizli qalır.
Açar `/anamuslim/config.js`-dədir (`window.ANAMUSLIM_CONFIG = { url, anonKey }`), **yalnız serverdə**, git-də deyil;
dəyəri AnaMuslim-in `SupabaseProvider.kt`-dakı açıq anon açarıdır. Faylları yeniləyəndə `config.js`-in üstünə yazılmır
(`cp -r` onu silmir). AnaMuslim API-si `cafarovceyxun.com` mənşəyinə CORS icazəsi verir (yoxlanıb).

Faylları yeniləmək (Caddy-ni yenidən yükləmək lazım deyil):
```bash
cd backend/oracle/home
ssh lisany 'rm -rf /tmp/home-new && mkdir /tmp/home-new'
scp -r index.html media anamuslim lisany:/tmp/home-new/
ssh lisany 'sudo cp -r /tmp/home-new/. /opt/supabase/volumes/proxy/caddy/home/'
```
Caddy blokunu dəyişmək (əvvəl ehtiyat, sonra ayrıca konteynerdə yoxla, sonra reload):
```bash
ssh lisany 'D=/opt/supabase/volumes/proxy/caddy; sudo cp -a $D/Caddyfile $D/Caddyfile.bak-$(date +%F)-home'
# serverdə /tmp/Caddyfile.candidate hazırla, sonra:
ssh lisany 'sudo docker run --rm --network none -e PROXY_DOMAIN=anamuslim.cafarovceyxun.com \
  -v /tmp/Caddyfile.candidate:/etc/caddy/Caddyfile:ro caddy:2 caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile'
ssh lisany 'sudo cp /tmp/Caddyfile.candidate /opt/supabase/volumes/proxy/caddy/Caddyfile && \
  sudo docker exec supabase-caddy caddy reload --config /etc/caddy/Caddyfile --adapter caddyfile'
```
`PROXY_DOMAIN` mühit dəyişənidir (AnaMuslim API domeni) — yoxlamada verilməsə Caddyfile boş ünvanla
yanlış başa düşülür. Reload uğursuz olsa Caddy köhnə konfiqurasiyada qalır. Sonra yoxla:
```bash
curl -sI https://cafarovceyxun.com/ https://cafarovceyxun.com/anamuslim/ https://www.cafarovceyxun.com/
curl -s -o /dev/null -w '%{http_code}\n' https://anamuslim.cafarovceyxun.com/auth/v1/health   # 401 (açarsız) — API sağdır
```

### Release env faylı

`~/.lisany-release.env` (mode 600, git-ə düşmür): `UPDATE_API_URL=https://<domen>`,
`UPDATE_API_KEY=<anon açar>`. `release_android.sh` URL boş və ya https deyilsə dayanır.

### İmza açarı (bir dəfə, istifadəçi özü)

```bash
keytool -genkeypair -v -keystore ~/lisany-release.jks -alias lisany -keyalg RSA -keysize 4096 -validity 10000
```
`app/android/key.properties` (git-ə düşmür):
```
storeFile=/Users/<sən>/lisany-release.jks   # repodan kənarda
storePassword=...
keyAlias=lisany
keyPassword=...
```
Açar dəyişməzdir: itərsə yeniləmə qırılır. `.jks`-in ehtiyatını ayrıca yerdə saxla.

## Hesablar (Supabase Auth + passkey, `lisany_accounts`)

Giriş **giriş açarı (passkey)** ilədir — Google Parol Meneceri / Bitwarden saxlayır və avtomatik
təklif edir. E-poçt yoxdur: app 24 simvolluq bərpa kodu yaradır, hesabın Auth e-poçtu ondan törəyir
(`r-` + sha256(normallaşdırılmış kod)[:32] + `@lisany.invalid`; app `recoveryEmail()`, SQL
`lisany_recovery_email` — ikisinin testi eyni nümunəni yoxlayır). Bərpa = kod + parol
(`grant_type=password`), sonra yeni giriş açarı.

Miqrasiyalar: `20261208150000_lisany_accounts.sql` (köməkçilər, `lisany_rate`) +
`20261208170000_lisany_accounts_passkey.sql` (cədvəllər, hook, RPC-lər) +
`20261208185000_lisany_e2e.sql` (şifrə) + `20261208190000_lisany_teachers.sql` (müəllim modu). Hamısı tətbiq olunub.

**GoTrue** (`oracle/docker-compose.local.yml`, `/opt/lisany/.env`):
- `GOTRUE_PASSKEY_ENABLED`, `WEBAUTHN_RP_ID=lisany.cafarovceyxun.com`,
  `WEBAUTHN_RP_ORIGINS=https://lisany.cafarovceyxun.com,android:apk-key-hash:<sha256 b64url>`.
  ⚠️ **RP_ID heç vaxt dəyişməməlidir** — bütün giriş açarları ona bağlıdır, dəyişsə hamısı ölür.
- **Release açarı yarananda** onun SHA-256-sı həm `WEBAUTHN_RP_ORIGINS`-ə (`android:apk-key-hash:`
  base64url, `=`-siz), həm `oracle/web/well-known/assetlinks.json`-a (iki nöqtəli hex) əlavə olunmalıdır (relation-larda
  `handle_all_urls` da qalsın — Bitwarden onu yoxlayır; Google DAL keşi ~1 saatdır),
  yoxsa release APK-da giriş açarı "domen təsdiqi" xətası verir. Debug açarı da qalsın (sınaq üçün).
- `ENABLE_EMAIL_AUTOCONFIRM=true` (gizli e-poçta məktub getmir), `DISABLE_SIGNUP=false`, amma
  `before_user_created` hook-u (`lisany_before_user_created`) yalnız app e-poçtunu buraxır
  (IP üzrə 5/saat, ümumi 300/saat); başqa e-poçt `lisany_admin_emails`-də deyilsə 403 `signup_closed`.
  Studio-da admin yaradanda əvvəl e-poçtu ora yaz.

RPC-lər (JWT ilə; xəta `{"error": kod}` kimi qayıdır, atılmır):

| RPC | Nə edir |
|---|---|
| `lisany_me()` | hesab + irəliləyiş + `rev` (sətri ilk dəfə yaradır; app e-poçtu deyilsə `no_account`) |
| `lisany_set_keys(p_password, p_key_wrap, p_public_key, p_private_enc)` | şifrə açarlarını bir dəfə qoyur (parol yoxlanır; varsa `keys_exist`) |
| `lisany_save_progress(p_progress_enc, p_summary, p_base_rev)` | şifrəli irəliləyiş + açıq xülasə; `rev` uyğun deyilsə `conflict` + serverdəki `progress_enc` |
| `lisany_update_profile(p_username, p_share, p_leaderboard)` | ad və paylaşma |
| `lisany_change_password(p_old, p_new, p_key_wrap)` / `lisany_new_recovery_code` / `lisany_delete_account` | parol tələb edir (10/saat); parol dəyişəndə açar yeni parolla yenidən bağlanır |
| `lisany_profile` / `lisany_leaderboard` (anon da) / `lisany_friends` / `lisany_friend_add` / `lisany_friend_remove` | paylaşma |

Giriş açarlarının siyahısı/silinməsi GoTrue-nun öz `/auth/v1/passkeys` API-sidir.

### Uçdan-uca şifrə (`20261208185000_lisany_e2e.sql`)

İrəliləyiş (dərslər, səhvlər, gündəlik fəaliyyət, təkrar tarixçəsi) telefonda AES-256-GCM ilə
şifrələnir (`app/lib/data/account/vault.dart`); server yalnız `progress_enc`-i saxlayır, oxuya bilmir.
Açıq qalan yalnız reytinq/dost profili üçün lazım olan rəqəmlərdir: dərs sayı, tac, XP, seriya, son
oxuma günü, `lesson_levels`.

- `key_wrap` — məlumat açarı paroldan (Argon2id, m=19 MiB, t=2) törəyən açarla bağlanıb. Yeni
  telefonda giriş açarı ilə daxil olandan sonra parol bir dəfə soruşulur. **Parol + bərpa kodu
  itərsə irəliləyiş də gedir** — server onu aça bilməz.
- `public_key` / `private_enc` — X25519 cütü (müəllim modu); gizli açar məlumat açarı ilə şifrəlidir.
- Köhnə açıq `progress` ilk şifrəli yazıda boşaldılır.

### Müəllim modu (`20261208190000_lisany_teachers.sql`)

`lisany_classes` (müəllim, ad, 8 simvolluq kod) + `lisany_class_members` (razılıq = üzvlük). Şagird kodu
yazıb müəllimin nə görəcəyini oxuyur və özü qoşulur; müəllim şagirdi əlavə edə bilməz, yalnız çıxarar.
Müəllimə gedən nüsxə (`payload`: dərs səviyyələri/balları, səhvlər, gündəlik tapşırıq/təkrar sayı)
şagirdin telefonunda **müəllimin açıq açarı ilə** şifrələnir (möhürlü qutu: X25519 + HKDF + AES-GCM);
server və admin onu oxuya bilmir.

| RPC | Kim | Nə edir |
|---|---|---|
| `lisany_teacher_classes()` / `lisany_teacher_student(p_class, p_username)` | müəllim | siniflər + şagird sətirləri (açıq xülasə + `payload`) |
| `lisany_class_create(p_name)` / `_rename` / `_new_code` / `_delete` / `lisany_class_remove` | müəllim | ad və açar lazımdır (`need_username`, `no_keys`); 20 sinif |
| `lisany_class_preview(p_code)` | şagird | sinif adı, müəllim, `teacher_key` (30/saat) |
| `lisany_class_join(p_code, p_payload)` | şagird | razılıq + ilk nüsxə; 20 sinif/şagird, 300 şagird/sinif |
| `lisany_class_push(p_class, p_payload)` / `lisany_my_classes()` / `lisany_class_leave(p_class)` | şagird | nüsxəni yeniləyir / siyahı / razılığı geri götürür |
| `lisany_class_set_board(p_class, p_on)` | müəllim | sinif lövhəsini şagirdlərə açır/bağlayır (`20261209120000_lisany_class_board.sql`) |
| `lisany_class_board(p_class, p_names)` | müəllim / üzv | ümumi rəqəmlər (hamıya, adsız) + adlı sıralama — yalnız müəllimə və özü razılıq vermiş şagirdə, yalnız razılıq verənlər; bağlıdırsa `board_off`. Şagird siyahını ilk dəfə `p_names = true` ilə alır (`names_hidden`); siyahıda başqası varsa `peeked_at` yazılır, `locked_until` = +1 gün |
| `lisany_class_show_me(p_class, p_on)` | şagird | lövhədə adımı göstər — qarşılıqlı: razılıq verməyən başqalarını da görmür. Bağlamaq: sıralamaya baxmayıbsa dərhal, baxıbsa baxışdan 1 gün sonra (yoxsa `share_locked`). Təkrar «aç» baxış qeydini sıfırlamır |

SQL testi (tranzaksiya içində, geri qaytarılır):
```bash
cd backend/supabase && for t in lisany_accounts lisany_teachers lisany_class_board; do (echo 'begin;'; cat tests/${t}_test.sql; echo 'rollback;') \
  | ssh lisany 'sudo docker exec -i lisany-db psql -U supabase_admin -d postgres -v ON_ERROR_STOP=1 -q'; done
```
(Hər fayl ayrı tranzaksiyadadır — ikisi də `t_ids` yaradır.)
Uçdan-uca (GoTrue qeydiyyatı, bərpa, passkey seçimləri, hook, IP limiti): `smoke_test.py` (yuxarıda).
Telefonda giriş açarının özü yalnız real cihazda yoxlanır (Android 9+, Bitwarden üçün 14+).

**Moderasiya** (pis ad): hələlik SQL ilə —
`update public.lisany_accounts set hidden = true where username = '<ad>';` (reytinqdən və axtarışdan
çıxır, dostları görməyə davam edir).

## Hər buraxılış

1. `app/pubspec.yaml` → `version: 1.0.1+2` — **`+` nömrəsi (versionCode) hər dəfə artmalıdır**.
2. `zsh app/tool/release_android.sh` → `dist/android/lisany-1.0.1+2.apk`
   (debug açarı ilə imzalanıbsa skript dayanır).
3. Admin paneli → «Yeni buraxılış» → faylı seç. Panel APK-nın içindən paket adını, versionCode-u,
   minSdk-i və imza açarını oxuyur, debug açarını və fərqli açarı rədd edir. Qeydləri yaz →
   «Yüklə və qaralama yarat».
4. Qaralamanı yoxla (APK linki ilə öz telefonuna yüklə) → «Dərc et». Əvvəl kiçik faizlə (10%),
   problem yoxdursa 100%-ə qaldır.
5. Pis çıxdısa «Dayandır». Artıq yeniləyən cihazlar onda qalır, çünki Android versiyanı geri
   endirmir. Düzəlişi yeni versionCode ilə burax.
6. Köhnə versiya işləməməlidirsə: «Məcburi yeniləmə» → minimum versionCode. Həmin versiya və ya
   yenisi dərc olunmamışdırsa panel saxlamağa qoymur.

## App necə qərar verir (`app/lib/data/update/`)

- Açılışda (ən çoxu 6 saatda bir) `lisany_releases`-in son 10 dərc olunmuş sətrini və
  `lisany_update_policy`-ni oxuyur; cavab keşdə saxlanır.
- Hər quraşdırmanın sabit təsadüfi `bucket`-i var (0–99). `bucket < rollout_percent` olduqda
  cihaz həmin versiyanı görür, olmadıqda ondan əvvəlkini.
- `versionCode < min_supported_version_code` → app-ı örtən, bağlanmayan yeniləmə ekranı açılır
  (internet olmasa belə, keşdən).
- Endirmə app-ın öz qovluğuna gedir, kəsiləndə Range ilə davam edir. Sonra SHA-256, ölçü, paket
  adı, versionCode və **imzanın quraşdırılmış app-la eyniliyi** yoxlanır, ardınca PackageInstaller
  sessiyası açılır.

## Yerli sınaq (backend olmadan)

```bash
adb reverse tcp:8787 tcp:8787
python3 -I app/tool/mock_update_server.py --apk <yeni.apk> --code 3 --name 1.0.3
```
Sınanacaq app `--dart-define=UPDATE_API_URL=http://127.0.0.1:8787 --dart-define=UPDATE_API_KEY=test`
ilə qurulmalıdır (http yalnız loopback üçün qəbul olunur).
