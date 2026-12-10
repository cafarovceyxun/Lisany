# Lisany — App Store-a çıxış

Hazırlanıb: 2026-12-09. App: `com.cafarovceyxun.lisany`, Team `G442RZYG7Y`, versiya `pubspec.yaml`-dan.
Buraxılış: `zsh app/tool/release_ios.sh` → Transporter. Ekran görüntüləri: `store/screenshots/iphone-6.9/`.

## Vəziyyət (2026-12-09, App Store Connect brauzerdə dolduruldu)

App: **Lisany**, Apple ID `6844906320`, link `https://apps.apple.com/app/id6844906320`, SKU `lisany-ios`,
əsas dil **Turkish** (Azərbaycan dili siyahıda yoxdur; mətnlər Azərbaycancadır). Versiya 1.0 «Prepare for Submission».

Edilib:
- [x] App ID `com.cafarovceyxun.lisany` Developer portalında, **Associated Domains** capability ilə (In-App Purchase Apple-ın default-udur).
- [x] App qeydi (+New App), iOS, Full Access.
- [x] App Information: subtitle, kateqoriya Education + Reference.
- [x] Versiya 1.0: promotional text, description (**Kitab 1–4** — aşağıdakı mətn yeniləndi), keywords, support URL.
- [x] Age Rating: hamısı None/No, **User-Generated Content = Yes**, **Contests = Infrequent** (reytinq/sinif lövhəsi) → 4+.
      Diqqət: «Contests» cavabına görə Apple app-ı **Əfqanıstan və Mərakeşdə satmır** («None» olanda məhdudiyyət yoxdur). Qərar (2026-12-09, istifadəçi): **Infrequent qalır** — reytinq var, dürüst cavab budur.
- [x] App Privacy: Privacy Policy URL, User ID + Other Usage Data (App Functionality, linked, tracking yox) — **dərc olunub**.
- [x] Pricing: Free ($0, baza ABŞ), Availability: bütün 175 ölkə. Mac (Apple Silicon) və Vision Pro əlçatanlığı Apple-ın default-unda
      (açıq) qalıb — app yalnız iPhone portretdir, istəsən söndür.
- [x] IPA quruldu: `dist/ios/lisany-1.0.0+1.ipa` (Associated Domains imzada).
- [x] 6.3" ekran görüntüləri hazırlandı: `store/screenshots/iphone-6.3/` (1206 × 2622, 6.9"-dən `sips` ilə).

Qalanlar (sən etməlisən):
- [ ] **Build yükləmə — Xcode Cloud** (istifadəçi qoşdu, 2026-12-09). İlk build «FlutterGeneratedPluginSwiftPackage cannot be accessed»
      ilə yıxıldı: CI-da Flutter yox idi. Düzəliş: `app/ios/ci_scripts/ci_post_clone.sh` (Flutter 3.50.2 + `flutter build ios
      --config-only`), təmiz nüsxədə `-resolvePackageDependencies` keçdi. Qalan: commit + push, workflow-da mühit dəyişənləri
      `UPDATE_API_URL`, `UPDATE_API_KEY` (Secret) — archive onlarsız dayanır. Xcode Cloud öz build nömrəsini qoya bilər
      (CFBundleVersion ≠ pubspec `+N`), TestFlight-da yoxla.
      **Xcode Cloud yoxlaması:** build 3 (`a2edd84`) uğurla keçdi, amma «Default» workflow-da yalnız **Build** əməliyyatı var.
      **Archive** (iOS, Deployment Preparation: TestFlight and App Store) olmadığı üçün App Store Connect-də build yoxdur.
      → **Düzəldildi (2026-12-09):** workflow-a Archive (scheme Runner, Distribution Preparation «App Store Connect») və
      `UPDATE_API_URL` əlavə olundu. **Qalan:** `UPDATE_API_KEY`-i (Secret) istifadəçi yazmalıdır, sonra build-i başlat (Start Build
      və ya `main`-ə push). Build əməliyyatı artıqdır (Archive onsuz da qurur), Xcode Cloud dəqiqələrini qənaət etmək üçün silmək olar.
- [ ] Alternativ (lokal yükləmə): `xcodebuild -exportArchive` «No Accounts with App Store Connect Access» verdi — Xcode-da hesab girişi yoxdur.
      Xcode → Settings → Accounts → Apple ID ilə daxil ol, sonra Xcode → Window → Organizer → Runner 1.0.0 (1) → Distribute App →
      App Store Connect → Upload. Və ya Transporter (Mac App Store) → `dist/ios/lisany-1.0.0+1.ipa`.
- [ ] Build gələndən sonra: export compliance sualları (bölmə 6), TestFlight daxili sınaq, versiya səhifəsində build-i seç.
- [ ] **Ekran görüntüləri:** versiya səhifəsi → App Previews and Screenshots → «iPhone with Dynamic Island (medium display)» →
      `store/screenshots/iphone-6.3/`-dakı 7 faylı sürüklə (01→07 sırası ilə). Brauzer avtomatlaşdırması fayl seçə bilmir.
- [x] (2026-12-09) Copyright və App Review əlaqə məlumatı AnaMuslim-dəki ilə eyni dolduruldu, «Sign-in required» söndürüldü, release «Manually».
- [ ] **Content Rights** (App Information): «Yes, … I have the necessary rights» — hüquqi təsdiqdir, Quran.com söz səsləri
      məsələsini (Risklər) həll edəndən sonra özün seç.
- [x] Release üsulu: «Manually release» (2026-12-09).
- [x] China mainland Availability-dən çıxarıldı (2026-12-09, 174 ölkə): «Add for Review» Security Assessment və AIGC bəyannaməsi
      tələb edirdi (dərs səsi TTS-dir). Çinə qayıtmaq üçün App Compliance-də ikisi də lazımdır.
- [x] Xcode Cloud build 5 uğurlu, App Store Connect-də VALID və versiya 1.0-a qoşulub (2026-12-09). 7 ekran görüntüsü yüklənib.
- [ ] «Add for Review»-u bloklayanlar: **Content Rights** (istifadəçi seçir) və build 5-in **Missing Compliance**-ı.
      Şifrələmə sualı: «Standard encryption algorithms…» → sonra «Fransada paylanacaq?». «Yes» → Fransa şifrələmə bəyannaməsi
      (ANSSI) sənədi lazımdır; «No» → əvvəl Availability-dən Fransanı çıxarmaq lazımdır. Qərar istifadəçinindir.
- [ ] Repo public (aşağıda), Quran.com icazəsi (Risklər) — review-a göndərməzdən əvvəl.

## 1. Göndərməzdən əvvəl (bir dəfə)

- [ ] **Repo public olsun** (2026-12-09: `github.com/cafarovceyxun/Lisany` girişsiz brauzerdə 404 verir — hələ açıq deyil) (`github.com/cafarovceyxun/Lisany`). İlk açılışda «Açıq mənbəli — kodu hər kəs görə bilər»
      yazılıb; repo açılmayıbsa Apple bunu yanlış iddia sayır (2.3). Hazırlıq edilib (2026-12-09): sir/IP/e-poçt yoxlaması,
      hədis tərcüməsi çıxarıldı, GPL-3.0 `LICENSE`, kök `README.md` (mənbələr və lisenziyalar).
- [x] **Serverdə** `/.well-known/apple-app-site-association`, `/support`, yeni Caddyfile (2026-12-09 yükləndi, Apple CDN görür).
      Yoxla: `curl -sI https://lisany.cafarovceyxun.com/.well-known/apple-app-site-association` → 200, `application/json`.
- [x] **App ID-də Associated Domains** (2026-12-09 portalda açıldı, IPA imzasında var). Xcode → Runner → Signing & Capabilities-də «Associated Domains» görünməlidir
      (entitlements faylı qoşulub, avtomatik imza capability-ni App ID-yə əlavə edir). `release_ios.sh` imzada yoxlayır.
- [x] **App Store Connect → Apps → +New App** (2026-12-09, id `6844906320`): iOS, ad `Lisany` (tutulubsa `Lisany: Ərəb dili`), SKU `lisany-ios`,
      bundle `com.cafarovceyxun.lisany`. Yaranandan sonra App Store linkini (`https://apps.apple.com/app/id…`)
      admin panelinə yaz: **App Store → Məcburi yeniləmə → Mağaza səhifəsi → Saxla** — [ ] hələ yazılmayıb.
- [ ] Telefonda passkey sınağı (simulyatorda iCloud Keychain yoxdur): qeydiyyat → açar yarat → çıx → açarla daxil ol.

## 2. App Information

| Sahə | Dəyər |
|---|---|
| Name | Lisany |
| Subtitle (30) | Ərəb dili · Mədinə kursu |
| Category | Education (əsas), Reference (ikinci) |
| Privacy Policy URL | https://lisany.cafarovceyxun.com/privacy |
| Support URL | https://lisany.cafarovceyxun.com/support |
| Price | Free, bütün ölkələr |
| Copyright | 2026 <adın soyadın, Apple Developer hesabındakı kimi> |
| Content Rights | «Does your app contain, show, or access third-party content?» → **Yes**: Quran mətni/tərcümələri
  Tanzil (CC BY 3.0), söz-söz məna Quranic Arabic Corpus (GNU GPL), qari səsləri (bax `content/SOURCES.md`). Hüququmuz var: pulsuz və reklamsız şərtlərlə |

**Dil.** App Store Connect-də Azərbaycan dili yoxdur. Əsas dil **Turkish** seçildi (2026-12-09, istifadəçinin qərarı), mətnlər Azərbaycancadır.

## 3. Mətnlər

**Promotional text (170):**
Mədinə kitabları ilə ərəb dili — izahlar Azərbaycan dilində. Pulsuz, reklamsız, hesabsız da işləyir.

**Keywords (100, vergüllə, boşluqsuz):**
ərəb,ərəbcə,arabic,Mədinə,madinah,Quran,qrammatika,dil,lüğət,təcvid,müəllim,dərs

**Description:**

```
Lisany ilə ərəb dilini Mədinə kursu ardıcıllığı ilə öyrən — bütün izahlar Azərbaycan dilindədir.

• Kitab 1–4: hər dərsdə qısa qrammatika izahı, lüğət və üç səviyyəli təmrinlər
• Dinləmə, cümlə qurma, sonluq seçmə və app-ın öz ərəb klaviaturası ilə yazma
• Quran məşqi: keçdiyin sözləri real ayələrdə tanı — qarilərin səsi ilə
• Səhvlərin təkrarı və bölmə təkrarları — öyrəndiyin unudulmasın
• Gündəlik xatırlatma və seriya
• Müəllim modu: sinif yarat, şagirdlərin irəliləyişini və səhvlərini gör (şagirdin razılığı ilə)

Pulsuz və reklamsızdır. Abunə, ödəniş və izləmə yoxdur.
Hesab məcburi deyil. Hesab açsan, e-poçt istənmir, irəliləyişin telefonunda şifrələnir və serverimiz onu oxuya bilmir.
Lisany açıq mənbəlidir.
```

**What's New (1.0):** İlk buraxılış.

## 4. App Privacy (anket)

Data collection → **Yes, we collect data** (yalnız hesab açanlardan):

| Növ | Linked | Tracking | Məqsəd |
|---|---|---|---|
| Identifiers → **User ID** (istifadəçi adı, hesab id-si) | Yes | No | App Functionality |
| Usage Data → **Other Usage Data** (keçilmiş dərs sayı, XP, tac, seriya, dərs səviyyələri — reytinq/dostlar/sinif üçün) | Yes | No | App Functionality |

Göstərilmir, çünki «collected» sayılmır: uçdan-uca şifrəli irəliləyiş, səhvlər və fəaliyyət. Server onları oxuya bilmir.
Müəllimə gedən nüsxə də müəllimin açarı ilə şifrəlidir. E-poçt, telefon, ad, yer, kontakt, diaqnostika, reklam ID-si
toplanmır. Bu cədvəl `app/ios/Runner/PrivacyInfo.xcprivacy` və `/privacy` səhifəsi ilə eyni olmalıdır. Birini dəyişəndə üçünü də dəyiş.

## 5. Age Rating

Bütün suallara «None / No». Bir istisna: istifadəçi adı reytinqdə görünür. «User-generated content» sualı varsa,
**Yes** de: ad 3–20 simvoldur, yalnız `a-z 0-9 _ .`, paylaşma default olaraq sönülüdür, admin gizlədə bilir.
Gözlənilən reytinq: 4+. Kids kateqoriyasına **daxil etmə**: xarici linklər var (mağaza, mailto), orada valideyn qapısı tələb olunur.

## 6. Export Compliance (hər build-də soruşulur)

- «Does your app use encryption?» → **Yes**. App irəliləyişi AES-256-GCM, X25519 və Argon2id ilə şifrələyir (HTTPS-dən əlavə).
- Exemptions (yalnız autentifikasiya / Apple OS şifrəsi) → **heç biri uyğun deyil**.
- «Standard encryption algorithms instead of, or in addition to, Apple's» → **Yes**. Hamısı standart alqoritmlərdir, xüsusi alqoritm yoxdur.
- **`ITSAppUsesNonExemptEncryption` Info.plist-də qəsdən yoxdur (2026-12-11).** Audit «hər build əl ilə təsdiq gözləyir»
  deyə `false` təklif etdi, amma `false` Apple-a «istisna olmayan şifrələmə yoxdur» bəyannaməsidir — yuxarıdakı cavablarla
  (AES-GCM/X25519/Argon2id, istisna yoxdur) ziddir, yanlış bəyannamə olar. Açarı yalnız ASC-də sual cavablanandan sonra qoy:
  `true` (+ Apple sənəd tələb edibsə verdiyi `ITSEncryptionExportComplianceCode`). Qərar istifadəçinindir.
- Fransa: App Store Connect Fransada paylama üçün ayrıca bəyannamə istəyə bilər. Hazırlıq yoxdursa, ilk buraxılışda
  Fransanı «Availability»-dən çıxarmaq olar. Ekranda soruşulanı oxu, bu bənd təxminidir.

## 7. App Review Information

- Sign-in required → **No** (demo hesab lazım deyil).
- Notes (English):

```
Lisany is a free, ad-free Arabic course (Madinah books) with explanations in Azerbaijani.

No sign-in is required: all lessons work without an account. The optional account (Progress tab → Hesab)
uses passkeys and a recovery code + password. No e-mail is collected. Progress is end-to-end encrypted on the device.
To test the account: Progress → Hesab → create, choose a password, save the recovery code, create a passkey
(needs iCloud Keychain on the device). The account can be deleted in-app: Hesab → Hesabı sil.

Teacher mode: on first launch answer "Bəli, müəlliməm" (Yes, I'm a teacher) to unlock all lessons and the class feature.
Students join a class only with a code and explicit consent.

Quran text and translations are from Tanzil (CC BY 3.0), word-by-word data from the Quranic Arabic Corpus,
recitation audio from real reciters. Their licenses require the app to stay free and ad-free.
The app's source code is public (GPL-3.0): https://github.com/cafarovceyxun/Lisany
```

- Contact: ad, e-poçt, telefon — App Store Connect-də özün yaz (repo açıqdır, bura yazma).

## 8. Ekran görüntüləri

**Dəyişib (2026-12-09):** ASC indi əsas ölçü kimi «iPhone with Dynamic Island (medium display)», 6.1"/6.3" istəyir
(1206 × 2622 və ya 1179 × 2556), 1320 × 2868-i oraya qəbul etmir. Yüklənən fayllar `store/screenshots/iphone-6.3/`-dadır
(`sips -z 2622 1206` ilə 6.9"-dən, nisbət fərqi 0.06%). Mənbə 6.9" (1320 × 2868) qalır.
App yalnız iPhone üçündür (`TARGETED_DEVICE_FAMILY = 1`), iPad görüntüsü lazım deyil.
Fayllar: `store/screenshots/iphone-6.9/` (iPhone 18 Pro Max simulyatoru, debug zolağı yoxdur).
Sıra: 01 təmrin («Əla!») · 02 dərs yolu · 03 qrammatika izahı · 04 nümunələr · 05 Quranda · 06 sözlər · 07 irəliləyiş.
Yenidən çəkmək: simulyatorda irəliləyişi `defaults write … flutter.<açar>` ilə doldur, `xcrun simctl status_bar <udid>
override --time 9:41 …`, `xcrun simctl io <udid> screenshot`, sonda `status_bar <udid> clear`.

## 9. Hər buraxılışda

1. `pubspec.yaml`: versiyanı və **+build nömrəsini** artır (Android ilə ortaq sayğac).
2. `zsh app/tool/release_ios.sh` → Transporter → App Store Connect-də yeni versiya → build → «What's New» → Submit.
3. Apple yayımlayandan **sonra**: admin paneli → **App Store** → versiya + build + «Nə yenidir» → Qaralama → Dərc et.
   Köhnə versiyadakılar «App Store-da yenilə» görəcək. Köhnə build-i bloklamaq lazımdırsa → «Məcburi yeniləmə».

## Risklər

- **Ad moderasiyası (1.2).** Reytinqdə istifadəçi adı görünür, app-da isə «şikayət et» düyməsi yoxdur, gizlətmə yalnız
  SQL/admin ilədir. Apple soruşsa: paylaşma default sönülüdür, ad yalnız hərf/rəqəmdir, gizlətmə 24 saat ərzində.
  Daha etibarlısı profildə «Adı şikayət et» düyməsi əlavə etməkdir.
- **«Açıq mənbəli»:** repo public olmayınca göndərmə.
- **Quran.com söz səsləri:** istifadə şərtləri yazılı şəkildə təsdiqlənməyib (`content/SOURCES.md`). Göndərməzdən əvvəl
  Quran.com-dan yazılı icazə al və ya şərtləri yoxla. Ayə səsi (EveryAyah, Bəsfər) və Tanzil mətni problemsizdir.
- **Passkey:** AASA serverdə yoxdursa və ya Associated Domains imzada deyilsə, iOS-da hesab yaratmaq «domen təsdiqi»
  xətası verir. Reviewer bunu «broken feature» sayar.
