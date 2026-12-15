# Məzmun mənbələri

`content/raw/` — xam məlumat (dəyişdirilmir). `content/tools/` — app paketlərini quran skriptlər.

| Fayl | Mənbə | Çəkilmə tarixi | Qeyd |
|---|---|---|---|
| `quran-uthmani.txt` | Tanzil.net — Uthmani **1.0.2**, CC BY 3.0 (AnaMuslim-də `tools/tajweed/cache/cpfair-quran-uthmani.txt` nüsxəsi) | 2026-12-07 | Mətn dəyişdirilmir. Fayl "bismillah əlavə et" seçimi ilə endirilib: build zamanı 112 surənin 1-ci ayəsindəki bu əlavə çıxarılır. Dayanma işarələri yoxdur. Tanzil-in hazırkı versiyası 1.1-dir. |
| `quran_translations_data.json` | AnaMuslim Supabase (Tokio) — Mürşüd Yusifoğlu tərcüməsi, 6236 ayə | 2026-12-07 | Canlı baza Oracle self-host-dadır; Tokio nüsxəsi 2026-10-16-ya qədər eyni idi, sonrakı tərcümə düzəlişləri burada olmaya bilər. |
| `wbw_az.json.gz` | AnaMuslim `tools/wbw-az/build/` — azərbaycanca sözbəsöz v1, 77 429 söz | 2026-12-07 | 37:130-da söz sayı Tanzil ilə uyğun gəlmir (إِلْ يَاسِينَ) — orada sözbəsöz göstərilmir. |
| `hadith*.json` | AnaMuslim Supabase (Tokio) — *Müheymin* 1–7 (Mürşüd Yusifoğlu): 7 cild, 41 kitab, 1273 bab, 516 alt-bab, 3928 hədis | 2026-12-07 | Ərəb mətni (əksəriyyəti hərəkəli), Azərbaycan tərcüməsi, mənbə. App-a hələ qoşulmayıb (plan: v2 hədis qatı). |

## Build

```bash
python3 -I content/tools/build_quran.py   # → app/assets/quran/quran.json.gz (~1.3 MB)
```

Supabase-dən yenidən çəkmək: `pull_supabase.py` (publishable açar ilə, REST, 1000-lik səhifələr).

## Səs

| Növ | Mənbə | Yer | Həcm |
|---|---|---|---|
| Ayə qiraəti | EveryAyah — Abdullah Basfar 64kbps (`everyayah.com/data/Abdullah_Basfar_64kbps/SSSAAA.mp3`) | `audio/ayah/basfar/` (6236) | ≈ 0.9 GB |
| Söz-söz | Quran.com CDN (`audio.qurancdn.com/wbw/SSS_AAA_WWW.mp3`) | `audio/wbw/SSS/` (77 429) | ≈ 4.0 GB |
| Dərs cümlələri | Gemini 3.8 Flash TTS, səs `ar-001-tutor-1` (müəllim, fusha), Batch API, `app/tool/gen_tts_gemini.py --batch` — bütün kitablar, tək səs (2026-12-15; əvvəl Google Cloud `ar-XA-Chirp3-HD-Erinome`, ondan əvvəl Kitab 1 ElevenLabs Asmaa və macOS Majed idi). Mənbə: `content/tts_gemini/` (`progress.json`, hələ problemli fayllar `qa_flagged.json`); köhnə Chirp nüsxələri `content/tts_cloud_b*/` | `app/assets/audio/tts/` (`manifest.json`: fayl → mətn) | — |

```bash
python3 -I content/tools/fetch_audio.py ayah|wbw|all [--only 31:11,14:52]   # davam etdirilə bilər
```

- Çəkilmə: 2026-12-07. Xətalar `audio/errors_*.txt`, gediş `audio/log_*.txt`.
- Söz nömrələri Quran.com bölgüsündədir (wbw_az ilə eyni). App-da söz səsi yalnız Tanzil söz sayı uyğun gələn ayələrdə oxunur (37:130-da yox).
- App-a hələlik yalnız dərsdə lazım olan fayllar kopyalanır (`app/assets/audio/`; Dərs 1: 31:11, 14:52; Dərs 2: 32:6, 76:11). Tam toplu app paketinə sığmır: öz serverdən/CDN-dən endirilib keşlənməlidir.
- Lisenziya: Quran.com söz səslərinin istifadə şərtləri yazılı şəkildə yoxlanmayıb (planda "açıq sual"). Yayımdan əvvəl təsdiqlənməlidir.
- Quran üçün TTS istifadə olunmur.
- Dərs cümlələri: yeni mətnləri `app/assets/audio/tts/manifest.json`-a yaz (fayl → mətn) və `python3 app/tool/gen_tts_gemini.py --batch` işlət (yalnız çatışmayanları yaradır, `content/tts_gemini/`-a), sonra faylları `app/assets/audio/tts/`-a köçür və `cd app && dart run tool/build_audio_packs.dart split`. Son hərəkəsi düşən faylı `--batch --strict --only adlar.txt` ilə təkrar istə. İstisna: `فِي` (`fafed255.m4a`) istifadəçinin seçdiyi Gemini səsidir, üzərinə yazma. Fayl adı mətnin FNV-1a həşidir (`lib/data/tts.dart`), ona görə insan səsi yazılanda eyni adla faylı əvəz etmək kifayətdir. Siyahı: nümunələr, lüğət sözləri, dinləmə təmrinləri.
- **Majed (macOS) istifadə olunmur** (lisenziyası kommersiya yayımına icazə vermir) — `tool/gen_tts.dart` köhnə prototip skriptidir. `gen_tts_elevenlabs.dart` də artıq işlədilmir — onu `--force` ilə işlətsən Google səslərini Asmaa ilə əvəz edər.

## Quran say göstəriciləri

Lüğətdəki "Quranda N×" rəqəmləri **Quranic Arabic Corpus** morfologiyasındandır
(`content/raw/quranic-corpus-morphology-0.4.zip`, v0.4, © Kais Dukes, GNU GPL — fayl dəyişdirilmədən saxlanır;
şərt: mənbə göstərilsin və corpus.quran.com-a link verilsin — app-ın «Mənbələr» vərəqində var). Yükləmə:
corpus.quran.com/download (e-poçt + şərtlərin qəbulu, istifadəçi endirdi 2026-12-11).

Hər lüğət sözünün say qaydası `content/quran_counts.json`-dadır (`spec` + `count`), qayda dili skriptin
başındadır. Qısa: lüğət forması lemmanın özüdürsə (كَتَبَ, بَيْتٌ) lemmanın bütün formaları (+ lüğətdə yazılan
cəmin ayrıca lemması), təsrif olunmuş formadırsa (كُنْتُ, يَكْتُبُ, لَمْ يَكُنْ, رَجُلَيْنِ) yalnız həmin forma.
Quranda olmayan söz — 0.

```bash
python3 -I content/tools/quran_corpus_counts.py           # JSON Corpus ilə uyğundurmu
python3 -I content/tools/quran_corpus_counts.py --update  # spec dəyişəndən sonra count-ları yenilə
python3 -I content/tools/quran_corpus_counts.py --apply   # rəqəmləri course.dart, lessons/*.dart, books_3_4.json-a yaz
```

Yeni lüğət sözü əlavə edəndə `quran_counts.json`-a qayda yaz (`app/test/quran_counts_test.dart` yoxlayır).
Köhnə `content/tools/quran_counts.py` (Tanzil mətnindən forma uyğunluğu ilə təxmini say) artıq işlədilmir:
onun rəqəmlərinin ~60%-i Corpus-dan fərqli idi (məs. أُمٌّ 248 — أَمْ bağlayıcısı da sayılırdı; فِيهِ 374, əslində 128).

## "Quranda" ayələrinin seçimi

Ayə dərsdəki sözün **sözbəsöz qlosu dərsdəki mənaya uyğun gələndə** seçilir. Məs. ذَٰلِكَ sözbəsöz
tərcümədə 279 yerin 274-ündə "bu" (bu, bundan, bunun…), 5-ində "o" verilib (2:2 də "bu"), ona görə Dərs 2 üçün 32:6 və
76:11 götürülüb.

## Lüğət şəkilləri

`content/vocab_images/` — Gemini ilə hazırlanıb (2026-12-08), 2026-12-14-də istifadəçi yoxlayıb: 8 lazımsız şəkil
(هُدًى، كَرِيمٌ، حَكِيمٌ، صَالِحٌ، مُسْلِمٌ، مُؤْمِنٌ، قَيِّمٌ، حِكْمَةٌ) silindi, 18-i Inkscape-də yenidən çəkildi (saylar artıq
rəqəmlədir: böyük 3 + altında ٣), 32 söz üçün yeni şəkil əlavə olundu. `manifest.json` 178 sözün siyahısıdır (təsviri `subject`,
faylı `file` sahəsində); 15 söz eyni faylı paylaşır (ثَلَاثٌ → `thalathah.png`, بِيضٌ → `abyad.png`). 14 söz `<slug>.jpg` AI şəklidir,
qalanı `svg/<slug>.svg` vektor rəsmi + ondan 1024 px-ə render olunmuş `<slug>.png`. `index.html` köhnə önizləmədir,
`review.html` yoxlama səhifəsidir (işarələ → siyahını kopyala). App-a SVG yox, PNG gedir: SVG-lərin hamısı `<filter>` (parıltı/kölgə) işlədir, `flutter_svg`
filtrləri atır. SVG dəyişsə, PNG-ni yenidən render et. `needs_audit: true` olanlar (insan/heyvan fiqurları, saylar) insan
gözü ilə yoxlanmalıdır — fiqurlar üzsüz çəkilib.

2026-12-14 (sonra): Kitab 2-nin 10 feli/sifəti üçün eyni üslubda yeni SVG (Claude yazıb, eyni `defs` başlığı): `kataba`, `qaraa`,
`fataha`, `akala`, `shariba`, `rajaa`, `bana`, `rama`, `tafa`, `marid` — fel formaları bir şəkli paylaşır (كَتَبَ/يَكْتُبُ/اُكْتُبْ →
`kataba.png`), manifest 196 söz. Fellər fiqursuz, hərəkətin izi ilə verilir və mövcud əşya şəklindən fərqlənməlidir: «yazdı» —
kağızda yazı izi (qələm = قَلَمٌ), «oxudu» — rehalda kitab (كِتَابٌ), «açdı» — açıq qapı və işıq (بَابٌ), «yedi» — dişlənmiş
çörək (طَعَامٌ), «içdi» — əyilmiş stəkan (مَاءٌ), «atdı» — uçan daş (حَجَرٌ). Səcdə üçün şəkil yoxdur: namaz (صَلَاةٌ) şəkli
xalçalı mehrabdır. Render: `inkscape <slug>.svg --export-type=png --export-width=1024 --export-filename=<slug>.png`.
Blender sınağı (`content/blender/`) istifadəçi tərəfindən rədd edildi — köhnə üslub qalır.

App-a qoşmaq (512 px JPEG-ə çevirir — fon qeyri-şəffafdır, ~25 KB/şəkil, cəmi ~3.4 MB;
`app/assets/vocab/` + `app/lib/data/vocab_images.dart` yaradır):

```bash
python3 content/tools/build_vocab_images.py
```
