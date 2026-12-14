# Blender ilə dərs şəkilləri — plan (2026-12-14)

Məqsəd: lüğət və qrammatika üçün vahid üslublu 3D şəkillər. Hamısı **skriptlə** yaranır (`blender -b -P`), əl ilə
çəkilmir. Beləcə 150 şəkil bir əmrlə yenidən render olunur, üslub dəyişəndə hamısı birlikdə dəyişir.

## Vəziyyət (2026-12-14)

| | Say |
|---|---|
| Kursda söz (`Vocab`) | ~688 |
| Şəkli olan | 178 manifest girişi (164 SVG, 14 AI), app-da 3.9 MB JPEG |
| Yoxlama gözləyən (`needs_audit`) | 28 — insan (11), heyvan (3), göz/qulaq, mücərrəd sözlər |
| Şəkli olmayan | 524 — ~234-ü fel, ~10 müqayisə dərəcəsi, ~20 əvəzlik/işarə, qalanı mücərrəd |

Şəkillər artıq təmrinlərdə görünür (`exerciseImage`, `vocabImageOf`, `exercise_screen.dart`) və lüğət kartında
(`lesson_screen.dart`). Yəni lüğət şəkli üçün **app kodu dəyişmir**: render → `manifest.json` → `build_vocab_images.py`.

## Təsvir qaydası (istifadəçinin qərarı, 2026-12-14)

- **Canlı varlıq (insan, heyvan) göstərilə bilər, amma üzdə göz, burun, ağız olmur.** Baş hamar formadır, üzün
  cizgiləri yoxdur. Fiqur həmçinin arxadan, yandan və ya uzaqdan göstərilə bilər.
- **Bədən üzvü ayrıca göstərilə bilər:** burun, qulaq, göz, əl, ayaq, baş, üz (`وَجْهٌ`). Bunlar yalnız həmin sözün
  kartında olur, bədəndən ayrı, tək hissə kimi. Fiqurun üstündə üz cizgisi olmur.
- Qadın fiqurları örtülüdür (hicab, uzun paltar), kişi fiqurları uzun geyimdədir. Bu, mövcud `ab.jpg` üslubudur.
- *Təklif, təsdiq gözləyir:* peyğəmbər, mələk və müqəddəs şəxs təsvir edilmir. `مَلَكٌ` kimi sözlər nur və ya
  mücərrəd formayla verilir. Allah-ın sifətlərini (`سَمِيعٌ`, `بَصِيرٌ`, `رَحِيمٌ`) qulaq/göz şəkli ilə vermə,
  bunlar şəkilsiz qalsın.

## Üslub

- Fon `#16181B` (`C.bg`-yə yaxın, kartda kənar görünməsin), əsas rənglər mövcud SVG palitrasından götürülür:
  qızılı `#D6B46A`, zümrüd `#6FCF97`, mavi `#5BA8C9`, qırmızı `#E5737A`.
- Yumşaq «oyuncaq / gil» görünüşü: yuvarlaq kənarlar, mat material, bir əsas işıq, arxadan zəif qızılı parıltı.
- **Fiqur — kapsul bədən + kürə baş** (taxta oyuncaq kimi). Bu formada üz cizgisi təbii olaraq yoxdur və qayda
  modeldə qorunur, hər şəkildə ayrıca yoxlanmağa ehtiyac qalmır.
- Kamera: lüğət üçün 3/4 bucaq, ön qoşma seriyası üçün **bütün seriyada eyni kamera**. Fərq yalnız əşyanın
  yerindədir.
- Render: Eevee (sürətli), 1024 px PNG → mövcud `sips` addımı → 512 px JPEG (~25 KB).

## Texniki quruluş

```
content/blender/
  PLAN.md            ← bu fayl
  scenes.json        ← hər şəkil: id, slug, şablon (object | figure | spatial | compare | count | body), parametrlər
  render.py          ← Blender daxilində işləyir: scenes.json-u oxuyur, səhnəni qurur, render edir
  lib/               ← ortaq hissələr: palitra, işıq, kamera, fiqur, ön qoşma qutusu (Python, bpy)
content/vocab_images/3d/<slug>.png   ← render çıxışı (manifestdə `file: "3d/<slug>.png"`, `source: "blender"`)
```

- İşlətmə: `blender -b -P content/blender/render.py -- --only fi,ala` (bir neçə şəkil) və ya `--all`.
  `--sheet` bütün renderləri bir şəbəkə PNG-sində toplayır ki, yoxlamaq rahat olsun.
- Model **yalnız kodla** qurulur (primitivlər, modifikatorlar). Hazır model lazım olsa yalnız CC0 mənbə götürülür
  (Poly Haven, Kenney) və `content/SOURCES.md`-ə yazılır. Repo açıqdır, Canva və ya pullu elementlər olmaz.
- `.blend` faylı saxlanmır, səhnəni skript qurur. Blender versiyası `render.py`-da yoxlanır və yazılır, çünki versiya
  dəyişəndə render bir az fərqlənə bilər.
- **Git:** `3d/*.png` izlənmir (`.gitignore`, ~150 × 300 KB). App-a düşən JPEG-lər isə izlənir. Təzə klonda app yenə
  qurulur, render yalnız şəkli dəyişəndə lazımdır.
- `build_vocab_images.py` alt qovluğu onsuz da dəstəkləyir: ad `Path(file).stem`-dən götürülür. Eyni şəkli bir neçə
  söz paylaşa bilər (`كَتَبَ` / `يَكْتُبُ` → `katab.png`).

## Mərhələlər

### 0. Quraşdırma və üslub sınağı
- [x] Blender quraşdır (`brew install --cask blender`) — 5.3.1, 2026-12-14
- [x] `render.py` + `lib/` skeleti, palitra, işıq, kamera. Kölgə döşəməsi Shader to RGB ilədir (Eevee-də shadow catcher yoxdur),
  `LIT_LEVEL` = `--calibrate` ölçüsü (1.40) — işığı dəyişsən yenidən ölç. Bir şəkil ~8 s.
- [x] 4 sınaq şəkli: `كِتَابٌ` (yoxlama gözləyən AI şəkli), `رَجُلٌ` (üzsüz fiqur), `فِي` + `تَحْتَ` (ön qoşma qutusu)
- [x] Mövcud şəkillərlə yan-yana müqayisə (`--compare`, 60 px-də də: `--cell 60`)
- [x] Simulyatorda kartda bax (`/ios-check`) — Dərs 1 lüğət kartı, 2026-12-14
- [x] **Qərar nöqtəsi:** istifadəçi 4 sınaq şəklini bəyəndi (2026-12-14).
- **(2026-12-14, sonra) 19 şəkil app-da sınandı, istifadəçi: «köhnə şəkillər daha yaxşı idi».** Manifest və JPEG-lər
  köhnə AI/SVG şəkillərinə qaytarıldı (HEAD ilə bayt-bayt eyni). Renderlər `content/vocab_images/3d/`-də qalıb, skriptlər
  də. Mövcud şəkli Blender-lə **əvəz etmə** — istifadəçi açıq istəməsə. Davam edilsə, yalnız şəkli olmayan sözlər üçün
  (fellər, qrammatika səhnələri) və üslub əvvəlcə köhnə SVG-lərə yaxınlaşdırılmalıdır (yastı rəng, kontur).
- **(2026-12-14) İstifadəçi: «köhnə üsulla davam».** Yeni şəkillər SVG ilə çəkilir (`content/SOURCES.md` → «Lüğət şəkilləri»);
  Blender yolu dayandırılıb. İlk partiya: Kitab 2-nin 10 feli/sifəti (18 söz).

### 1. Yoxlama gözləyən 28 şəkli əvəz et
- [x] İnsan (11): `رَجُلٌ أَبٌ أُمٌّ أَخٌ أُخْتٌ ابْنٌ بِنْتٌ وَلَدٌ امْرَأَةٌ قَوْمٌ نَاسٌ` — üzsüz fiqurlar (`lib/people.py`)
- [x] Heyvan (3): `حِمَارٌ جَمَلٌ نَاقَةٌ` — gözsüz, yumşaq formalar (`lib/animals.py`; نَاقَةٌ = dəvə + körpəsi, جَمَلٌ = yəhərli)
- [x] Bədən: `عَيْنٌ أُذُنٌ` (göz — dərsdə `يَدٌ` ilə bədən üzvü kimi keçir, köhnə şəkil bulaq idi), əşya: `كِتَابٌ سَاعَةٌ مَالٌ`
- [ ] Qalan 9 yoxlama gözləyən SVG (`آيَةٌ بَلَدٌ حَدِيثٌ عَالِمٌ عِلْمٌ لُغَةٌ غَنِيٌّ كَلِمَةٌ شَهْرٌ`) — mücərrəddir, istifadəçi baxıb qərar versin
- [x] **Qohumluq tələsi:** «ata», «qardaş», «oğul» tək fiqurda bir-birindən seçilmir. Kontekst lazımdır: ata + uşaq,
  vurğulanan fiqur qızılı altlıqda. Yoxsa şəkilli seçim sualında iki cavab düz görünər.
  Həll: hər söz öz səhnəsi (`family` şablonu, `highlight`); `vocab_images_test` insan sözlərinin şəkil paylaşmadığını yoxlayır.
- [ ] Yeni 17 şəkil manifestdə `needs_audit: true`-dur (kitab və kişi istisna) — istifadəçi baxıb `false` etsin

### 2. Məkan seriyası (bir səhnə, bir kamera)
- [ ] Qutu + top: `فِي عَلَى تَحْتَ أَمَامَ خَلْفَ بَيْنَ عِنْدَ مَعَ`
- [ ] Hərəkət: `مِنْ إِلَى دَخَلَ خَرَجَ` — ox və ya iki faza (top qutudan çıxır)
- [ ] Yaxın/uzaq: `قَرِيبٌ بَعِيدٌ هَذَا ذَلِكَ تِلْكَ` — eyni əşya, fərqli məsafə
- [ ] Mövcud 15 `spatial` SVG ilə müqayisə: yenisi aydın deyilsə köhnəsi qalır

### 3. Fellər (fəaliyyətdə olan üzsüz fiqur)
- [ ] Şəklə gələn felləri seç (~35): yazır, oxuyur, yeyir, içir, açır, daşıyır, baxır, eşidir, girir, çıxır, oturur,
  qalxır, gedir, qayıdır, verir, götürür, səcdə edir… `ظَنَّ`, `زَعَمَ` kimi mücərrəd fellər şəkilsiz qalır.
- [ ] Bir kök, bir şəkil: keçmiş və indiki zaman eyni şəkli paylaşır (zaman şəkildən oxunmur)
- [ ] Fiqur üçün 6–8 poza qur (`lib/poses.py`), əşyalar ayrıca (qələm, kitab, fincan, qapı)

### 4. Qrammatika səhnələri (yeni təmrin növü — app kodu lazımdır)
- [ ] **Say:** 1 / 2 / 3+ əşya → `كِتَابٌ / كِتَابَانِ / كُتُبٌ`. Ərəbcədə ikilik (müsənna) azərbaycanlı üçün yenidir,
  şəkil bunu birbaşa göstərir.
- [ ] **Əvəzliklər:** `هُوَ هِيَ هُمَا هُمْ هُنَّ أَنْتُمَا نَحْنُ` — fiqurların sayı və geyimi (kişi/qadın), «sən/siz»
  üçün göstərici ox
- [ ] **Müqayisə:** `أَكْبَرُ أَصْغَرُ أَكْثَرُ أَقَلُّ أَقْرَبُ أَعْلَى` — iki əşya yan-yana, biri vurğulanır
- [ ] App: lüğətdən ayrı `sceneImages` xəritəsi (səhnə id → asset) və «şəklə uyğun formanı seç» sualı. Dizayn
  ayrıca müzakirə olunur: harada istifadə olunacaq, neçə səviyyədə, yanlış variantın ikinci düzgün cavab olmaması.

### 5. Bədən üzvləri (ayrıca)
- [ ] `رَأْسٌ وَجْهٌ عَيْنٌ أُذُنٌ يَدٌ رِجْلٌ صَدْرٌ` — tək hissə, neytral oyuncaq üslubu

### 6. Sonra (isteğe bağlı)
- [ ] **Məxrəc animasiyası:** ağızın yan kəsiyi, hərfin çıxış yeri (ح/ه, ص/س, ق/ك, ع), 2–3 s döngü. Flutter
  animasiyalı WebP-ni `Image.asset` ilə oynadır, yeni paket lazım deyil. ~28 × 150 KB. Əlifba dərsi və ya tələffüz
  bölməsi olmadan yeri yoxdur, ona görə əvvəl o bölmə planlanmalıdır.
- [ ] Mağaza videosu / Reels üçün qısa render (sayt, App Store önizləməsi)

## Yoxlama

- Hər render partiyasından sonra `--sheet` ilə şəbəkəyə bax; təsvir qaydasına uyğundurmu?
- Manifestdə yeni şəkil `needs_audit: true` ilə başlayır, istifadəçi baxandan sonra `false` olur.
- `python3 content/tools/build_vocab_images.py` → `/verify` (`vocab_images_test` faylın varlığını yoxlayır) →
  `/ios-check` (kartda və təmrində necə görünür).
- Ölçü büdcəsi: +150 şəkil ≈ +4 MB APK (indi 58 MB). Animasiyalar APK-ya getmir, endirilən paket kimi gedir.

## İş bölgüsü

| Kim | Nə |
|---|---|
| İstifadəçi | Blender quraşdırmaq, üslub seçmək (mərhələ 0), şəkilləri yoxlamaq (`needs_audit`), 4-cü mərhələnin dizayn qərarı, «təklif» qaydalarının təsdiqi |
| Claude | `render.py`/`lib/`, `scenes.json`, manifest və build, app kodu (mərhələ 4), testlər |
