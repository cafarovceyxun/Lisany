# CLAUDE.md — Lisany (ərəb dili, Mədinə metodu)

Bu fayl hər Claude Code sessiyasına avtomatik yüklənir. Burada layihənin **koddan görünməyən**
qaydaları var: iş axını, tələlər, hansı sənədin harada olduğu. Qaydaların çoxu AnaMuslim
(`~/Desktop/AnaMuslim/CLAUDE.md` + `docs/DEVELOPMENT.md`) layihəsindən götürülüb və Flutter-ə
uyğunlaşdırılıb (2026-12-07).

## Layihə

**Lisany** (2026-12-08-də ad seçildi; əvvəlki iş adı "AnaMuslim Ərəbcə"). Mədinə kitabları ardıcıllığı ilə ərəb dili öyrənmə app-ı, izahlar Azərbaycan dilində, **tam pulsuz
və reklamsız** (bu həm də Tanzil tərcümələri və Quranic Arabic Corpus lisenziyalarının şərtidir —
reklam/ödəniş təklif etmə).

- `app/` — Flutter app (iOS + Android). Hazırda UI prototipi, demo data.
- `content/raw/` — xam məlumat (**dəyişdirilmir**), `content/tools/` — paket quran skriptlər,
  `content/audio/` — qari səsləri.
- AnaMuslim-in özü ayrıca layihədir (Kotlin/KMP, `~/Desktop/AnaMuslim`) — oradan yalnız oxu, ora
  yazma.

## Sessiyaya başlayanda oxu

| Mövzu | Fayl |
|---|---|
| Plan, qərarlar, lisenziyalar, yol xəritəsi | `Ərəbcə öyrənmə app planı.md` (~34 KB) — lazım olan bölməni oxu (`## 17. Bu həftə` növbəti addımlardır) |
| Məzmun mənbələri və build | `content/SOURCES.md` |

İş bitəndə plandakı `- [ ]` qutularını yenilə.

## Layihə skilləri (`.claude/skills/`)

| Skill | Nə edir | Mənbə |
|---|---|---|
| `/verify` | `flutter analyze` + `flutter test` düzgün PATH ilə | AnaMuslim `/verify`-dan uyğunlaşdırılıb |
| `/ios-check` | simulyatorda aç və gör (attach → `flutter build ios --simulator` → launch → screenshot) | AnaMuslim `/ios-check`-dən uyğunlaşdırılıb |
| `frontend-design` | yeni ekran/dizayn üçün istiqamət | Anthropic, Apache-2.0 — [github.com/anthropics/skills](https://github.com/anthropics/skills) |

AnaMuslim-in qalan skilləri gətirilməyib: `dep-check`, `dup-scan`, `dead-scan`, `plan-status`
Kotlin/KMP-yə və ya oradakı 433 KB-lıq plana xasdır; `r8-analyzer`, `perfetto-trace-analysis`,
`android-intent-security`, `android-cli` native Android üçündür — Android buraxılışına
(R8/deep link) çatanda `~/Desktop/AnaMuslim/.claude/skills/`-dən kopyalamaq olar.

Sessiya bitəndə build daemon-ları **SessionEnd hook-u ilə avtomatik** söndürülür
(`.claude/settings.json` → `.claude/hooks/stop-daemons.sh`).

## İş qaydaları

1. **Commit-i həmişə istifadəçi edir.** Commit etmə və "commit edim?" deyə soruşma —
   dəyişiklikləri işlək ağacda hazır saxla. Git qaydaları aşağıda, «Git» bölməsində.
2. **Flutter PATH-da deyil:** hər əmrə `export PATH="$HOME/development/flutter/bin:$PATH"` prefiksi.
3. **Yoxlama:** `app/`-da hər Dart dəyişikliyindən sonra `/verify` (analyze + test). UI-a toxunubsa
   bu **kifayət deyil** — `/ios-check` ilə ekranı simulyatorda gör.
4. **Android build-dən sonra daemon-ları söndür:** `zsh .claude/hooks/stop-daemons.sh`.
   Flutter-in Android build-i arxada Gradle daemon (~700 MB) və Kotlin compile daemon(lar)ı qoyur,
   build bitəndən sonra da yaşayırlar; `gradlew --stop` Kotlin daemon-larını söndürmür, skript
   ikisini də söndürür. Build uğurlu olsa da, olmasa da işlət. (Hook sessiya sonunda da işlədir,
   amma uzun sessiyada RAM saatlarla tutulu qalır.) Dart/Flutter daimi daemon saxlamır.
5. **Emulyatoru/simulyatoru soruşmadan başlatma** — `/ios-check`-in `attach` addımı istisnadır.
6. **AnaMuslim produksiya tətbiqinə toxunma:** cihazda `com.cafarovceyxun.anamuslim` (Play Store) və
   App Store-dakı AnaMuslim istifadəçinin canlı tətbiqidir. Bu app-ın id-ləri:
   iOS və Android `com.cafarovceyxun.lisany` (2026-12-08-ə qədər `az.anamuslim.*` idi — telefonda
   köhnə id ilə ayrıca app kimi qala bilər). Dart paketi `lisany` (`package:lisany/...`).
7. **Sirr saxlayan çıxışı heç vaxt xam çap etmə** — `~/.anamuslim-*.env`, Supabase açarları, Azure
   TTS açarı və s. Yalnız açarın varlığını/uzunluğunu yoxla.
8. **İş bölgüsü:** mexaniki/təcrid olunmuş tapşırıqlar (məzmun JSON-u, toplu yoxlama) → paralel
   Sonnet subagent; dizayn-həssas, coupling-ağır işlər → əsas model özü. Subagent-lər
   `pubspec.yaml`-a toxunmur. Paralel subagent worktree ilə işləyirsə, əvvəl istifadəçi commit
   etməlidir (worktree son commit-dən yaranır, commit olunmamış iş orada görünmür).

## Git

Repo 2026-12-07-də yaradıldı (`git init -b main`, `~/Desktop/Arabic` kökü). Remote: `github.com/cafarovceyxun/Lisany`
(2026-12-09) — **açıq (public) olacaq**: repoya IP, şəxsi e-poçt, açar yolu, müəllif hüquqlu mətn yazma
(server `~/.ssh/config`-dəki `lisany` adı ilə, bax `backend/README.md` → «SSH»).

- **Tək branch: `main`.** Branch, tag, stash, `reset`, `rebase`, `checkout -- <fayl>` kimi
  tarixçəni/işlək ağacı dəyişən əmrləri soruşmadan işlətmə. Oxu əmrləri (`status`, `diff`, `log`,
  `show`, `blame`) sərbəstdir.
- **Remote yaratma, push etmə** — GitHub reposu açmaq (public/private) istifadəçinin qərarıdır.
  AnaMuslim `github.com/cafarovceyxun/AnaMuslim`-dədir; bu app üçün ayrıca repo lazım olacaq.
- **İzlənməyənlər (`.gitignore`):** sirlər (`*.env`, keystore, `local.properties`,
  `.claude/settings.local.json`), build çıxışları, `.idea/`, və **`content/audio/` (~3.8 GB)** —
  `content/tools/fetch_audio.py` ilə yenidən çəkilir. App-a lazım olan audio `app/assets/audio/`-dadır
  və izlənir. Həmçinin izlənmir: kökdəki qrammatika PDF-ləri və `content/raw/hadith*.json` (Müheymin — müəllif
  hüquqlu, repo açıqdır), TTS sınaqları
  `content/tts_samples/` və app-a düşməyən `content/tts_cloud/`. `content/raw/**` `.gitattributes`-də `-text`-dir
  (Tanzil faylı CRLF-dir, bayt-bayt saxlanır). Flutter-ə xas qaydalar `app/.gitignore`, `app/android/.gitignore`, `app/ios/.gitignore`-dadır.
- **İzlənənlər:** kod, `content/raw/` (~5 MB, hədis xaric; mənbə məlumatı — dəyişdirilmir), `content/tools/`,
  plan, `CLAUDE.md` və `.claude/` (skillər, hook — worktree agentləri də bunları görməlidir). Repo açıqdır:
  bu fayllara da sir/şəxsi məlumat yazma.
- **İşi təhvil verəndə** `git status --short` ilə nəyin dəyişdiyini göstər və yoxla ki, sirr və ya
  5 MB-dan böyük yeni fayl əlavə olunmayıb.
  Yeni böyük/yenidən yaradıla bilən çıxış yaranırsa, onu `.gitignore`-a əlavə et.
- `core.quotepath = false` qoyulub — Azərbaycan hərfli fayl adları (`Ərəbcə öyrənmə app planı.md`)
  `git status`-da oxunaqlı görünür.

## Kod konvensiyaları və tələlər

Yeni tələ tapanda **bura yaz**, tarixi ilə.

- **(2026-12-14) Şəkildə canlı varlıq — üzsüz** (istifadəçinin qərarı): insan/heyvan göstərilə bilər, amma göz, burun, ağız
  olmur. Bədən üzvü (burun, qulaq, göz, üz) yalnız həmin sözün kartında, ayrıca, tək hissə kimi. AI/Blender promptuna və
  `scenes.json`-a bunu yaz. Blender şəkil planı: `content/blender/PLAN.md` (skriptlə render, `.blend` saxlanmır).
  Render: `blender -b -P content/blender/render.py -- --only <slug>` → `content/vocab_images/3d/` (izlənmir), manifestdə
  `file: "3d/<slug>.png"`, sonra `build_vocab_images.py`. Eevee-də shadow catcher yoxdur — döşəmə Shader to RGB ilədir,
  işığı dəyişsən `--calibrate` ilə `LIT_LEVEL`-i yenidən ölç. **İstifadəçi köhnə AI/SVG şəkillərini Blender renderlərindən üstün tutdu və yeni şəkillər üçün də köhnə üsulu seçdi** (2026-12-14) —
  Blender işlətmə; yeni lüğət şəkli = `svg/<slug>.svg` (mövcud `defs` başlığı ilə) + Inkscape PNG, `content/SOURCES.md` → «Lüğət şəkilləri».
  Fel şəkli mövcud əşya şəklindən fərqlənməlidir (yazdı ≠ qələm, açdı ≠ qapı) — əvvəl oxşar şəkillərə bax.

- **Material import:** `package:flutter/material.dart` yox, `package:material_ui/material_ui.dart`
  (Flutter 3.50-də Material ayrıca paketdir; `google_fonts` 9 onu işlədir, qarışdırsan TextTheme
  tipləri toqquşur).
- **Bütün app-ı RTL etmə.** İnterfeys Azərbaycan dilindədir (LTR). Ərəb mətnini ayrıca
  `Directionality(textDirection: TextDirection.rtl)` / `textDirection:` ilə sar. AnaMuslim-də
  ərəbcə interfeys bütün düzülüşü çevirib ikonları, geri düyməsini və sıra ilə düzülmüş elementləri
  tərsinə çevirmişdi.
- **Quran mətni dəyişdirilmir** (Tanzil CC BY 3.0): normallaşdırma, hərəkə silmə yalnız müqayisə
  üçün kopyada; göstərilən mətn orijinaldır. Quran üçün **TTS qətiyyən yox** — yalnız real qari.
- **Funksiya mövcud deyilsə UI onu təklif etməsin.** Səssizcə heç nə etməyən düymə çökmədən də
  pisdir. Davranış callback-ini opsional `= () {}` default ilə vermə — `required` et ki, analizator
  hər çağırış yerini göstərsin.
- **Jest kadrında `SharedPreferences`-ə yazma:** slayder/sürüşdürmədə dəyəri `onChanged`-də yox,
  `onChangeEnd`-də (və ya debounce ilə) saxla. AnaMuslim-də hər kadrda bütün ayarlar faylının
  yenidən yazılması jank verirdi.
- **(2026-12-08) `app/` bir dəfə itib:** build gedərkən qovluq `Arabic/Arabic/`-ə köçürülüb, `app/`
  üstünə yazılıb; Gemini onu `flutter create` + söhbət jurnallarından bərpa edib (iOS/Android
  qovluqları təzə şablondur). Dərs: build/agent işləyərkən layihə qovluğunu köçürmə, və **ilk
  commit-i gecikdirmə**. Bərpa üçün faydalı mənbə: debug build-in `kernel_blob.bin`-i (məs.
  simulyatordakı `Lisany.app/Frameworks/App.framework/flutter_assets/`) bütün `lib/` mənbəyini
  saxlayır.
- **Sual həmzəsi + الـ = آلْ** (`آلْبَابُ جَدِيدٌ؟`), `أَالْبَابُ` yazma (Şəkərov, qrammatika 1-2, s. 122).
- **Fel cəm fail-dən əvvəl gələndə təkdə qalır:** `ذَهَبَتِ الْبَنَاتُ`, `ذَهَبْنَ الْبَنَاتُ` yox.
- **(2026-12-11) İltiqa-us-sakinəyn:** sükunlu son vəsl həmzəsindən (الـ, ابْن, اسْم…) əvvəl hərəkə alır — `قَرَأَتِ الْقُرْآنَ`,
  `لَمْ يُفْتَحِ الْبَابُ`, `اُكْتُبِ الدَّرْسَ`, `هُمُ الَّذِينَ`, `كَتَبْتُمُ الدَّرْسَ`. `test/iltiqa_test.dart` bütün doldurulmuş
  cümlələri yoxlayır (17 səhv tutdu, çoxu yeni L4–5-də). Düzəldəndə yalnız `options`/cümləni dəyiş — `focus` lüğətdəki əsas
  formada (`خُذْ`) qalır, yoxsa `app_state_test` «lüğətdə yoxdur» deyir. Distraktorda da eyni hissə kəsrəli olsun ki, cavab kəsrədən tapılmasın.
- **Qrammatika mənbəyi:** kökdəki 3 PDF (Elşən Şəkərov, Mədinə kursu qrammatikası 1-2, 3, 4).
  Ərəb mətni PDF-də köhnə şrift kodlaşmasındadır — mətn çıxarışında qarışıq çıxır, ərəbcəni
  səhifəni şəkil kimi açıb oxu; dərs başlıqları da şifrəlidir (`ÄßÐÑ` = "DƏRS").
- **(2026-12-08) Cümlə qurma (`order`) yoxlaması dəqiq sətir müqayisəsidir** — distraktor söz
  başqa *düzgün* cümlə qurmağa imkan verməsin (məs. `ذَهَبَتِ الْبَنَاتُ` cavabında `ذَهَبْنَ`
  distraktoru `الْبَنَاتُ ذَهَبْنَ…` düzgün variantını açır; `لِي`-nin yanında `عِنْدِي` də belədir).
  Cəm qırıq (`الرِّجَالُ`) qadın feli ilə də işlənə bilər — onu "səhv" variant kimi vermə.
  **(2026-12-11) Başqa düzgün sıra varsa `orderAlts`-a yaz** (Kitab 3–4: JSON `order_alts`) — `acceptsOrder` onları da qəbul edir,
  test alternativin cavabla eyni sözlərdən qurulduğunu və iltiqanı yoxlayır. Qəbul olunan: feli cümlədə ön qoşmalı ifadənin/zərfin
  fail və ya məfuldan əvvələ keçməsi, zaman zərfinin cümlə əvvəlinə keçməsi. Qəbul olunmayan (işarələnmiş): ifadəni felin özündən
  qabağa çəkmək (həsr), müəyyən mübtəda ilə xəbərin yerini dəyişmək. İltiqa kəsrəsi (`خَرَجَتِ`) qonşunu onsuz da bağlayır.
- **Təmrində peyğəmbərlər haqqında uydurma fakt yazma** (neçə övladı var, harada neçə il qalıb) —
  belə cümlələrdə ümumi isim işlət (`الرَّجُلُ`). Elmi cəhətdən yanlış cümlə də yox («ay ulduzdan böyükdür»).
- **Səviyyələr (2026-12-10-dan 5):** hər dərsin `exercises` (1-ci), `level2`…`level5` siyahısı var — hər biri 15 təmrin,
  id-lər `q{n}_16–30`, `31–45`, `46–60`, `61–75`, fayllar `app/lib/data/levels/levels_unitN.dart`. Adlar `levelNames`
  (`level_sheet.dart`): Tanışlıq, Məşq, Çətin, Möhkəmləndirmə, Ustalıq. Boş səviyyə vərəqdə «TEZLİKLƏ» görünür
  (`Lesson.hasLevel`, `nextLevel`). Tac (`crowns`, `isMastered`) = bütün 5 səviyyə; server tacı müştərinin xülasəsindən götürür.
  **(2026-12-14) Növbəti dərs əvvəlkinin 3-cü səviyyəsində açılır** (`AppState.unlockLevel`, `unlocksNext`, `requiredLevels` — boş
  səviyyə tələb olunmur), səviyyə **3 səhvə qədər** (`maxLevelMistakes`) dərhal keçilir (`levelPassed`; 2026-12-15, əvvəl yalnız səhvsiz idi). Çox səhvdə
  `recordLevelAttempt` onu `pendingLevels`-ə yazır (cihaza aid, sinxronlanmır), dərsin bütün səhvləri düzələndə `completeFixedLevel` tamamlayır
  («Səhvləri düzəlt» və Təkrar). `isDone(n)`
  hələ də «1-ci səviyyə keçilib» deməkdir (öyrənilən sözlər, təkrar, `lessonsDone` ona bağlıdır) — açılma üçün `isDone(n-1)` yazma,
  `unlocksNext(n-1)` yaz. Bitmiş, amma növbətini açmayan ən son dərs `LessonStatus.current`-dir («DAVAM ET») — ona toxunanda
  izah yox, səviyyə vərəqi açılır (`isDone` yoxla, `st == done` yox). Bağlı düyün səbəbini `lockedReason` ilə deyir.
- **(2026-12-10) Choice/ending sualında `tr`** — düzgün doldurulmuş cümlənin tərcüməsi, «Yoxla»dan sonra
  `QuizFooter.translation` göstərir (`translationOf`). Yeni choice/ending sualı `tr`-siz yazma (test yoxlayır).
  Səhvdə izah `explainOf`: müəllif `hint`-i, yoxdursa `focus` sözlərinin mənası (`gloss`); match-də qarışdırılan sözlər.
- **(2026-12-10) Boşluq (`___`) `WidgetSpan`-dır** (`_BlankSentence`): əvvəl altdan xətli boşluq simvolları idi, sətrin
  sonuna/kənarına düşəndə xətt çəkilmirdi. Cümlə qurmada seçilən söz bankda **boz yer tutan** kimi qalır (`_Chip(used:)`) —
  bankdan silmə, qalan sözlər mərkəzə sürüşür və tələsik toxunuşda səhv söz seçilir (istifadəçi rəyi).
- **(2026-12-08) Lüğət SVG-lərini app-a birbaşa qoyma:** hamısı `<filter>` (feGaussianBlur parıltı/
  kölgə) işlədir, `flutter_svg` filtrləri atır. App 512 px JPEG alır — `content/tools/build_vocab_images.py`.
- **(2026-12-08) Loqo/ikonlar:** mənbə `content/branding/lisany_icon.svg`; iOS/Android ikonları, açılış
  şəkilləri və app nişanı (`assets/branding/lisany_mark.png`, `LisanyMark` widget-i) `content/tools/build_brand_icons.py`
  ilə yaranır — PNG-ləri əl ilə dəyişmə. Render Inkscape iləndir: `qlmanage` şəffaf fonu ağ rəngləyir. Fon rəngi
  `#0B0D10` = `C.bg` (Android `@color/lisany_bg`, iOS LaunchScreen.storyboard) — temanı dəyişsən, üçünü də dəyiş.
- **(2026-12-15) Dərs səsi Gemini 3.8 Flash TTS, səs `ar-001-tutor-1`-dir** (bütün kitablar, `app/tool/gen_tts_gemini.py --batch`, mənbə `content/tts_gemini/`);
  əvvəl (2026-12-09) Google Cloud Chirp3-HD Erinome idi (`gen_tts_cloud.py`, `content/tts_cloud_b*/`). Tier 1-də interaktiv limit **gündə 100 sorğu**dur —
  Batch API-yə daxil deyil, yarı qiymətdir. Batch `generateContent` formatıdır: üslub `parts[].speechMetadata.style`-da (`systemInstruction` 400 verir;
  üslubsuz model cümlələrin ~30%-ni vəqflə bitirir, iki dəfə tez danışır). Uzun cümlədə son söz yenə ~16% vəqflə çıxır — `--strict --only` ilə təkrar istə.
  Yoxlamanı `gemini-3.8-flash` ilə et (səsi hərəkəli yazıya çevirib son hərəkə/vəsl/səs), amma **`thinkingLevel: low` + batch** ilə: default düşünmə
  yoxlamanı səsləndirmədən 5–7 dəfə baha edir (~$12 getdi). Lokal Whisper (`mlx-community/whisper-large-v3-turbo`) hərəkə eşitmir — yalnız söz yoxlaması.
  Kitab 1 səsi Chirp-dən ~2 dəfə uzundur (müəllim tempi): assets 15 → 27 MB, paketlər 40 → 71 MB. Hələ problemli 48 fayl: `content/tts_gemini/qa_flagged.json` (köməkçi söz üsulu 67-dən 16-nı düzəltdi; `هِ` ilə bitən cümlədə model `أَيْضًا`-dan əvvəl də vəqf edir; «fasiləsiz oxu» təlimatı vəqfi azaltmır, amma kəsmək üçün sakitliyi aparır — 84 variantdan 43-ü sözün ortasından kəsildi, cəmi 3 fayl düzəldi).
  İstisna: `فِي` (`fafed255.m4a`) istifadəçinin əvvəl seçdiyi Gemini səsidir — üzərinə yazma.
- **(2026-12-08) Ərəb TTS cümlə sonunda vəqf edir** (ذَلِكَ → "zəlik", بَيْتٌ → "beyt"). Həll: ardına
  köməkçi söz qoşub kəsmək. **Söz sərhədi vaxt damğası ilə kəsmə** — o, son saitin ortasına düşür
  (ölçüldü: kəsik nöqtəsində səs pikin 26–38%-i idi). Köməkçi sözdən əvvəlki sakit nöqtədən kəs
  (`أَيْضًا` — həmzə qapanması sakitlik verir): `app/tool/gen_tts_elevenlabs.dart`.
- **(2026-12-08) `just_audio` asset keşi köhnəlir:** `setAsset` faylı `<temp>/just_audio_cache/assets/`-ə
  köçürür və fayl varsa yenidən yazmır. Səs eyni adla yenilənəndə (TTS adı mətnin hash-idir) telefon
  köhnəsini çalırdı. `AppAudio.init()` hər açılışda bu qovluğu silir — onu götürmə.
- **(2026-12-09) Effekt səsi (`_playSfx`) çalma anında yalnız `play()` olmalıdır:** əvvəl hər dəfə `pause` → `seek(0)` → `play`
  ardıcıl gözlənilirdi, bitmiş oxuyucuda `seek` Android-də yenidən hazırlanma deməkdir — səs gec, yarımçıq çalırdı. İndi
  oxuyucu bitən kimi `_rewind` ilə başa qayıdır. just_audio-da bitəndən sonra `playing` true qalır, `play()` isə heç nə etmir.
  **(2026-12-14)** Effekt oxuyucuları `handleAudioSessionActivation: false` ilədir: just_audio hər `play()`-dən əvvəl sessiyanı
  aktivləşdirirdi (Android — audio focus, iOS — `setActive`), bu platforma gedib-gəlməsi «Yoxla»-dan sonrakı kadrı gözləyirdi və
  səs ekrandan gecikirdi. Sessiya bir dəfə `warmUpSfx` → `_configureSession`-də qurulur (music) — bu bayrağı geri qaytarma.
- **(2026-12-08) Böyük hərf üçün `toUpperCase()` yox, `azUpper()`** (`theme.dart`): Dart dildən
  asılı deyil, `i`-ni `I` edir — düymələrdə "SƏHVLƏRI DÜZƏLT", "DINLƏMƏ" çıxırdı.
- **(2026-12-08) Animasiyalar `widgets/motion.dart`-dadır** (FadeSlideIn, Shake, Pop, PopIn, Breathe,
  Confetti) və "Hərəkəti azalt" ayarına hörmət edir. Gecikməni `Future.delayed` ilə yox, `dispose`-da
  ləğv olunan `Timer` ilə et — yoxsa widget testləri "Timer is still pending" ilə yıxılır.
- **(2026-12-08) Dinləmə suallarına 4-cü variant işləmə anında qoşulur** (`withMoreOptions`,
  `exercises.dart`): keçilmiş dərslərin başqa cümlələrinin tərcüməsi; eyni ərəb cümləsi və ya eyni
  məna (durğusuz müqayisə) seçilmir. Choice/ending/order-ə avtomatik distraktor **qoşulmayıb** —
  orada səhv variant asanlıqla ikinci düzgün cavab olur (yuxarıdakı `order` tələsinə bax).
- **(2026-12-08) Quran məşqi** (`data/quran_practice.dart`, `screens/quran_practice_screen.dart`):
  yalnız dərslərin `quranRefs`-indən, real məlumatla (Tanzil mətni/tərcüməsi, söz-söz məna, qari
  səsi). Ayə səsi — Abdullah Bəsfər, söz səsi — Quran.com (`content/SOURCES.md`); qarinin adını
  təxmin etmə. Təmrin kartı/zolaq/nəticə paneli ortaqdır: `widgets/quiz_parts.dart`.
  Kitab 1-də məşq **yüngüldür** (`easy: u.book == 1`, `easyQuranKinds`): yalnız keçilmiş sözü ayədə
  tanımaq. Səsdən söz/ayə tapmaq və ayə tərcüməsi yeni başlayana çox ağır idi (istifadəçi rəyi) —
  Kitab 1-ə qaytarma.
- **(2026-12-08) Widget testində sual keçidi:** `AnimatedSwitcher` animasiyası toxunuşdan sonrakı
  kadrda başlayır, bitəndən sonra köhnə səhifə bir kadr da qalır — `pump(); pump(1s); pump();`,
  yoxsa `find.text(...).first` köhnə səhifədəki widget-i tapır.
- **(2026-12-08) Kitab 2 nömrələnməsi:** dərslər `course`-da ümumi nömrə ilə davam edir (Kitab 2 · Dərs 1
  = `n 24`, təmrin id-ləri `q24_01`), çünki irəliləyiş/səhvlər/açılma `n`-ə bağlıdır. Ekranda nömrəni
  əl ilə yazma — `lessonLabel(n)` / `lesson.label` / `lessonInBook(n)` (`demo_data.dart`). Yeni dərs
  əlavə edəndə `lessons` (LessonInfo) siyahısı ilə `course` eyni olmalıdır (test yoxlayır), yolda bölmə
  `_Unit(kitab, bölmə, …)`. Fayllar: `lessons/b2_unitN.dart`, `levels/levels_b2_unitN.dart`.
- **(2026-12-08) Quran testində gözlənilən sözü Tanzil mətnindən kopyala**, əl ilə yazma: Tanzil-də
  şəddə və hərəkənin sırası fərqli ola bilər (`إِنَّ` ≠ `إِنَّ` — ekranda eyni görünür).
- **(2026-12-08) `لَيْسَ` cümləsini `order` təmrininə qoyma** (isim + لَيْسَ ayrı kafel olanda):
  `الْبَيْتُ لَيْسَ كَبِيرًا` da düzgündür, dəqiq müqayisə onu səhv sayar. Əvəzlikli forma (`لَسْتُ…`)
  və ya `لَيْسَ لِي…` işlət. `إِنَّ` + ön qoşmalı xəbər də (`إِنَّ فِي الْبَيْتِ رَجُلًا`) order-də yox.
- **(2026-12-08) Eyni ayə iki dərsdə başqa vurğu sözü ilə** işlənəndə `quran_repo_test`-in
  `expectedWords`-ında açar `'s:a@vurğu'` olur (məs. `'112:3@0'`). Bir ayəni çox dərsdə təkrarlama
  (112:3 dörd dərsə düşmüşdü).
- **(2026-12-08) Paralel məzmun agentləri** lüğət sözlərini bir-birindən xəbərsiz seçir — Kitab 2-də
  ~25 toqquşma çıxdı. Qoşmazdan əvvəl `lessons/*.dart` üzrə `Vocab(id, ar)` təkrarını skriptlə yoxla;
  qoşulmamış bölmənin sözü focus-dadırsa `checkB2Lessons(..., alsoKnown: {...})`.
- **(2026-12-09) Kitab 3–4 faylları yaradılandır** (`lessons/b3_*`, `b4_*`, `levels/levels_b3_*`, `levels_b4_*`):
  əl ilə dəyişmə — `content/books_3_4.json`-u düzəlt, `python3 -I content/tools/build_books_3_4.py`, sonra `dart format`.
  Kitab sərhədləri `bookFirstLesson`-dadır (`demo_data.dart`: 1, 24, 55, 72) — yeni kitab əlavə edəndə ora yaz.
- **(2026-12-09) Yolun bölmələri `screens/path_units.dart`-dadır** (`pathUnits`), `path_home.dart`-da yox — nəticə ekranı
  da onu oxuyur (`unitFinishedBy`). Sandıq düyünü yoxdur (heç vaxt açılmırdı). Bölmənin son dərsi **ilk dəfə** bitəndə
  `ResultScreen` çıxışda `UnitCelebrationScreen`-i göstərir (Maşallah, lə quvvətə illə billəh); təkrar keçid bayram etmir.
  Animasiya bir dəfə oynayır — dövr qoşma (`pumpAndSettle`).
- **(2026-12-09) Qlobal `course` böyüyəndə təsadüfi testlər dəyişir:** `Random(seed)` ilə qurulan suallar `allVocab`/bütün
  ayələrdən distraktor götürür, kurs dəyişəndə başqa sual düşür. Kitab 3–4 qoşulanda iki gizli xəta çıxdı: yüngül Quran
  məşqi bəzən «yazılışı göstərilən söz» sualı seçmirdi (indi zəmanət var), `review_bank_test` match sualını nəzərə almırdı.
- **(2026-12-09) Simulyatorda irəliləyiş qurmaq:** `simctl spawn booted defaults write com.cafarovceyxun.lisany …` app-ın
  konteynerinə yazmır. Konteyner plist-inin tam yolunu ver (`simctl get_app_container … data`/Library/Preferences/
  com.cafarovceyxun.lisany), app söndürülmüş halda; açar `flutter.lessonScores` = `["n|bal", …]`. Yenidən quraşdırma
  konteyner yolunu dəyişə bilər. (2026-12-11) Yazmağı `xcrun simctl spawn <udid> defaults write <tam yol> …` ilə et: Mac-in öz `defaults`-u və ya plist faylını
  birbaşa dəyişmək işləmir — simulyatorun cfprefsd-si keşdəki köhnə dəyəri app-a verir və faylın üstünə yazır.
- **(2026-12-11) Qrammatika açarları** (`_grammarGloss`, `exercises.dart`: `ـْ`, `ـَيْنِ`, `ـِينَ`, `ـنِي`, `ـْتُ`…) focus-a yalnız sonluq
  fərqləndirici olanda qoşulur — distraktor eyni kökün başqa sonluqlu formasıdır (`رَجُلَيْنِ`/`رَجُلَانِ`). Sadə sonluq uyğunluğu
  səhv tutur: `الْبَيْتَ` «ـْتَ» deyil, `تَكْتُبِينَ` kişi cəmi deyil, `دَعَا` ikili deyil.
- **(2026-12-11) «Quranda N×» rəqəmini əl ilə yazma** — `content/quran_counts.json`-a qayda (`spec`) yaz, `quran_corpus_counts.py --update`
  sonra `--apply` (Corpus: `content/raw/quranic-corpus-morphology-0.4.zip`). Corpus lemma adları Buckwalter-dir və gözlənilməzdir
  (أَحَبَّ fel lemması `>aHobabo`, غُلِبَ — `galabu`, مَا زَالَ — `zaAlat`, أَيْنَ/أَيْنَمَا eyni `>ayon`, teq INTG/COND) — `--update` sıfır
  tapan qaydanı «XƏTA» kimi göstərir. Corpus kökü bəzən lüğətdəkindən fərqlidir (سِتَّة — `stt`, نَاس — `nws`). Önünə ل/ب gələn əvəzlik
  Corpus-da STEM-dir (لَهُمْ) — müstəqil əvəzlik sayında `P:` onları atır. Python-da ərəb hərəkəsini müqayisədən əvvəl NFC et
  (şəddə + fəthə sırası faylda fərqlidir).
- **(2026-12-14) Cümlədə sözü `String.contains` ilə axtarma** — `مَا` الْمَاءُ-da, `لَا` ثَلَاثُونَ-da, `لَسْتُ` جَلَسْتُ-də tapılırdı
  (Təkrar dinləmə sualının səhv sözləri). `hasWord` (`review_bank.dart`) işlət: bitişik ədat icazəlidir, sonluq yalnız 3+ hərfli sözə.
  Distraktor seçəndə eyni mənalı sözü (جَاءَ/أَتَى) də at — lüğətdə 4 belə cüt var.
- **Choice (`ExKind.choice`) `promptAz`-ı göstərmir** — mənaya görə seçim (لَعَلَّ / لَيْتَ) lazımdırsa
  mənanı `label`-ə yaz və ya `pick` işlət.
- **(2026-12-08) Yazma təmrini (`ExKind.type`)** app-ın öz klaviaturası ilədir (`widgets/arabic_keyboard.dart`),
  sistem klaviaturası yox — istifadəçidə ərəb klaviaturası olmaya bilər. Müqayisə `typedNorm`: hərəkə nəzərə
  alınmır, amma həmzə oturacağı, ة/ه, ى/ي fərqlənir. Boşluqlu söz (`أَحَدَ عَشَرَ`) və `ـ` işarəsi yazılmır
  (`typeable`). Klaviaturaya hərf əlavə/çıxaranda `typing_test` bütün lüğət hərflərini yoxlayır. Səhv yazılış
  ürək aparmır. Yazma sualları **işləmə anında** qoşulur (id `t:söz`), data fayllarında yoxdur: `typingFor` dərsin hər
  yazıla bilən sözünü 2–5-ci səviyyələr boyu düz 3 dəfə verir (bir səviyyədə təkrarsız, səviyyələr bərabər) — 2026-12-10.
- **(2026-12-14) Yol açılışda cari dərsə sürüşür** (`_PathHomeState._focusLesson` → son `current`, yoxdursa son `done`, `ensureVisible`).
  ListView ekrandan uzaq düyünü qurmur, `GlobalKey`-in konteksti null olur — ona görə ilk kadrda `scrollCacheExtent` böyükdür, sürüşdükdən
  sonra default-a qayıdır. Bunu götürsən yenə ən yuxarıdan açılar.
- **(2026-12-08) Yolda təkrar yan düyündür:** `_NodeKind.review` öz sırasında çəkilmir — əvvəlki düyünün
  sırasında, qarşı kənarda (`_row`/`_SideReview`, `path_home.dart`), zikzak ofsetini də tutmur. Açılanda bölmənin
  öz təkrarı (`unitReview`, günlük qeyd `unit_u<id>`), ümumi Təkrar sekmesinə keçmir.
  Təkrar seansı (`ExerciseScreen(review:)`) dərsdən görünüşcə fərqlənir (narıncı zolaq/fon) — ortaq etmə.
- **(2026-12-09) İlk açılış** (`screens/onboarding_screen.dart`) `appState.onboarded` false olanda `main.dart`-da
  `Shell`-in yerinə göstərilir. Köhnə quraşdırmada (irəliləyiş/XP/səhv varsa) açar yoxdursa `onboarded = true` sayılır.
  Yeni addım əlavə edəndə `_after` və `_dots`-u birlikdə dəyiş. Widget testində qlobal `appState.load()` çağırma —
  20 saniyəlik ürək sayğacı qoyur, test "Timer is still pending" ilə yıxılır; sahələri birbaşa təyin et.
- **(2026-12-09) Müəllim baxışı** (`appState.teacherMode`, cihaza aiddir, sinxronlanmır): `statusOf` ardıcıllıqdan kənar
  dərsə `LessonStatus.open` qaytarır (`current` yox — yolda bir neçə "BAŞLA" balonu çıxardı), dərsə toxunanda həmişə
  səviyyə vərəqi açılır, `loseHeart`/`outOfHearts` söndürülür. Hesabdakı «Müəllim modu» (siniflər) ayrı şeydir.
- **(2026-12-09) «Müəllim baxışı» açarı şagirdə görünmür** — `appState.isTeacher`-ə bağlıdır. Onu `markTeacher()` qoyur:
  ilk açılışda «Bəli, müəlliməm», sinif yaradanda və ya sinfi olan hesab Müəllim modu ekranını açanda. Ekranı sadəcə
  açmaq (şagird maraqdan açar) müəllim etmir. Köhnə quraşdırmada `teacherMode` true idisə `isTeacher` də true sayılır.
- **(2026-12-09) `ClassDemo` (`widgets/class_demo.dart`) real sinif axınının maketidir** — mətnlər `teacher_screen.dart`,
  `class_join_screen.dart` və razılıq ekranındakı `teacherSees` ilə eyni olmalıdır; axın dəyişəndə demonu da yenilə.
  Yalnız `accountService.supported` olanda göstərilir: simulyatorda görmək üçün build-ə `UPDATE_API_URL/KEY` dart-define ver.
  Səhnə keçidi: `AnimatedSwitcher` default çarpaz keçidi iki səhnəni üst-üstə qoyurdu — gələn səhnə sürüşür, gedən dərhal
  gizlənir; başlıq qutusunun hündürlüyü sabitdir (yoxsa altdakı hər şey tullanır). Animasiyalı hündürlükləri sabit
  ədədlə yox, `Expanded` + `FractionallySizedBox` ilə ver — şrift hündürlüyü 0.2 px overflow verdi.
- **(2026-12-09) Sinif lövhəsi** (`20261209120000_lisany_class_board.sql`, `screens/class_board_screen.dart`): müəllim açır
  (`lisany_classes.board`); ümumi rəqəmlər adsızdır, hər üzv görür; adlı sıralama **qarşılıqlıdır** — yalnız `show_name`
  razılığı verən görünür və yalnız o başqalarını görür (istifadəçinin qərarı, server yoxlayır). Lövhəyə yalnız açıq xülasə
  gedir — şifrəli nüsxəni ora qatma. Razılıq mətni `classmatesSee`/`classmatesNote`-dadır (qoşulma ekranı da onu göstərir).
  SQL testində «bu gün» `lisany_today()`-dir (Bakı) — testdə `(now() at time zone 'Asia/Baku')::date` yaz, `current_date`
  (UTC) gecə yarısı ətrafında fərqlənir.
- **(2026-12-11) «Tapşırıq» sözü app-da təmrin deməkdir** («Bu gün: 5 tapşırıq»). Müəllimin verdiyi iş — **«Ev tapşırığı»**
  (`ClassAssignment`, `widgets/homework.dart`, `lisany_class_assign`). Bitib-bitmədiyi `levelsDone(n) >= level`-dir: müəllimdə
  şifrəli nüsxədən (`ClassStudent.levelsDone`), şagirddə `appState`-dən; serverə «bitirdim» yazılmır. Şagirdin siyahısı
  `accountService.joinedClasses`-dədir (sinxronla ≤ 30 dəqiqədən bir, qoşulanda dərhal yenilənir).
- **(2026-12-09) Paylaşmanı geri götürmək** (istifadəçinin qərarı): razılıq verən şagird adlı siyahını avtomatik almır —
  «Sıralamaya bax» (`board(names: true)`, `p_names`) deməlidir. Baxmayıbsa (səhvən açıb) dərhal bağlaya bilir; baxıbsa
  (siyahıda özündən başqası vardı → `peeked_at`) 1 gün `share_locked`. Bu qapını app-da avtomatik `names: true` ilə keçmə —
  xəbərdarlıqsız kilid olar. Kilidli açarı `onChanged: null` ilə söndürmə: sönük açar «bağlıdır» kimi görünürdü, toxunanda izah ver.
  Sinifdən ayrılmaq həmişə mümkündür (müəllimə razılıq geri alınmalıdır) — bu da paylaşmanı bitirir.
- **(2026-12-09) Dövrlə oynayan animasiyanı (`ClassDemo`) adi ekrana birbaşa qoyma** — `pumpAndSettle` heç vaxt bitmir;
  ekranda düymə/kart ilə dialoqda aç. Demonun daşmamasını `onboarding_test`-in kadr-kadr testi yoxlayır; `_Touch`
  dalğası `OverflowBox`-dadır (düzülüşə təsir edəndə alçaq sətri 52 px-ə böyüdüb səhnəni daşırırdı).
- **(2026-12-09) Dialoq controller-ini `await showDialog(...)`-dan sonra dispose etmə** — `showDialog` pop anında qayıdır,
  bağlanma animasiyası isə davam edir; ekran həmin anda yenidən qurulanda (hesabı silmək → `notifyListeners`) sahə silinmiş
  controller-lə qurulur və debug build `_dependents.isEmpty` qırmızı ekranı verir. Controller-i `DisposeWith([ctl], child: …)`
  (`widgets/common.dart`) ilə dialoqa ver — route tam çıxanda silinir. Test: `account_test` «hesabı sil».
- **Tam ekran səth `showDialog`/route olmalıdır**, vərəqin (bottom sheet) içində inline yox —
  vərəq bağlananda onunla birlikdə ölür.
- **(2026-12-11) `_x ??= _load()` uğursuz Future-u ömürlük keşləyir** — bir dəfə yıxılan yükləmə app bağlanana qədər hər
  çağırışda eyni xətanı verirdi. `.catchError((e, s) { _x = null; Error.throwWithStackTrace(e, s); })` ilə yaz
  (`QuranRepo.load`, `AppUpdater.init`).
- **(2026-12-11) Serverdən gələn Argon2id parametrlərinə güvənmə:** `unwrapDataKey` `m/t/p`-ni `KdfParams.fromWrap` ilə
  yoxlayır (m ≤ 64 MiB, t ≤ 6, p ≤ 4). Defoltu bu həddən yuxarı qaldırsan, həddi də qaldır. Argon2id `Isolate.run`-dadır.
- **(2026-12-11) iOS `ITSAppUsesNonExemptEncryption = false` yazma** — app AES-GCM/X25519 işlədir, `false` yanlış export
  bəyannaməsidir (`store/app-store.md` §6).
- **(2026-12-11) Admin paneli CDN işlətmir:** supabase-js `admin/vendor/`-dadır (versiya, SHA-256: `admin/vendor/README.md`),
  Caddyfile `/admin/`-ə CSP qoyur (`script-src 'self'`, `connect-src 'self'`). Panelə xarici skript/sorğu əlavə etsən CSP-ni,
  vendor faylını yeniləyəndə `backend/README.md`-dəki scp əmrini də dəyiş.
- **(2026-12-15) Admin panelində `window.confirm()` işlətmə — `ask()` (`admin/app.js`, `<dialog id="ask">`).** Firefox ard-arda gələn
  confirm-lərdə «bu sayt daha soruşmasın» təklif edir, işarələnəndə `confirm()` səssizcə `false` qaytarır: dərc et → dayandır → «Məcburi
  yeniləmə → Saxla» düyməsi heç nə etmədi, serverə sorğu da getmədi (envoy logunda PATCH yox idi).
- **(2026-12-11) Admin panelini köçürəndə yalnız dəyişən faylları yox, README-dəki tam dəsti köçür** (`index.html`, `app.js`,
  `apk.js`, `passkey.js`, `vendor/`): serverdə repodan geri qalmış versiya ola bilər. Yalnız `index.html`+`app.js` köçürüləndə panel
  sındı (`vendor/` serverdə yox idi, Caddy `try_files` onun yerinə HTML qaytarırdı). Köçürmədən sonra paneli brauzerdə aç, konsola bax.

- **(2026-12-11) Kitab 2–4 səsi APK-da deyil, serverdən endirilir.** Mənbə `app/audio_packs/{tts,ayah,wbw}/` (izlənir, assets-ə daxil deyil),
  Kitab 1 səsi `app/assets/audio/`-da; bölgü `lib/data/audio_packs/pack_plan.dart` (səs ən kiçik kitaba aiddir). Yeni TTS/Quran səsindən sonra
  `cd app && dart run tool/build_audio_packs.dart split` — `audio_layout_test` yerində olmayanı tutur. Serverə: `… build`, sonra
  `backend/oracle/audio-packs.md` (əvvəl fayllar, manifest ən sonda). Səs düyməsini həmişə `AppAudio.hasAsset`-dən asılı et (endirilənləri də sayır);
  endirilən fayl `setFilePath` ilə çalınır. Yoxlama sha256 + ölçüdür, status kodu deyil. Təklif yalnız backend olanda (`AUDIO_PACKS_URL` və ya
  `UPDATE_API_URL`+`audio/`); «İndi yox» → `audioPacksOfferDismissed`. Widget testində `audioPacks`-ı saxta alt siniflə əvəzlə.
- **(2026-12-11) XP cihaz üzrə sayğacdır:** `AppState.xp` = `xpBase` + `xpBy` cəmi, artırma yalnız `_addXp`. Blob-dakı `xp` **baza**dır (1.5.0-ın tək
  ədədi, max ilə birləşir) — ona `xpBy`-ı qatma, köhnə app ikiqat sayar. Açıq xülasədə XP tək ədəddir.
- **(2026-12-11) `mistakesCleared` 90 gündən sonra təmizlənir**, atılanların ən yenisi `mistakesClearedFloor`-dur; floor-dan əvvəlki səhv birləşmədə atılır.
  Silinmə qeydini başqa yolla təmizləmə. `Mistake.encode()` JSON-dur (köhnə `l|id|w|t` oxunur). `_save()` yalnız dəyişən açarları yazır (`_written`).
  «Dünən» təqvim günüdür (`DateTime(y, m, d-1)`), `subtract(Duration(days: 1))` yox (yay vaxtı).
- **(2026-12-11) Server sərtləşdirməsi** (`20261211150000_lisany_hardening.sql`): `lisany_leaderboard` `volatile`-dir (keş yazır) — GET yox, POST.
  Kurs böyüyəndə `lisany_lesson_count()`-u (88) da artır, yoxsa yeni dərslər reytinqdə kəsilir. Yazı limiti (~2 s, `rate_limited`) eyni tranzaksiyadakı
  təkrarı saymır — SQL testində `progress_saved_at`-ı geri çək. Sinif üzvü adı silə bilmir (`in_class`); gizli hesab ad ilə dost əlavə olunmur.
  `caddy:2`-də rate_limit modulu yoxdur; Caddyfile-da `/index.html` fallback-ı götürülüb (olmayan yol 404).
- **(2026-12-11) PostgREST-də WHERE-siz `DELETE`/`UPDATE` rədd olunur** (`pg_safeupdate`, kod 21000) — funksiyanın içində də, çünki
  `authenticator` sessiyasında yüklənir. SQL testi `supabase_admin` kimi işlədiyi üçün tutmur (reytinq keşi serverdə belə sındı, `smoke_test.py`
  tutdu). Bütün cədvəli silmək üçün `where true`. Miqrasiyadan sonra həmişə `smoke_test.py` işlət.
- **(2026-12-11) DB yedəyi** (`backend/oracle/backup/`): `age` ilə şifrələnir, serverdə yalnız public açar; private açar itərsə bütün yedəklər açılmaz.
  PAR URL sirdir (token), repoya/loga yazma. PAR silə bilmir — buluddakı saxlamanı bucket lifecycle edir (IAM siyasəti olmadan yaranmır); PAR-ın son tarixi var.
- **(2026-12-11) CI** (`.github/workflows/ci.yml`): Flutter versiyası `ci_post_clone.sh`-dakı `FLUTTER_VERSION`-dan. Testlər yalnız izlənən faylları oxumalıdır
  (`content/audio/` izlənmir). Kitab 3–4 faylını əl ilə dəyişsən CI `git diff --exit-code` ilə tutur.
- **(2026-12-11) Cümlə dəyişəndə TTS adı da dəyişir** (mətnin hash-i): köhnə faylı manifestdən və diskdən sil, yalnız yenisini yarat, sonra `build_audio_packs.dart split`.

## APK yeniləmə (2026-12-08)

Play-dən kənar paylanan APK özünü yeniləyir. Backend — **Lisany-nin öz Supabase stack-ı** Oracle
serverində (`/opt/lisany`, `lisany-*` konteynerləri, Paramedik nümunəsi), ayrı domendə — `https://lisany.cafarovceyxun.com`
(Cloudflare DNS, **proksisiz/boz bulud**: proksi 100 MB-dan böyük yükləməni kəsir). AnaMuslim-in
bazasına, `app_releases`/`apk` bucket-inə və domeninə toxunma (istifadəçinin qərarı). Təfərrüat:
`backend/README.md`. Kod: `app/lib/data/update/`, `app/lib/widgets/update_ui.dart`,
`android/.../UpdateBridge.kt`, admin paneli `admin/` (serverdə `/admin/`-də; domenin kökü yükləmə saytıdır — `backend/oracle/web/index.html`),
buraxılış `app/tool/release_android.sh`, server `backend/oracle/`.

- **(2026-12-08) Oracle-da başqa stack-ın qovluğunu kopyalayanda `docker-compose.yml`-dəki `name:`-ə bax.**
  Paramedik orada `name: paramedik` yazıb; kopyada qaldığı üçün `/opt/lisany`-də `docker compose up`
  PARAMEDİK layihəsini "Recreate" etməyə başladı (şəbəkə xətası dayandırdı, zərər olmadı). İndi
  `setup-stack.sh` adı dəyişir və hər compose əmri `-p lisany` + `config` yoxlaması ilə gedir. Serverdə
  compose əmrini həmişə `docker compose -p lisany ...` yaz.
- **(2026-12-09) Sayt domenin kökündədir, admin `/admin/`-də.** Admin fayllarını köhnə kimi `site/`-ın kökünə yazma — `index.html`-i
  saytın üstünə yazar. Admin `config.js`-i `/config.js`-dən oxuyur (kökdə qalır). Saytdakı Dərs 1 demosu
  `app/tool/build_web_demo.dart` ilə app məlumatından yaranır — `demo/`-nu əl ilə dəyişmə; Dərs 1 dəyişəndə yenidən yarat.
  Serverdəki `lisany-web` konteynerində `/tmp` yazılmır — Caddyfile-ı `docker run --rm caddy:2 caddy validate` ilə yoxla.
- **(2026-12-09) Admin paneli yalnız giriş açarı ilədir:** `is_lisany_admin()` JWT `amr`-ında `passkey` tələb edir, admin parolu
  `create_admin.sh --lock` ilə bağlanıb. Parolla açılan sessiya özünə yeni açar bağlaya bilir (GoTrue API-si, RLS deyil) — ona görə
  qapı tək kifayət deyil, parol da bağlı qalmalıdır. Brauzer app hesabının açarını da təklif edir (eyni RP ID) — panel bunu tanıyır.
  Bərpa: `backend/README.md` → «Admin girişi: giriş açarı».
- **Server yoxlaması:** `sudo python3 -I /tmp/lisany-oracle/smoke_test.py` (`backend/oracle/smoke_test.py`) —
  RLS, 135 MB yükləmə, public link, Range, bağlı auth admin API; test datası özü silinir.
- **İmza açarı dəyişməzdir.** Yeniləmə yalnız eyni açarla imzalanmış APK-lar arasında işləyir. Açar
  itərsə hər istifadəçi app-ı silib yenidən quraşdırmalıdır (irəliləyiş də gedir). Açarı
  (`android/key.properties` + `.jks`) repodan kənarda, ehtiyatı ilə saxla. Parolu istifadəçi özü yazır.
  Debug açarı ilə buraxılış yoxdur: həm skript, həm admin paneli onu rədd edir.
- **(2026-12-09) Release APK-nı Android Studio-nun «Generate Signed APK»-ı ilə qurma** — o `--dart-define` ötürmür,
  `UPDATE_API_URL` boş qalır və app qeydiyyatı/hesabı/sinfi səssizcə gizlədir (telefonda belə oldu). İndi
  `build.gradle.kts` ünvansız release build-i dayandırır; bilərəkdən backend-siz: `--android-project-arg=lisany.noBackend=true`.
  Release açarı `~/Desktop/key.jks` (alias `key0`, SHA-256 `28:04:8A:…:AD:CB`) — `release_android.sh` onu
  `android/key.properties` vasitəsilə işlədir.
- **(2026-12-11) Release APK yalnız arm64-dür** (`release_android.sh` → `--target-platform android-arm64`, 108 → 58 MB; istifadəçinin qərarı):
  32-bit telefon quraşdıra bilmir. Plugin-lərin (dartjni, datastore) başqa ABI `.so`-ları `build.gradle.kts`-da `packaging.jniLibs.excludes` ilə
  çıxarılır — `ndk.abiFilters` işləmir (Flutter plugin-i onu silib öz siyahısını yazır). Onlar qalsaydı APK 32-bit telefona quraşdırılıb açılmazdı
  (libflutter yoxdur). Yoxla: `aapt2 dump badging … | grep native-code` → yalnız `'arm64-v8a'`.
- **versionCode (`pubspec.yaml`-da `+N`) hər buraxılışda artmalıdır.** Cihaz yalnız böyük nömrəni görür,
  Android geri endirmir. "Dayandır" artıq yeniləmiş cihazları geri qaytarmır, düzəliş yeni nömrə ilə gedir.
- **(2026-12-15) Google Play buraxılışı = AAB, `zsh app/tool/release_play.sh`** → `dist/play/`. `LISANY_CHANNEL=play` verir; Gradle (`isPlay`)
  `android/app/src/play/AndroidManifest.xml`-i qoşur: `REQUEST_INSTALL_PACKAGES`, `InstallResultReceiver`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`
  çıxır, Dart batareya icazəsini təklif etmir. Kanalsız `bundleRelease` dayandırılır. Play-in məhdudlaşdırdığı yeni icazəni ora da yaz. 3 ABI var
  (APK yalnız arm64-dür). Flutter «failed to strip debug symbols» verir, çünki SDK-da `cmdline-tools` yoxdur — skript bunu NDK ilə özü yoxlayır.
- **Play App Signing:** Play APK-nı öz açarı ilə yenidən imzalayır. Yeni app yaradanda **mövcud açarı** (`key.jks`) yükləmək seçilsə, imza APK
  kanalı ilə eyni qalır. Google-un açarı seçilsə, həmin açarın SHA-256-sı `assetlinks.json`-a və `WEBAUTHN_RP_ORIGINS`-ə əlavə olunmalıdır (yoxsa
  giriş açarı işləmir) və saytdan APK quraşdıran istifadəçi Play versiyasına keçə bilmir (imza fərqi).
- **(2026-12-09) Yeniləmə kanalları:** `android_apk` (APK, özü quraşdırır), `android_play`, `ios` (mağaza səhifəsini
  açır, `store_url` boşdursa heç nə təklif etmir). Kanal: iOS → App Store, Android → `LISANY_CHANNEL` define
  (`channelFor`, `update_platform.dart`). iOS versiyası Swift körpüsündəndir (`AppDelegate.swift` → `UpdateBridge`,
  CFBundleVersion = pubspec `+N`). Admin panelində mağaza versiyasını mağaza yeniləməni **buraxandan sonra** dərc et —
  yoxsa app hələ mağazada olmayan versiyanı təklif edir.
- **(2026-12-09) Məxfilik siyasəti** `backend/oracle/web/privacy.html` → `https://lisany.cafarovceyxun.com/privacy`
  (Caddyfile `try_files {path}.html`). Server/app yeni məlumat toplayanda mətni də yenilə — mağaza bəyannaməsi buna bağlıdır.
  **(2026-12-15)** Google Play cavabları `store/google-play/data-safety.csv`-dədir (783 sətirlik Play şablonu; kömək səhifəsindəki 764 sətirlik nümunə
  köhnədir). Hesab silmə linki `/delete-account`-dur (`delete-account.html` + `.js`): bərpa kodu qaydası orada da təkrarlanır (`normalize`,
  `recoveryEmail`) — «Bərpa e-poçtu» qeydindəki yerlərə əlavədir.
- **(2026-12-09) App Store hazırlığı:** checklist, mətnlər, məxfilik cavabları `store/app-store.md`-dadır, buraxılış
  `app/tool/release_ios.sh`. App **yalnız iPhone, yalnız portret**dir (`TARGETED_DEVICE_FAMILY = 1`, Info.plist) — iPad
  açılsa iPad ekran görüntüləri və düzülüş yoxlaması lazım olar. `ios/Runner/PrivacyInfo.xcprivacy` toplanan məlumatı
  (UserID, OtherUsageData) və API səbəblərini (UserDefaults, fayl tarixi) bəyan edir — yeni toplanan məlumat və ya
  «required reason» API-li paket əlavə edəndə onu da, App Store Connect-dəki məxfilik cavablarını da yenilə.
  `Runner.entitlements`-dəki `webcredentials:` + serverdəki AASA olmadan iOS-da giriş açarı işləmir.
- **(2026-12-14) iOS bundle adı `Lisany`-dir** (`PRODUCT_NAME = Lisany`, Runner target-i): `$(TARGET_NAME)` ilə app `Runner.app`
  idi və `CFBundleDisplayName = Lisany` olsa da iPhone-da yüklənəndə «Runner» görünürdü. Target/sxem adı `Runner` qalır (Flutter onu gözləyir),
  arxiv də `build/ios/archive/Runner.xcarchive`-dir, içindəki app isə `Lisany.app`; Swift modulu `Lisany` (`$(PRODUCT_MODULE_NAME).SceneDelegate`).
- **(2026-12-09) App Store Connect tələləri:** app id `6844906320`, əsas dil Turkish. Əsas ekran görüntüsü ölçüsü indi 6.1"/6.3"-dür
  (1206 × 2622), 6.9" faylı qəbul etmir — `store/screenshots/iphone-6.3/`. Yaş reytinqində «Contests» ≠ None olanda Apple app-ı
  Əfqanıstan və Mərakeşdə satmır. App Review bölməsi əlaqə məlumatı olmadan saxlanmır (PATCH 409), «Sign-in required» isə default
  işarəlidir. `xcodebuild -exportArchive` (destination upload) Xcode → Accounts-da giriş olmadan «No Accounts with App Store
  Connect Access» verir. **Xcode Cloud** üçün `app/ios/ci_scripts/ci_post_clone.sh` Flutter-i qurur (`ephemeral/` SwiftPM paketləri və
  `Generated.xcconfig` git-də deyil) — lokal Flutter versiyasını dəyişəndə skriptdəki `FLUTTER_VERSION`-u da dəyiş; backend define-ları
  workflow-un mühit dəyişənlərindəndir (`UPDATE_API_URL/KEY`). ASC səhifəsinin CSP-si yerli serverdən fetch-i bloklayır, ona görə ekran görüntülərini istifadəçi sürükləyir.
- **Backend ünvanı build parametridir** (`--dart-define=UPDATE_API_URL/KEY`, mənbə
  `~/.lisany-release.env`). `flutter run` ilə adi build-də yeniləmə sistemi yoxdur. Bu normaldır.
- **Supabase Cloud pulsuz planında fayl həddi 50 MB-dır**, APK isə ~130 MB — ona görə Oracle self-host.
  Lisany stack-ında storage `FILE_SIZE_LIMIT` 250 MB, envoy storage marşrutu 3600s-dir; Supabase-i
  yeniləyəndə (`update.sh`) bu iki dəyişiklik itə bilər — yoxla.
- **`TestWidgetsFlutterBinding` bütün `HttpClient` sorğularını 400 ilə qaytarır.** Real yerli serverlə
  test binding-siz ayrı faylda olmalıdır (`test/update_source_test.dart`).
- **Brauzer panelinin serveri (`preview_start`) `~/Desktop`-u oxuya bilmir** (macOS icazəsi). Statik
  səhifəni sınamaq üçün scratchpad-a köçür.
- Telefonda uçdan-uca sınaq: `app/tool/mock_update_server.py` + `adb reverse tcp:8787 tcp:8787`.

## Hesablar (2026-12-08)

İstəyə bağlı hesab, **Supabase Auth + giriş açarı (passkey, GoTrue beta)**: giriş Google Parol
Meneceri / Bitwarden-dəki açarla; e-poçt yoxdur — Auth e-poçtu bərpa kodundan törəyən gizli
`r-<hash>@lisany.invalid`-dir, bərpa = 24 simvolluq kod + parol, sonra yeni açar. Paylaşma: ad seçib
"irəliləyişimi göstər" → adla profil + ümumi reytinq (ayrıca söndürülür); dostlar (qarşılıqlı əlavə)
bir-birini həmişə görür. Server: `backend/supabase/migrations/20261208170000_lisany_accounts_passkey.sql`
(+ köməkçilər `…150000_lisany_accounts.sql`), təfərrüat `backend/README.md` → «Hesablar».
App: `app/lib/data/account/`, `screens/account_screen.dart`, `screens/social_screen.dart`.

- **(2026-12-08) `WEBAUTHN_RP_ID` (`lisany.cafarovceyxun.com`) dəyişməzdir** — bütün giriş açarları ona
  bağlıdır. Release açarı yarananda onun SHA-256-sını `WEBAUTHN_RP_ORIGINS`-ə (`android:apk-key-hash:`
  base64url) və `assetlinks.json`-a əlavə et, yoxsa release APK-da açar "domen təsdiqi" xətası verir.
- **(2026-12-08) GoTrue passkey-in `user.name`-ini hesabın e-poçtu qoyur** (bizdə gizli `r-…@lisany.invalid`)
  və menecer onu göstərir. `account_api.dart`-dakı `_LabeledAuthenticator` sorğunu `@ad`/`Lisany` ilə
  yenidən qurur (`user.id` eyni qalır). `registerPasskey`-in `friendlyName`-i bunu etmir — o yalnız ad
  boş olanda işləyir.
- **(2026-12-08) Bərpa e-poçtu üç yerdə eyni hesablanır**: `recovery_code.dart`, SQL `lisany_recovery_email`,
  `smoke_test.py`. Normallaşdırmanı (O→0, I/L→1) dəyişsən, köhnə kodlar ölür — dəyişmə.
- **(2026-12-08) `before_user_created` hook-u qeydiyyatın qapısıdır**: `DISABLE_SIGNUP=false`-dur, amma
  hook app e-poçtu olmayanı 403 `signup_closed` ilə rədd edir. Studio-da admin yaratmazdan əvvəl e-poçtu
  `lisany_admin_emails`-ə yaz. Hook-u söndürsən qeydiyyat hamıya açılır.
- **(2026-12-08) Flutter `TextField` `autofillHints` olmadan parol menecerinə görünmür** — Bitwarden parol
  sahəsini tanımırdı. Hesab formaları `AutofillGroup(onDisposeAction: cancel)` + hint-lərlədir, uğurda
  `TextInput.finishAutofillContext()`. Qeydiyyatda bərpa kodu əvvəlcədən yaranır və `newUsername` kimi
  saxlanır — bərpa ekranı (`username` + `password`) ikisini də özü doldurur.
- **(2026-12-08) Bitwarden `assetlinks.json`-da `delegate_permission/common.handle_all_urls` axtarır**, Google-un
  sənəddə yazdığı `get_login_creds`-i yox (`OriginManagerImpl.kt`). Yalnız `get_login_creds` olanda Bitwarden
  "Passkeys not supported for this app" deyirdi. İndi ikisi də var. Google DAL API faylı ~1 saat keşləyir, ona görə
  dəyişiklik dərhal görünmür. Yoxla: `digitalassetlinks.googleapis.com/v1/assetlinks:check?...&relation=…handle_all_urls`.
- **`passkeys` paketinin öz `TimeoutException`-ı var** — `dart:async`-dəki ilə toqquşur, `as pk` prefiksi ilə import et.
- **(2026-12-08) plpgsql-də `if not (x = y or …)` NULL-da keçir:** `me.id` null olanda `me.id = a.id`
  NULL verir, `not (NULL or false)` da NULL — `if` budağı işləmir və gizli profil açıldı (SQL testi
  tutdu). Müqayisəni `coalesce(…, false)` ilə yaz.
- **Sayğac/kilid yazan funksiya xəta atmasın** (`raise` tranzaksiyanı geri qaytarır, səhv parol sayılmır):
  `{"error": "..."}` qaytar. App `AccountException(code)`-a çevirir.
- **IP limiti `X-Forwarded-For`-un birinci elementidir.** supabase-caddy onu müştərinin IP-si ilə əvəz
  edir, `lisany-web` Caddyfile-da `trusted_proxies static private_ranges` olmasa Caddy onu öz qonşusu
  ilə əvəzləyir və hamı bir IP sayılır.
- **Sinxron birləşmədir (birlik), sıfırlama istisnadır:** `resetAt` fərqlidirsə sonra sıfırlanan tərəf
  bütövlükdə qalib gəlir (`progress_sync.dart`). Yeni sinxronlanan sahə əlavə edəndə `mergeProgress`,
  `normalizeProgress` və `AppState.export/importProgress`-ə birlikdə yaz; ürəklər cihaza aiddir.
- **(2026-12-08) `ListenableBuilder` içində `const` uşaq yenidən qurulmur** — eyni const nüsxə olduğu
  üçün Flutter onu atlayır. Hesab ekranında paylaşma açarları serverdə dəyişsə də köhnə qalırdı;
  uşaq widget-in özü `ListenableBuilder` ilə dinləməlidir.
- **(2026-12-09) Sinxronda silinmə qeydsiz itir:** birlik birləşməsi düzəldilən səhvi serverdəki köhnə nüsxədən geri
  gətirirdi. İndi səhvin vaxtı (`t`) və `mistakesCleared` (açar `l|e` → silinmə vaxtı) var; səhv yalnız silinmədən
  sonra edilibsə qalır. Siyahıdan silinə bilən yeni sinxron sahəsi əlavə edəndə də belə qeyd lazımdır.
- **(2026-12-08) İrəliləyiş uçdan-uca şifrəlidir** (`data/account/vault.dart`): server `progress_enc`-i saxlayır,
  açıq olan yalnız `progressSummary` (reytinq rəqəmləri + `lesson_levels`). Şifrənin `aad`-ı istifadəçi id-sidir.
  Yeni sinxronlanan sahə avtomatik şifrəli gedir; onu **açıq** xülasəyə əlavə etmək məxfilik qərarıdır — istifadəçidən soruş.
  Açılmayan server məlumatının üstünə **heç vaxt yazma** (`_syncWith` status=error qoyur) — yoxsa irəliləyiş itər.
  Açar yoxdursa `SyncStatus.locked` (yeni telefon, parol yazılmayıb): sinxron dayanır, parol soruşulur.
- **(2026-12-08) Testdə `AccountService`-ə `keyStore: MemoryKeyStore(), kdf: KdfParams.fast` ver** — əsl
  `flutter_secure_storage` testdə plugin xətası verir, əsl Argon2id isə hər testi saniyələrlə yavaşladır.
- **(2026-12-08) Müəllimə gedən nüsxə** (`teacherView`) şagirdin telefonunda müəllimin X25519 açarı ilə şifrələnir
  (`sealFor`); server onu oxumur. Müəllimə yeni məlumat göstərmək istəsən `teacherView`-ə əlavə et və razılıq
  ekranındakı `teacherSees` siyahısını da yenilə — şagird nəyə razı olduğunu görməlidir.
- **(2026-12-09) Bildiriş ikonu `res/raw/lisany_keep.xml`-də qorunur:** release build-də `shrinkResources`
  yalnız adla (`'ic_stat_lisany'`) çağırılan drawable-ı atır və plugin hər çağırışda `invalid_icon` verir —
  debug-da və testdə görünmür, yalnız release APK-da. Yeni adla çağırılan resurs əlavə edəndə ora yaz.
- **(2026-12-09) Xatırlatma icazələri (Android):** bildiriş + dəqiq alarm (`SCHEDULE_EXACT_ALARM`, Android 14+
  istifadəçi verir; yoxdursa inexact) + batareya optimallaşdırması (`REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`).
  **Google Play variantında** sonuncu yoxdur (`src/play/AndroidManifest.xml`).
- **(2026-12-08) `compileSdk = 37`** (`android/app/build.gradle.kts`): `flutter_local_notifications` 23 və
  `androidx.core` 1.19 tələb edir, Flutter-in default-u 36-dır. `targetSdk` Flutter-in default-unda qalır.
- **(2026-12-08) SQL testində `authenticated` rolu köməkçiləri (`lisany_today` və s.) çağıra bilmir** — `current_date` yaz.
  Hesab və müəllim testlərini ayrı tranzaksiyada işlət (ikisi də `t_ids` yaradır).
- Simulyator olmayanda ekranı yoxlamaq: müvəqqəti widget testində `RepaintBoundary.toImage` → PNG
  (scratchpad-a), sonra testi sil. İkonlar orada kvadrat çıxır (ikon şrifti yüklənmir) — normaldır.

## Supabase (plana görə: yalnız auth, irəliləyiş, səhv bildirişləri)

Ağır trafik (məzmun paketləri, audio) **Cloudflare R2-yə** gedir — AnaMuslim-də Supabase egress
limiti public bucket-dəki fayllar ucbatından aşılmışdı. Supabase qoşulanda AnaMuslim-də yığılmış
tələlər:

- **RLS bloklayanda PostgREST xəta yox, boş nəticə qaytarır** — yazma "uğurlu" görünür. Yazma
  sorğularını `select()` ilə göndər və təsirlənən sətir sayını yoxla.
- **PostgREST bir cavabda ən çox 1000 sətir verir**, xəta vermədən kəsir. Böyüyə bilən cədvəli
  `range()` ilə səhifələ; sayı sətir çəkib sayma — aqreqat view/RPC işlət.
- **`check (a or b)` NULL-da keçir** (null pozuntu sayılmır). Sütun-qrupu şərtini `case … else
  false end` ilə və ya hər budağa açıq `is not null` ilə yaz.
- **View yaradanda** `security_invoker = true` qoy və lazımsız `GRANT`-ları geri al — yoxsa view
  RLS-i keçir. Sonra `get_advisors(type: security)` ilə yoxla.
- **Yeni funksiya:** `set search_path = public, pg_temp`; trigger funksiyasıdırsa
  `revoke execute … from public, anon, authenticated` (əks halda RPC kimi açılır).
- Admin yoxlaması klientdə aparılmır — qapı yalnız serverdə (RLS).
