# Lisany — App Store-a çıxış

Hazırlanıb: 2026-12-09. App: `com.cafarovceyxun.lisany`, Team `G442RZYG7Y`, versiya `pubspec.yaml`-dan.
Buraxılış: `zsh app/tool/release_ios.sh` → Transporter. Ekran görüntüləri: `store/screenshots/iphone-6.9/`.

## 1. Göndərməzdən əvvəl (bir dəfə)

- [ ] **Repo public olsun** (`github.com/cafarovceyxun/Lisany`). İlk açılışda «Açıq mənbəli — kodu hər kəs görə bilər»
      yazılıb; repo açılmayıbsa Apple bunu yanlış iddia sayır (2.3). Hazırlıq edilib (2026-12-09): sir/IP/e-poçt yoxlaması,
      hədis tərcüməsi çıxarıldı, GPL-3.0 `LICENSE`, kök `README.md` (mənbələr və lisenziyalar).
- [x] **Serverdə** `/.well-known/apple-app-site-association`, `/support`, yeni Caddyfile (2026-12-09 yükləndi, Apple CDN görür).
      Yoxla: `curl -sI https://lisany.cafarovceyxun.com/.well-known/apple-app-site-association` → 200, `application/json`.
- [ ] **App ID-də Associated Domains.** Xcode → Runner → Signing & Capabilities-də «Associated Domains» görünməlidir
      (entitlements faylı qoşulub, avtomatik imza capability-ni App ID-yə əlavə edir). `release_ios.sh` imzada yoxlayır.
- [ ] **App Store Connect → Apps → +New App:** iOS, ad `Lisany` (tutulubsa `Lisany: Ərəb dili`), SKU `lisany-ios`,
      bundle `com.cafarovceyxun.lisany`. Yaranandan sonra App Store linkini (`https://apps.apple.com/app/id…`)
      admin panelinə yaz: **App Store → Məcburi yeniləmə → Mağaza səhifəsi → Saxla**.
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

**Dil.** App Store Connect-in metadata dilləri arasında Azərbaycan dili yoxdursa, əsas dil **English (U.K.)** olsun,
təsvir isə aşağıdakı Azərbaycanca mətn (təsvir istənilən dildə ola bilər). İstəsən Turkish lokalizasiyası da əlavə et.

## 3. Mətnlər

**Promotional text (170):**
Mədinə kitabları ilə ərəb dili — izahlar Azərbaycan dilində. Pulsuz, reklamsız, hesabsız da işləyir.

**Keywords (100, vergüllə, boşluqsuz):**
ərəb,ərəbcə,arabic,Mədinə,madinah,Quran,qrammatika,dil,lüğət,təcvid,müəllim,dərs

**Description:**

```
Lisany ilə ərəb dilini Mədinə kursu ardıcıllığı ilə öyrən — bütün izahlar Azərbaycan dilindədir.

• Kitab 1 və Kitab 2: hər dərsdə qısa qrammatika izahı, lüğət və üç səviyyəli təmrinlər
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

6.9" iPhone (1320 × 2868), tələb olunan yeganə ölçüdür. Qalan iPhone ölçülərini Apple bundan kiçildir.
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
