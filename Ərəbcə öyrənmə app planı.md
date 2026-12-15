# Ərəbcə öyrənmə app-ı — layihə planı

**Versiya:** 0.1 · **Tarix:** 7 dekabr 2026 · **Ad:** Lisany (`com.cafarovceyxun.lisany`, 2026-12-08)

---

## 0. Qısa xülasə

Bu app Mədinə kitablarının (Dr. V. Abdur Rahim, *Durus əl-luğə əl-ərəbiyyə li-ğeyri ən-natiqinə biha*) qrammatika ardıcıllığı ilə qurulur. İzahlar Azərbaycan dilində olacaq, app **tam pulsuz və reklamsız** olacaq. iOS və Android üçün bir kodla Flutter-də yazılır.

Bazardakı adi kurslardan fərqi Quranla bağlılığıdır:

- hər dərsdə öyrənilən söz və struktur Quranda göstərilir;
- sözlər real qarinin səsi ilə söz-söz dinlənilir;
- istifadəçi "Quranın neçə faizindəki sözləri tanıyıram" göstəricisini izləyir.

Sonrakı səviyyələrdə əlimizdəki 2000-dən çox hədis oxu mətni kimi istifadə olunur.

**MVP hədəfi:** Kitab 1 (23 dərs), təxminən **4 aya** App Store və Google Play-də.

---

## 1. Qəbul edilmiş qərarlar

| Mövzu | Qərar | Səbəb |
|---|---|---|
| App forması | Ayrıca app, **Flutter** | iOS + Android bir kodla; AnaMuslim (Swift) olduğu kimi qalır, ondan keçid verilir |
| Metod | **Mədinə kitabları**, Kitab 1-dən başlayaraq | Qrammatika əsaslı, klassik struktur; Quranı anlamaq məqsədinə ən uyğun metod |
| Gəlir modeli | **Tam pulsuz, reklamsız** (sədəqə-cariyə) | Tanzil tərcümələrinin və Quranic Arabic Corpus-un qeyri-kommersiya şərtinə uyğundur |
| Auditoriya | Böyüklər, Quran məqsədli öyrənənlər, uşaq və yeniyetmələr, kurs tələbələri | MVP: böyüklər + yeniyetmələr; uşaq rejimi v2-də; müəllim paneli v3-də |
| Məzmun mənbəyi | Yol A (icazə ilə) və Yol B (orijinal məzmun) paralel | Bax: bölmə 3 |
| Məzmunun saxlanması | "Məzmun kod kimi": JSON fayllar git-də, paketlər Cloudflare R2-də | Trafik (egress) pulsuzdur, app oflayn işləyir, versiyalar izlənir |
| Backend | Supabase **yalnız** auth, irəliləyiş və səhv bildirişləri üçün | AnaMuslim-də Supabase egress limiti artıq aşılmışdı; ağır trafik R2-yə keçir |
| Dərs audiosu | **(2026-12-15)** Gemini 3.8 Flash TTS, səs `ar-001-tutor-1` (müəllim, fusha, qadın), Batch API, bütün kitablar; 2519 faylın 48-i hələ yoxlamada problemli (`content/tts_gemini/qa_flagged.json`). Əvvəl **(2026-12-09)** Google Cloud TTS, tək səs — Chirp3-HD Erinome (fusha, qadın), sürət 0.90, bütün kitablar. (2026-12-08-də Kitab 1 ElevenLabs Asmaa idi — Kitab 2–4 Google ilə yarandığı üçün səs eyniləşdirildi) | Təbii fusha; son hərəkə köməkçi söz + sakit nöqtədən kəsmə ilə saxlanır (`app/tool/gen_tts_elevenlabs.dart`). Majed, Habibi-TTS, edge-tts rədd edildi |
| Quran audiosu | Yalnız real qari: söz-söz + ayə | Quran üçün TTS qətiyyən istifadə edilmir |
| Keyfiyyət | Çoxqatlı yoxlama: Claude → Gemini → avtomatik diakritizator → fərqlərin həlli | Müəllim olmadan səhvləri minimuma endirmək |
| Təkrar sistemi | FSRS alqoritmi (`fsrs` Dart paketi, MIT lisenziyası) | Anki-də istifadə olunan müasir alqoritm, açıq mənbəlidir |

---

## 2. Hüquqi məsələlər və lisenziyalar

> Hüquqşünas deyiləm. Aşağıdakılar mənbələrin öz yazdığı şərtlərə əsaslanır. Buraxılışdan əvvəl hər birini rəsmi səhifədən bir daha yoxla.

| Mənbə | Şərt | Bizim üçün nə deməkdir |
|---|---|---|
| Mədinə kitablarının mətni və audiosu | Müəllif hüququ ilə qorunur | Yol A: icazə alırıq. Yol B: yalnız qrammatika ardıcıllığını izləyirik, bütün cümlələri özümüz yazırıq |
| Tanzil Quran mətni | CC BY 3.0. Mətni dəyişdirmək olmaz, mənbə göstərilməli və tanzil.net-ə link verilməlidir | Quran mətni olduğu kimi göstərilir, "Haqqında" ekranında mənbə qeyd olunur |
| Tanzil tərcümələri (Azərbaycan dili) | Yalnız qeyri-kommersiya məqsədi üçün. Başqa istifadə üçün tərcüməçinin və ya naşirin icazəsi lazımdır | App pulsuz və reklamsız qaldıqca uyğundur; tərcüməçinin adı göstərilir |
| Quranic Arabic Corpus (morfologiya) | GPL lisenziyası. FAQ-da kommersiya məqsədi olmamalıdır şərti var, mənbə və link göstərilməlidir | Pulsuz app üçün uyğundur. Alternativ: QuranMorph (Birzeit Universiteti, açıq mənbəli) |
| quran-align (söz vaxtlaması) | CC BY 4.0 | Mənbə göstərilməklə sərbəst istifadə edilir |
| Söz-söz Quran audiosu | Mənbədən asılıdır | **Açıq sual:** mənbə dəqiqləşdirilməlidir |
| 2000+ hədis və tərcümələri | Mənbədən asılıdır | **Açıq sual** |
| Şriftlər | Amiri, Amiri Quran və Noto Naskh Arabic OFL lisenziyalıdır; KFGQPC Hafs-ın öz şərtləri var | OFL şriftləri sərbəst istifadə olunur; KFGQPC üçün şərtlər yoxlanılmalıdır |

**Vacib:** pulsuz model təkcə gəlir qərarı deyil, həm də lisenziya şərtidir. Gələcəkdə reklam və ya ödənişli funksiya əlavə etmək istəsən, Tanzil tərcümələri və Corpus üçün ayrıca icazə lazım olacaq.

Kitabın adı və üz qabığı app-ın adında, ikonunda və reklamında brend kimi istifadə edilmir (Yol A üzrə icazə alınana qədər). "Mədinə metodu" isə ümumi ifadədir.

---

## 3. Məzmun strategiyası: iki yol

### Mədinə metodu necə işləyir

Hər dərs bir qrammatik struktur üzərində qurulur. Struktur çoxlu qısa nümunə cümlə ilə təqdim olunur (çox vaxt sual-cavab formasında). Ardınca təmrinlər gəlir, dərsin sonunda isə yeni sözlər verilir. Kitab 1-də 23 dərs var. Bu ardıcıllıq (hansı struktur nə vaxt gəlir) app-ın "skeleti" olacaq.

### Yol A — icazə ilə

- Kitabın orijinal mətni, müəllifin öz səsi ilə audio (Kitab 1 üçün Dr. Abdur Rahimin özünün oxuduğu MP3-lər mövcuddur) və "açar" kitabındakı həllər istifadə olunur.
- **Üstünlüyü:** ən sürətli yoldur. Mətnin hərəkəsi artıq yoxlanılıb. Kurs tələbələri üçün kitabla 1:1 uyğunluq olur.
- **Necə:** Dr. V. Abdur Rahim (blog: drvaniya.com), Mədinə İslam Universiteti və ya naşirlə əlaqə saxlanılır. Müəllif əvvəllər pulsuz təhsil layihələrinə icazə verib: məsələn, alman dilindəki açar və Fatwa-Online nəşri "müəllifin icazəsi ilə" qeydi ilə yayılıb. Layihənin pulsuz və reklamsız olması müraciəti gücləndirir.

### Yol B — orijinal məzmun

- Struktur ardıcıllığı eyni qalır, amma bütün cümlələri, oxu mətnlərini və təmrinləri özümüz yazırıq.
- Söz seçimində Quranda tez-tez işlənən sözlərə üstünlük verilir. Bu, hüquqi baxımdan təmizdir və Quran məqsədi üçün daha faydalıdır.

### Tövsiyə

**Yol B ilə dərhal başla, Yol A üçün paralel olaraq məktub göndər.** Arxitektura hər iki yolda eynidir, yalnız JSON-un mənbəyi dəyişir. İcazə gəlsə, orijinal mətn ayrıca "seriya" kimi əlavə olunur.

---

## 4. Məhsul

### 4.1 Auditoriyalara görə yanaşma

| Auditoriya | Nə alır | Nə vaxt |
|---|---|---|
| Sıfırdan başlayan böyüklər | Əsas dərs axını | MVP |
| Quranı anlamaq istəyənlər | "Quranda" bölməsi, söz-söz audio, Quran əhatəsi faizi | MVP |
| Yeniyetmələr | Əsas axın, ardıcıl günlər seriyası (streak), qısa sessiyalar | MVP / v1.x |
| Uşaqlar | Ayrıca "uşaq rejimi": şəkilli kartlar, səsə əsaslanan oyunlar, iri interfeys | v2 |
| Kurs/mədrəsə tələbələri | Dərs nömrələri kitabla eynidir, ona görə sinifdə köməkçi vasitə kimi işlənir; sonra müəllim paneli gəlir | MVP / v3 |

### 4.2 MVP (v1.0) funksiyaları

1. **Onboarding:** məqsəd seçimi (ümumi və ya Quran) və anonim hesab, yəni qeydiyyatsız başlamaq olur.
2. **Dərs ekranı:** struktur izahı → nümunələr (audio, tərcüməni və hərəkələri aç/bağla, sürət) → "Quranda" → yeni sözlər → təmrinlər → nəticə.
3. **Təmrinlər (6 tip):** çoxseçimli sual, boşluq doldurma, dinləyib seçmə, uyğunlaşdırma, sözləri düzüb cümlə qurma, düzgün sonluğu seçmə (i'rab).
   **Səviyyələr (2026-12-08):** hər dərsin 5 səviyyəsi var (2026-12-10-dan; əvvəl 3) — 1 tanışlıq, 2 məşq, 3 çətin, 4 möhkəmləndirmə, 5 ustalıq (hər biri 15 təmrin). ~~1-ci səviyyə növbəti dərsi açır~~ (2026-12-14-dən: növbəti dərs əvvəlkinin 3-cü səviyyəsi keçiləndə açılır; 2026-12-15-dən səviyyə 3 səhvə qədər dərhal keçilir, çox səhvdə səhvlər düzəldiləndə tamamlanır; 4–5 istəyə bağlı möhkəmləndirmədir); dərsin hər sözü 2–5-ci səviyyələrdə 3 dəfə klaviatura ilə yazılır; hamısı keçiləndə dərs "mənimsənilir" (tac).
4. **Söz kartları:** FSRS ilə gündəlik təkrar; Quranda olan sözlər qarinin səsi ilə səslənir.
5. **Quran qatı:** sözə toxunanda qarinin səsi çalınır; lemmanın Quranda neçə dəfə işləndiyi göstərilir; "Quran əhatəsi" faizi hesablanır.
6. **Oflayn rejim:** ilk 3 dərs app-ın içində gəlir, qalanları bir toxunuşla yüklənir.
7. **Səhv bildir:** hər cümlənin yanında düymə var, bildiriş Supabase-ə düşür.
8. **İrəliləyiş:** bitmiş dərslər, öyrənilən sözlər, Quran əhatəsi.
9. **Haqqında:** bütün mənbələrin göstərildiyi ekran.

### 4.3 Sonrakı versiyalar

- **v1.x:** Kitab 2, ardıcıl günlər seriyası və xatırlatma bildirişləri (✓ 2026-12-08), AnaMuslim ilə qarşılıqlı keçid.
- **v2:** ayə oxunarkən sözlərin vurğulanması (karaoke), hədis oxu bölməsi, uşaq rejimi, yazma təmrini (ərəb klaviaturası ilə).
- **v3:** müəllim paneli (sinif kodu ✓, dərs tapşırmaq, irəliləyişə baxmaq ✓ — 2026-12-08), danışma təmrini, digər interfeys dilləri (türk, rus, ingilis).

---

## 5. Məzmun modeli

### 5.1 İerarxiya

`Seriya (medina) → Kitab (1) → Dərs (1–23) → Bölmə → Element`

Söz bazası (`lexicon`) ayrıca saxlanılır, dərslər sözlərə id ilə istinad edir. Beləliklə, bir söz bir neçə dərsdə təkrarlansa da, onun kartı və audiosu bir olur.

### 5.2 Nümunə: Dərs 1 (هَذَا)

Aşağıdakı cümlələr orijinaldır (Yol B), sözlər Quranda işlənən sözlərdən seçilib.

```json
{
  "id": "medina1-l01",
  "series": "medina",
  "book": 1,
  "lesson": 1,
  "version": 1,
  "status": "draft",
  "title": { "ar": "هَذَا", "az": "Bu — yaxın üçün işarə əvəzliyi" },
  "objectives": [
    "هَذَا ilə sadə ismi cümlə qurmaq",
    "مَا və مَنْ sualları arasındakı fərq",
    "أَ sual ədatı və نَعَمْ / لَا cavabları"
  ],
  "sections": [
    {
      "type": "structure",
      "az": "هَذَا (bu) yaxında olan, kişi cinsində tək əşya və ya şəxsi göstərir. هَذَا جَبَلٌ cümləsində هَذَا mübtəda, جَبَلٌ xəbərdir. Sonluqdakı tənvin (ـٌ) sözün qeyri-müəyyən olduğunu göstərir. مَا əşya, مَنْ insan haqqında sual verir; أَ cümləni sual cümləsinə çevirir.",
      "examples": ["ex01", "ex05", "ex07"]
    },
    {
      "type": "examples",
      "items": [
        { "id": "ex01", "ar": "هَذَا جَبَلٌ.", "az": "Bu dağdır.", "voice": "m" },
        { "id": "ex02", "ar": "هَذَا بَحْرٌ.", "az": "Bu dənizdir.", "voice": "f" },
        { "id": "ex03", "ar": "مَا هَذَا؟", "az": "Bu nədir?", "voice": "m" },
        { "id": "ex04", "ar": "هَذَا نَجْمٌ.", "az": "Bu ulduzdur.", "voice": "f" },
        { "id": "ex05", "ar": "مَنْ هَذَا؟", "az": "Bu kimdir?", "voice": "m" },
        { "id": "ex06", "ar": "هَذَا رَجُلٌ.", "az": "Bu kişidir.", "voice": "f" },
        { "id": "ex07", "ar": "أَهَذَا وَلَدٌ؟", "az": "Bu oğlandır?", "voice": "m" },
        { "id": "ex08", "ar": "نَعَمْ، هَذَا وَلَدٌ.", "az": "Bəli, bu oğlandır.", "voice": "f" },
        { "id": "ex09", "ar": "أَهَذَا كِتَابٌ؟", "az": "Bu kitabdır?", "voice": "m" },
        { "id": "ex10", "ar": "لَا، هَذَا قَلَمٌ.", "az": "Xeyr, bu qələmdir.", "voice": "f" }
      ]
    },
    {
      "type": "quran",
      "note_az": "هَذَا Quranda da eyni quruluşda işlənir. Mətn Tanzil-dən, audio söz-söz qiraətdən avtomatik gəlir.",
      "refs": [
        { "ayah": "31:11", "highlight": [1] },
        { "ayah": "14:52", "highlight": [1] }
      ]
    },
    {
      "type": "vocab",
      "items": ["lex:jabal", "lex:bahr", "lex:najm", "lex:rajul", "lex:walad", "lex:kitab", "lex:qalam"]
    },
    {
      "type": "exercises",
      "items": [
        { "id": "q01", "kind": "choice", "prompt_ar": "___ هَذَا؟ هَذَا رَجُلٌ.", "options": ["مَنْ", "مَا"], "answer": 0, "hint_az": "İnsan haqqında soruşulur." },
        { "id": "q02", "kind": "choice", "prompt_ar": "___ هَذَا؟ هَذَا جَبَلٌ.", "options": ["مَنْ", "مَا"], "answer": 1 },
        { "id": "q03", "kind": "listen_choice", "audio_of": "ex09", "options_az": ["Bu kitabdır?", "Bu qələmdir.", "Bu kimdir?"], "answer": 0 },
        { "id": "q04", "kind": "order", "tokens": ["قَلَمٌ", "هَذَا"], "answer": "هَذَا قَلَمٌ" },
        { "id": "q05", "kind": "ending", "prompt_ar": "هَذَا ___", "options": ["نَجْمٌ", "نَجْمًا", "نَجْمٍ"], "answer": 0, "hint_az": "Xəbər mərfu olur (ـٌ)." }
      ]
    }
  ],
  "review": { "claude": "draft", "gemini": null, "diacritizer": null, "human": null }
}
```

Söz bazasından bir element:

```json
{
  "id": "lex:jabal",
  "ar": "جَبَلٌ",
  "plural_ar": "جِبَالٌ",
  "root": "ج ب ل",
  "pos": "noun",
  "gender": "m",
  "az": "dağ",
  "quran_lemma": "جَبَل"
}
```

### 5.3 Məzmun qaydaları

- Hər `ar` sahəsi **tam hərəkəli** yazılır. Hərəkəsiz variant build zamanı avtomatik yaradılır, əl ilə yazılmır.
- **Quran mətni JSON-a heç vaxt əl ilə yazılmır.** Ona yalnız `surə:ayə` və söz mövqeyi ilə istinad edilir. Mətn Tanzil-dən, audio söz-söz qiraətdən avtomatik gəlir.
- Hər elementin sabit `id`-si var. Audio faylı, söz kartı və səhv bildirişi bu id-yə bağlanır, ona görə id-lər dəyişdirilmir.
- Status axını belədir: `draft → reviewed → verified → published`. Paketə yalnız `published` dərslər düşür.
- Dərsdə hər dəyişiklik olanda `version` artır, app yalnız dəyişən paketləri yükləyir.

---

## 6. Məzmun istehsalı və yoxlama

### 6.1 Axın

```
Fihrist xəritəsi
  → [Claude] dərs qaralaması (JSON)
  → validate.py         sxemin və qaydaların yoxlanması
  → gemini_review.py    müstəqil qrammatika və tərcümə yoxlaması
  → diacritic_check.py  avtomatik diakritizatorla müqayisə
  → fərqlərin həlli     üçüncü rəy + lüğət; qərar qeyd olunur
  → tts_build.py        Azure TTS → MP3
  → dinləmə yoxlaması   işarələnmiş cümlələr mütləq dinlənilir
  → build_packs.py      paket + manifest → R2
```

### 6.2 Addımlar

1. **Qaralama (Claude).** Dərsin strukturu və yeni sözləri əsasında JSON yazılır. Dil sadə və standart olur, nadir konstruksiyalar işlədilmir.
2. **Sxem yoxlaması.** JSON Schema yoxlayır ki: hər cümlənin `ar` və `az` sahəsi var, id-lər unikaldır, `ar` sahəsində hərəkəsiz söz qalmayıb, Quran mətni əl ilə yazılmayıb.
3. **Gemini yoxlaması.** Aşağıdakı promptla aparılır. Gemini düzəlişləri özü tətbiq etmir, yalnız problemləri qeyd edir.
4. **Diakritizatorla müqayisə.** Cümlənin hərəkələri silinir, CAMeL Tools (və ya Mishkal) ilə yenidən hərəkələnir və bizim variantla söz-söz müqayisə edilir. Alətlər sonluqları və sükunu fərqli yaza bildiyi üçün müqayisədən əvvəl mətn normallaşdırılır:
   - sözün **gövdəsində** fərq → yüksək prioritet;
   - yalnız **sonluqda** fərq → orta prioritet (i'rab yoxlanılır);
   - sükun, həmzətül-vasl kimi yazı fərqləri → nəzərə alınmır.
5. **Fərqlərin həlli.** Üç mənbə razılaşırsa, cümlə keçir. Fərq varsa, üçüncü model və lüğət (məsələn Almaany) əsasında qərar verilir və `decisions.md`-də qeyd olunur. Həll olunmayan cümlələr "müəllim siyahısı"na düşür.
6. **TTS və dinləmə.** Səs sözü səhv oxuyursa, əvvəlcə hərəkə yoxlanılır, sonra tələffüz SSML ilə düzəldilir.
7. **Buraxılışdan sonra.** "Səhv bildir" → `content_reports` cədvəli → həftəlik baxış → düzəliş → yeni versiya.

**Müəllim (opsional):** bütün kitabı deyil, yalnız "müəllim siyahısı"ndakı cümlələri yoxlayır. Bakıda ərəb dili müəllimi və ya bu ixtisasın tələbəsi üçün bir neçə saatlıq işdir.

### 6.3 Gemini üçün yoxlama promptu

Prompt ingiliscə yazılıb; istəsən Azərbaycan dilinə çevirmək olar. Tərcümələr yenə Azərbaycan dilində yoxlanılır.

```text
You are an expert in Arabic grammar (nahw, sarf, i'rab) and a careful Azerbaijani translator.
You will receive one lesson in JSON. Check only the "ar" fields (Arabic with full diacritics)
and the "az" fields (Azerbaijani translation).

For every item check:
1. Diacritics: every letter, including shadda, sukun, tanwin, hamza and the final case ending.
2. Grammar and i'rab: is the sentence correct?
3. Spelling: hamza seat, taa marbuta, alif maqsura.
4. Translation: does "az" give exactly the meaning of "ar"?

Rules:
- Do not rewrite correct items. Do not suggest stylistic alternatives.
- If you are not sure, report it with confidence "low".
- Answer with a JSON array only (an empty array if there are no issues):
[{"id": "...", "field": "ar|az", "problem": "...", "fix": "...", "confidence": "high|medium|low"}]
```

---

## 7. Audio strategiyası

| Növ | Mənbə | Format | Yer |
|---|---|---|---|
| Dərs cümlələri və sözlər | Gemini 3.8 Flash TTS `ar-001-tutor-1` (2026-12-15; əvvəl Google Cloud Chirp3-HD Erinome, ondan əvvəl ElevenLabs Asmaa, plan: Azure Hamed/Zariyah) | M4A AAC 64 kbps, mono, 24 kHz | Hazırda app-ın içində: `app/assets/audio/tts/{fnv1a(mətn)}.m4a` (2026 fayl, ~44 MB) |
| Quran — söz-söz | Əlimizdəki söz-söz audio (mənbə dəqiqləşdiriləcək) | MP3 və ya M4A | R2: `quran/wbw/{SSS}_{AAA}_{WWW}.mp3` |
| Quran — ayə | Real qarilər (məsələn EveryAyah) | MP3 | R2 və ya mənbənin CDN-i |
| Hədis (v2) | TTS, "süni səs" etiketi ilə | MP3 | R2 |

**Qaydalar:**

- **Quran üçün TTS yoxdur:** nə ayə, nə söz.
- Sual-cavab cümlələrində iki səs istifadə olunur: sual kişi səsi, cavab qadın səsi ilə. Bu, Mədinə tipli sual-cavabları canlandırır.
- Yavaş oxu üçün ayrıca fayl yaradılmır, sürəti app özü tənzimləyir (0.6×–1.0×).
- Opus formatı köhnə iOS versiyalarında problem yarada bilər. Ona görə Quran söz audiosu lazım olsa ffmpeg ilə MP3 və ya M4A-ya çevrilir.
- Fayl adları sabit id-lərdən yaranır və fayllar dəyişmir (immutable), ona görə uzun müddət keşdə saxlanılır.
- Kitab 1 üçün təxminən 1 500 TTS faylı gözlənilir, ümumi həcm 20–30 MB civarında olacaq. Azure-un pulsuz limiti (neyron səslər üçün ayda 0,5 milyon simvol) bunun üçün kifayətdir.

---

## 8. Texniki arxitektura

### 8.1 Ümumi sxem

```
content/ (git) ──build──► Cloudflare R2: JSON paketlər + audio ──CDN──► Flutter app
                                                                            ▲
Supabase: auth + irəliləyiş + səhv bildirişləri ◄────── sinxronizasiya ─────┘
```

- Məzmun və audio heç vaxt Supabase-dən keçmir, ona görə Supabase trafiki çox kiçik qalır.
- **Bonus:** AnaMuslim-in audio fayllarını da R2-yə köçürsən, oradakı Supabase egress problemi də həll olunar. R2 internetə gedən trafik üçün pul almır.

### 8.2 Flutter paketləri

| Ehtiyac | Paket |
|---|---|
| State idarəsi | `flutter_riverpod` |
| Naviqasiya | `go_router` |
| Lokal baza | `drift` (+ `drift_flutter`), SQLite |
| Audio | `just_audio` |
| Backend | `supabase_flutter` |
| Təkrar sistemi | `fsrs` |
| Şəbəkə | `dio` |
| Lokalizasiya | `flutter_localizations` + `intl` (ARB faylları, əvvəlcə `az`) |
| Fayl yolları | `path_provider` |

### 8.3 Repo strukturu

```
arabic-app/
├── content/                  # məzmunun mənbəyi, git-də versiyalanır
│   ├── medina1/
│   │   ├── l01.json
│   │   └── ...
│   ├── lexicon.json
│   ├── syllabus_medina1.json # 23 dərsin struktur xəritəsi
│   └── decisions.md          # hərəkə mübahisələri üzrə qərarlar
├── tools/                    # Python skriptləri
│   ├── schema/lesson.schema.json
│   ├── validate.py
│   ├── gemini_review.py
│   ├── diacritic_check.py
│   ├── tts_build.py
│   ├── quran_import.py       # Tanzil + Corpus + söz-söz audionun birləşdirilməsi
│   └── build_packs.py
├── app/                      # Flutter
│   └── lib/
│       ├── core/             # arabic_text, audio, db, sync
│       └── features/         # onboarding, lessons, exercises, review, quran, progress, settings
└── supabase/
    └── migrations/
```

### 8.4 Ərəb mətni ilə iş

- **Şriftlər:** dərs mətni üçün Noto Naskh Arabic və ya Amiri; Quran üçün Amiri Quran və ya KFGQPC Hafs. Şriftlər app-ın içinə qoyulur ki, oflayn da işləsin.
- **Ölçü və sətir aralığı:** ərəb mətni Latın mətnindən 1.3–1.5 dəfə böyük olmalı, `height` ən azı 1.8 olmalıdır, yoxsa hərəkələr kəsilir.
- **İstiqamət:** interfeys soldan sağa (LTR) işləyir, ərəb blokları isə `Directionality(textDirection: TextDirection.rtl)` içində olur.
- **Hərəkələri gizlətmək** yalnız dərs mətnində mümkündür. Quran mətninə bu tətbiq olunmur, çünki Tanzil şərtinə görə mətn dəyişdirilmir.

```dart
final _harakat = RegExp(r'[ؐ-ًؚ-ٰٟۖ-ۭـ]');

String stripHarakat(String s) => s.replaceAll(_harakat, '');
```

### 8.5 Oflayn rejim və sinxronizasiya

- App açılanda `manifest.json` yüklənir (versiyalar və sha256). Yalnız dəyişən paketlər endirilir və SQLite-a import olunur.
- İstifadəçi datası əvvəlcə lokal yazılır, internet olanda Supabase-ə göndərilir. Ziddiyyət olarsa, `updated_at` daha yeni olan qalib gəlir.
- **Hesab:** əvvəlcə Supabase anonim girişi istifadə olunur. İstifadəçi istəsə, hesabı sonra Apple, Google və ya e-poçtla bağlayır. Google ilə giriş olarsa, Apple qaydalarına görə Sign in with Apple da əlavə olunmalıdır.
- R2-yə öz domen bağlanır (məsələn `cdn.<domen>`); `r2.dev` ünvanı yalnız test üçündür.

### 8.6 Supabase sxemi

```sql
-- Dərs irəliləyişi
create table public.lesson_progress (
  user_id      uuid not null references auth.users (id) on delete cascade,
  lesson_id    text not null,                -- 'medina1-l01'
  status       text not null check (status in ('started', 'completed')),
  best_score   smallint check (best_score between 0 and 100),
  completed_at timestamptz,
  updated_at   timestamptz not null default now(),
  primary key (user_id, lesson_id)
);

-- FSRS kartları (dərs sözü və ya Quran lemması)
create table public.review_cards (
  user_id    uuid not null references auth.users (id) on delete cascade,
  card_id    text not null,                  -- 'lex:jabal' və ya 'qlem:<id>'
  due        timestamptz not null,
  fsrs       jsonb not null,                 -- fsrs paketindəki kartın JSON forması
  updated_at timestamptz not null default now(),
  primary key (user_id, card_id)
);
create index review_cards_due_idx on public.review_cards (user_id, due);

-- Məzmun səhvi bildirişləri
create table public.content_reports (
  id              bigint generated always as identity primary key,
  user_id         uuid references auth.users (id) on delete set null,
  content_ref     text not null,             -- 'medina1-l01#ex03.ar'
  content_version int,
  message         text not null check (char_length(message) <= 1000),
  status          text not null default 'new'
                  check (status in ('new', 'confirmed', 'fixed', 'rejected')),
  created_at      timestamptz not null default now()
);

alter table public.lesson_progress enable row level security;
alter table public.review_cards    enable row level security;
alter table public.content_reports enable row level security;

create policy "own_progress" on public.lesson_progress
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "own_cards" on public.review_cards
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "insert_own_reports" on public.content_reports
  for insert to authenticated
  with check ((select auth.uid()) = user_id);
```

`review_logs` cədvəli v2-də əlavə olunacaq: FSRS parametrlərini hər istifadəçiyə görə optimallaşdırmaq üçün.

---

## 9. Quran qatı

### Data importu (`quran_import.py`)

1. Tanzil-in Uthmani mətnindən ayələr və sözlər götürülür.
2. Quranic Arabic Corpus morfologiyasından hər söz üçün kök, lemma və nitq hissəsi götürülür. Corpus sözləri hissələrə (prefiks, gövdə, suffiks) bölür; bunlar `surə:ayə:söz` mövqeyinə görə yenidən birləşdirilir.
3. Söz-söz audio eyni `surə_ayə_söz` açarı ilə bağlanır.
4. **Avtomatik yoxlama:** hər ayədə söz sayı üç mənbədə müqayisə edilir. Mənbələr Quranın ümumi söz sayını fərqli verir (77 429 və 77 430), yəni bir neçə yerdə nömrələnmə sürüşə bilər. Uyğunsuzluq olan ayələr əl ilə yoxlanılır.

### App-da

- **"Quranda" bölməsi:** dərsin strukturu Corpus teqləri ilə axtarılır (məsələn, Dərs 1 üçün işarə əvəzliyi هَٰذَا). Qısa ayələr önə çıxarılır və hər dərs üçün 2–3 nümunə seçilir.
- **Sözə toxun → qarinin səsi.**
- **Quran əhatəsi faizi:** istifadəçinin öyrəndiyi lemmaların Quranda işlənmə sayı ÷ Quranın ümumi söz sayı. Hər yeni söz bu rəqəmi artırır, bu da güclü motivasiyadır.
- **v2 — karaoke:** quran-align vaxtlaması olan qarilərin ayə audiosu oxunarkən sözlər bir-bir vurğulanır. Basfar-ın müəllim qiraəti üçün vaxtlama yoxdur, ona görə bu funksiya vaxtlaması olan qarilərlə işləyəcək.

### Qırmızı xətlər

Quran mətni dəyişdirilmir, hərəkələri gizlədilmir, TTS ilə oxunmur və hər ekranda mənbə göstərilir.

---

## 10. Hədis qatı (v2)

1. **Audit:** 2000+ hədisin ərəb mətni hansı mənbədəndir, hərəkəlidirmi, dərəcəsi (səhih/həsən) qeyd olunubmu, tərcüməçisi kimdir və icazə varmı — bunlar dəqiqləşdirilir.
2. **Lemmatizasiya:** hər hədis build zamanı morfoloji analizdən keçirilir (CAMeL Tools).
3. **"Oxuya biləcəyin hədislər":** istifadəçinin tanıdığı sözlər hədisin ən azı 90%-ni əhatə edirsə, hədis oxu təmrini kimi açılır. Beləliklə hər öyrənilən söz yeni hədislərin kilidini açır.
4. Hər hədisdə mənbə və dərəcə göstərilir. Hərəkələr yuxarıdakı yoxlama axınından keçir. Audio TTS ilədirsə, "süni səs" kimi işarələnir.

**Qeyd:** Dr. Abdur Rahimin hədis mətnləri üzrə ayrıca dərsliyi də var (*Nusus min əl-hədis*). Yəni Mədinə kitablarından sonra hədis oxusu metodun təbii davamıdır.

---

## 11. Uşaqlar və mağaza tələbləri

- **Apple:** app-ı "Kids" kateqoriyasına daxil etmək məcburi deyil. Daxil etsən, üçüncü tərəf analitika və reklam qadağandır, xarici linklər üçün valideyn qapısı (parental gate) lazımdır.
- **Google Play:** hədəf yaş qrupuna 13 yaşdan kiçiklər daxil edilərsə, "Families" siyasəti tətbiq olunur.
- **Bizim yanaşma:** reklam yoxdur, MVP-də üçüncü tərəf analitika yoxdur, şəxsi məlumat minimumdur (anonim hesab). Bu, hər iki mağazanın uşaq tələblərinə uyğunlaşmağı asanlaşdırır.
- **Uşaq rejiminin dizaynı:** canlı varlıqların təsviri bəzi ailələr üçün həssas mövzudur. Şəkilli kartlarda əşya və təbiət illüstrasiyalarına üstünlük vermək təklif olunur.
  **Qərar (2026-12-14):** canlı varlıq göstərilə bilər, amma üzdə göz/burun/ağız olmur; bədən üzvü (burun, qulaq, üz…) ayrıca, tək hissə kimi göstərilə bilər. Təfərrüat: `content/blender/PLAN.md`.
- **Google Play-də 12 tester qaydası:** 13 noyabr 2023-dən sonra açılmış fərdi hesablar app-ı yayımlamazdan əvvəl ən azı 12 testerlə 14 gün fasiləsiz qapalı test keçirməlidir. Kurs və mədrəsə tələbələri ideal tester qrupudur. Testə erkən və 15–20 nəfərlə başla: tester sayı 12-dən aşağı düşsə, 14 günlük müddət yenidən hesablanır.

---

## 12. Yol xəritəsi

| Faza | Müddət | Nəticə |
|---|---|---|
| 0. Hazırlıq | 1 həftə | 23 dərsin struktur xəritəsi, JSON Schema, repo, hesablar, icazə məktubu |
| 1. Pipeline + Dərs 1–3 | 2 həftə | Bütün skriptlər işləyir; 3 dərs yoxlanılıb və səsləndirilib |
| 2. App nüvəsi | 4 həftə | Dərs ekranı, audio, 6 təmrin tipi, söz kartları (FSRS), oflayn paketlər, səhv bildir |
| 3. Quran qatı | 2 həftə | Quran importu, söz-söz audio, "Quranda" bölməsi, əhatə faizi |
| 4. Məzmun: Dərs 4–23 | ~10 həftə (Faza 2–3 ilə paralel) | Kitab 1 tam hazırdır |
| 5. Beta | 2–3 həftə | TestFlight + Google Play qapalı testi (12+ tester, 14 gün) |
| 6. Buraxılış v1.0 | — | App Store və Google Play |

Ümumilikdə təxminən **4 ay** çəkəcək. Ən uzun hissə məzmundur, ona görə o, app işi ilə paralel gedir. Google Play qapalı testini Faza 3-ün sonunda başlatsan, 14 günü qazanmış olarsan.

---

## 13. Xərclər

| Maddə | Qiymət |
|---|---|
| Apple Developer | $99 / il |
| Google Play hesabı | $25, birdəfəlik |
| Azure TTS | Neyron səslər üçün ayda 0,5 milyon simvola qədər pulsuz |
| Cloudflare R2 | 10 GB-a qədər saxlama pulsuz; internetə trafik həmişə pulsuz |
| Domen (R2 üçün) | ~$10–15 / il |
| Supabase | Pulsuz plan (yalnız auth və irəliləyiş üçün) |
| Gemini API | Yoxlama həcmi kiçikdir; qiyməti əvvəlcədən yoxla |
| Müəllim (opsional) | Bir neçə saatlıq iş |

---

## 14. Risklər

| Risk | Təsiri | Tədbir |
|---|---|---|
| Hərəkə və ya qrammatika səhvi | Yüksək | Çoxqatlı yoxlama, "Səhv bildir" düyməsi, şübhəli cümlələrə müəllim baxışı |
| Kitabın müəllif hüququ | Yüksək | Yol B-də yalnız öz mətnimiz; Yol A üçün yazılı icazə |
| Quran mətnində və ya audiosunda səhv | Çox yüksək | Yalnız Tanzil, yalnız id ilə istinad, söz sayının yoxlanması, TTS yoxdur |
| Gələcəkdə reklam və ya ödəniş əlavə etmək | Yüksək | Lisenziyaları pozur — əvvəlcə icazə alınmalıdır |
| Trafik xərcləri | Orta | R2 + oflayn paketlər |
| Həcmin şişməsi (scope creep) | Orta | MVP = Kitab 1; qalan hər şey v1.x və sonrakı versiyalara |
| Google Play test qaydası | 2+ həftə gecikmə | Testə erkən başlamaq, 15–20 tester |
| Tək developer yükü | Orta | Məzmun kod kimi, avtomatik skriptlər, kodu Claude ilə yazmaq |

---

## 15. Lazım olan alətlər və hesablar

- [x] MacBook, Xcode
- [ ] Flutter SDK (`flutter doctor` heç bir xəta göstərməməlidir)
- [ ] Android Studio (Android SDK və emulyator üçün)
- [ ] Python 3.11+, ffmpeg
- [ ] Azure hesabı → Speech resursu (pulsuz F0 tier)
- [ ] Cloudflare hesabı → R2 bucket + domen
- [ ] Gemini API açarı
- [ ] Supabase-də yeni layihə (AnaMuslim-dən ayrı)
- [ ] Apple Developer Program
- [ ] Google Play Console
- [ ] GitHub repo

---

## 16. Açıq suallar

1. **Kitab 1-in fihristi:** 23 dərsin başlıqları və hər dərsin qrammatik mövzusu lazımdır. Fihrist səhifələrinin şəklini göndərsən, struktur xəritəsini mən çıxararam.
2. **Yol A:** müəllifə və ya naşirə məktubu kim göndərəcək? Məktubu ərəb və ingilis dillərində qaralaya bilərəm.
3. **Söz-söz Quran audiosu:** hansı mənbədəndir və istifadə şərtləri nədir?
4. **2000+ hədis:** ərəb mətninin mənbəyi, hərəkəli olub-olmaması, dərəcələri, tərcüməçisi və icazə.
5. **Quran tərcüməsi:** Bünyadov–Məmmədəliyev, yoxsa Musayev?
6. **App adı və bundle ID:** AnaMuslim brendinin bir hissəsi olacaq, yoxsa müstəqil ad?
7. **Google Play hesabı:** fərdi hesabdırmı və nə vaxt açılıb? 12 tester qaydası buna görə tətbiq olunur.
8. **Tester qrupu:** əlaqədə olduğun kurs və ya mədrəsə varmı?

---

## 17. Bu həftə — növbəti addımlar

| Kim | Nə |
|---|---|
| Ceyhun | Fihrist şəkilləri; hədis və söz-söz audio mənbələri haqqında məlumat |
| Ceyhun | Flutter SDK və Android Studio-nu quraşdırmaq, `flutter doctor` |
| Ceyhun | Azure, Cloudflare R2 və Gemini hesabları |
| Claude | JSON Schema + `validate.py` |
| Claude | Dərs 1–2 qaralaması + Gemini promptunun sınağı |
| Claude | Müəllifə və ya naşirə icazə məktubunun qaralaması |

### Kitab 2 — gedişat (2026-12-08-də başlanıb)

Mənbə: Şəkərov, qrammatika 1-2, II kitab (31 dərs, PDF s. 73-dən). App-da dərslər ümumi nömrə ilə
davam edir (Kitab 2 · Dərs 1 = `n 24`, `book1Lessons`), ekranda "Kitab 2 · Dərs N". Kitab 2 Kitab 1
bitəndən sonra açılır. Fayllar: `lessons/b2_unitN.dart`, `levels/levels_b2_unitN.dart`.

- [x] Bölmə 1: Dərs 1 إِنَّ və bacıları, Dərs 2 لَيْسَ, Dərs 3 ism təfdil (أَفْعَلُ) — 3×45 təmrin, Quran: 94:6, 103:2, 88:22, 95:8, 50:16, 87:17
- [x] Bölmə 2 (n 27–29): Dərs 4 keçmiş zaman, 5 feli cümlə — fail/məful, 6 ظَنَّ
- [x] Bölmə 3 (n 30–32): Dərs 7 كَانَ, 8 keçmiş zaman bütün şəxslərdə, 9 nun əl-viqayə
- [x] Bölmə 4 (n 33–36): Dərs 10 muzari, 11 سَـ / سَوْفَ, 12 إِنَّ / أَنَّ, 13 muzari bütün şəxslərdə
- [x] Bölmə 5 (n 37–40): Dərs 14 əmr, 15 لَا النَّاهِيَة və ədatlar, 16 rəng sifətləri, 17 أَنْ
- [x] Bölmə 6 (n 41–43): Dərs 18 nasb/cəzm əlaməti, 19 لَنْ, 20 təsniyənin hallanması
- [x] Bölmə 7 (n 44–46): Dərs 21 لَمْ / لَمَّا, 22 muzarinin üç halı, 23 düzgün kişi cəmi
- [x] Bölmə 8 (n 47–49): Dərs 24 saylar 11–90, 25 كَانَ-ın zamanları / مَا زَالَ, 26 məhmuz və misal fellər
- [x] Bölmə 9 (n 50–52): Dərs 27 əcvəf, 28 naqis, 29 muzaaf fellər
- [x] Bölmə 10 (n 53–54): Dərs 30 fellərin təsniyəsi, 31 sifət uzlaşması
- [x] Kitab 2-nin TTS səsi — 657 fayl, `content/tts_cloud_b2/` (Gemini sessiyası hazırlayıb), app-a köçürüldü; bütün 1215 dərs mətninin səsi var (2026-12-08)
- [ ] Ərəbşünas yoxlaması: Bölmə 2–10-u Sonnet agentləri yazıb (analiz + struktur testi keçib, qrammatika əl ilə yoxlanmayıb). Agentlərin qeyd etdiyi risklər: bəzi `order` cümlələrində nadir alternativ söz sırası; qəsdən səhv distraktor formalar (يَرْمُو، يَرْدُدُ). ~~Quran sayları təxminidir~~ — həll olundu, aşağıya bax.
- [x] Lüğətdəki «Quranda N×» rəqəmləri Quranic Arabic Corpus ilə əvəz olundu (2026-12-11): 704 sözün hər birinin say qaydası `content/quran_counts.json`-da, `quran_corpus_counts.py` + `quran_counts_test`. 446 rəqəm dəyişdi, 190-ı xeyli (məs. أُمٌّ 248→35, فِيهِ 374→128, كَأَنَّ, لَكِنَّ, قُرْآن düzəldi). Ərəbşünas üçün: təsrif formalarının (كُنْتُ = yalnız 1-ci şəxs) qaydası `spec`-də görünür
- [x] Qrammatika izahı açarları (2026-12-11): `ـْ` (cəzm), `ـَيْنِ`, `ـِينَ`, `ـنِي`, keçmiş zaman sonluqları (`ـْتُ`…`ـْتُمَا`), `ـُوا`/`ـْنَ`/`ـَا` (`_grammarGloss`, 15 açar) — 252 ending/choice təmrininin focus-una qoşuldu: yalnız distraktor eyni kökün başqa sonluqlu forması olanda
- [x] Quran məşqi yeni başlayana yüngül (2026-12-08): Kitab 1-də yalnız keçilmiş sözü ayədə tanımaq (yazılışı göstərilən sözü tap → mənası verilən sözü tap → işarələnmiş sözün mənası), 8 sual; qarinin səsindən söz/ayə tapmaq və ayə tərcüməsi Kitab 2-dən qoşulur
- [x] Yazma təmrini (2026-12-08): app-ın öz ərəb klaviaturası, «Ərəbcə yaz» (məna → söz, hərəkəsiz yoxlama); Təkrar → «Yazma» hissəsi, «Qarışıq»da da; dərsin 2-ci səviyyəsinə 2, 3-cü səviyyəsinə 3 yazma sualı
- [x] Yolda təkrar ayrıca (2026-12-08): dərs xəttində deyil, yanında kiçik narıncı yan düyün; açılanda bölmənin öz təkrarı (bitmiş dərsləri, qarışıq), təkrar ekranının narıncı zolağı və fonu var
- [x] 5 səviyyə (2026-12-11): 88 dərsin hamısına 4–5-ci səviyyə (2640 yeni sual, Sonnet agentləri; id `q{n}_46–75`), bütün choice/ending suallarına tərcümə (`tr`), səhvdə izah (`explainOf`); yazma sualları 2–5-ci səviyyəyə paylanır (hər söz 3 dəfə); boşluq xətti `WidgetSpan`, söz bankında seçilən söz boz yer tutur. Agent iş qovluğu (`Lisany-agentler/`) 2026-12-11-də silindi — məzmunun mənbəyi Dart faylları və `content/books_3_4.json`-dur
- [x] 4–5-ci səviyyənin dinləmə cümlələrinə TTS səsi (Chirp3-HD) — 493 fayl `ba2ba0a` commit-indədir; 2026-12-11 yoxlandı: 2519 mətnin hamısının faylı var, yenilərin heç biri səssiz deyil (ən zəif pik 11992)
- [x] Tam öyrənməyə bağlı irəliləmə (2026-12-14, istifadəçi rəyi: 1-ci səviyyə ilə irəli gedirdi): növbəti dərs əvvəlkinin 3-cü səviyyəsi (`AppState.unlockLevel`, boş səviyyə tələb olunmur — `requiredLevels`) keçiləndə açılır; səviyyə yalnız səhvsiz keçilir (`levelPassed`), səhvli cəhd XP verir, irəliləyiş yox — nəticədə «Səviyyə keçilmədi» + «Yenidən cəhd et». Köhnə istifadəçinin bitmiş dərsləri açıq qalır, başlanmamış növbəti dərs bağlanır; son bitmiş dərs yolda «DAVAM ET». Bağlı dərsə toxunanda hansı səviyyənin qaldığı yazılır (`lockedReason`). Bölmə bayramı bölmə növbəti bölməni açanda. Müəllim baxışı və serverə gedən xülasə (dərs sayı, tac, `lesson_levels`) dəyişməyib
- [x] Səviyyənin keçilmə şərti yumşaldıldı (2026-12-15, istifadəçi rəyi: 1 səhvlə də keçmirdi): 3 səhvə qədər dərhal keçilir (`AppState.maxLevelMistakes`), 3-dən çox olanda «Səhvləri düzəlt» bitəndə tamamlanır (`pendingLevels`, `completeFixedLevel`); nəticə ekranında keçiləndə əsas düymə növbəti səviyyədir, son sualda ürək bitsə də nəticə hesablanır, kiçik ekranda sürüşür
- [x] `order` alternativ sıraları (2026-12-11): `Ex.orderAlts` / JSON `order_alts` — 497 ön qoşmalı/zərfli cümlə nəzərdən keçirildi, 107-sinə düzgün alternativ əlavə olundu (feli cümlədə ifadə fail/məfuldan əvvəl, zaman zərfi cümlə əvvəlində). Həsr üçün feldən qabağa keçirmə və müəyyən mübtəda–xəbər yerdəyişməsi qəbul edilmir. Ərəbşünas ümumi yoxlaması ayrıca bənddə qalır

### Kitab 3–4 və bölmə sonu (2026-12-09)

Məzmun: `content/books_3_4.json` (Gemini sessiyası yazıb — Şəkərov, Kitab 3: 17 dərs, Kitab 4: 17 dərs;
Yol B, orijinal cümlələr). App-da ümumi nömrə ilə davam edir: Kitab 3 = n 55–71, Kitab 4 = n 72–88
(`bookFirstLesson`). Dart faylları yaradılandır: `content/tools/build_books_3_4.py` →
`lessons/b{3,4}_unitN.dart`, `levels/levels_b{3,4}_unitN.dart`.

- [x] JSON → Dart çevirici, 34 dərs × 3 səviyyə × 15 = 1530 təmrin, 340 nümunə, 272 söz; yolda 10 bölmə
- [x] Struktur yoxlaması (`checkB2Lessons`): id-lər, lüğət təkrarı (Kitab 1–2 ilə 0 toqquşma), focus sözləri
- [x] Quran: 68 ayə istinadı, vurğu sözləri `quran_repo_test`-də; Basfar + söz-söz səsləri app-a köçürüldü (472 fayl, ~27 MB)
- [x] Yoldakı sandıq (hədiyyə) düyünü silindi — heç vaxt açılmırdı
- [x] Bölmə bitəndə bayram ekranı (`widgets/unit_celebration.dart`): səkkizguşəli ulduz, dalğalar, konfetti,
  «مَا شَاءَ اللَّهُ، لَا قُوَّةَ إِلَّا بِاللَّهِ» — bölmənin son dərsi ilk dəfə bitəndə, bir dəfə
- [x] Kitab 3–4-ün TTS səsi — 811 fayl, Google Cloud `ar-XA-Chirp3-HD-Erinome` (Kitab 2 ilə eyni səs, sürət 0.90),
  `content/tts_cloud_b34/`, app-a köçürüldü; bütün 2026 dərs mətninin səsi var (2026-12-09)
- [x] Kitab 1-in səsi də Google Cloud Erinome ilə yeniləndi (558 fayl, `content/tts_cloud_b1/`) — bütün kurs tək səsdə (2026-12-09)
- [ ] Kitab 1 Google səsini dinləyib yoxla: son hərəkə/tənvin eşidilirmi (Asmaa skriptində `أَيْضًا` hiyləsi vardı, Google skriptində yoxdur)
- [ ] Ərəbşünas yoxlaması: hamısı `status: draft`.
- [x] «Quranda» girişindəki söz (2026-12-11): Dərs 75 tək deyildi — 42 dərsdə (Kitab 3–4-də 33, Kitab 1–2-də 9) ikinci ayədə vurğulanan söz
  girişdə yox idi. İndi `quranWord` hər vurğunu sayır (`A / B`, Tanzil yazılışı), `quran_repo_test` yoxlayır
- [x] `إِنَّ` ilə başlayan 8 `order` cümləsi yoxlandı (2026-12-11): yalnız q61_43-də alternativ var
  (`إِنَّ الْحَارِسَ مِنَ الْمِرْصَادِ يَنْظُرُ`) — `order_alts`-a yazıldı; qalanlarında sıranı qrammatika və ya prompt təyin edir

### APK yeniləmə sistemi (2026-12-08)

Lisany-nin öz Supabase stack-ı (Oracle, `/opt/lisany`) + ayrı domen, `backend/README.md`.

- [x] App: yoxlama (6 saatda bir, keş), mərhələli paylama, məcburi yeniləmə ekranı, Range ilə davam edən endirmə, SHA-256/paket/versiya/imza yoxlaması, PackageInstaller, İrəliləyiş → «Versiya» sətri
- [x] SQL: `lisany_releases`, `lisany_update_policy`, `lisany_admins`, `lisany-apk` bucket, RLS (PGlite-da 40 hal yoxlanıb)
- [x] Ad Lisany: app id `com.cafarovceyxun.lisany` (iOS + Android), Dart paketi `lisany`
- [x] Oracle: `/opt/lisany` stack-ı (9 konteyner, realtime/functions/pooler söndürülüb), miqrasiya tətbiq olundu, supabase-caddy `lisany_edge`-ə qoşuldu, admin paneli lisany-web-də; `smoke_test.py` — 19/19
- [x] Veb admin paneli `admin/` (APK-nın içindən versiya/imza oxuyur, debug açarını rədd edir)
- [x] Buraxılış skripti `app/tool/release_android.sh`, yerli saxta server `app/tool/mock_update_server.py`
- [ ] Telefonda uçdan-uca: endir → icazə → quraşdır (yeni app id ilə yenidən qurulmalıdır)
- [ ] Ceyhun: release açarı (`keytool`) + `android/key.properties`, ehtiyat nüsxəsi
- [x] Domen: `lisany.cafarovceyxun.com` — `.env` URL-ləri, `~/.lisany-release.env` yenilənib
- [x] DNS `lisany` → Oracle serveri (DNS only), supabase-caddy bloku, Let's Encrypt; `smoke_test.py --base https://lisany.cafarovceyxun.com` — 32/32
- [x] Ceyhun: admin istifadəçi (Studio, SSH tuneli), sonra `lisany_admins`-ə əlavə
- [x] Admin paneli yalnız giriş açarı ilə: `is_lisany_admin()` passkey sessiyası tələb edir, admin parolu bağlıdır (2026-12-09, `backend/README.md` → «Admin girişi: giriş açarı»)
- [x] Yeniləmə kanalları (2026-12-09): APK + Google Play + App Store; admin panelində sekmələr, mağaza versiyası
  (versiya + build), `store_url`; app mağaza build-ində «App Store-da / Google Play-də yenilə» (iOS simulyatorda yoxlandı)
- [x] Kanal miqrasiyası və yeni admin paneli Oracle-da (2026-12-09; SQL testi serverdə keçdi)
- [x] Məxfilik səhifəsi canlıdır: https://lisany.cafarovceyxun.com/privacy (`backend/oracle/web/privacy.html`)
- [x] App Store Connect-də app yaradıldı (2026-12-09): Apple ID `6844906320`, link `https://apps.apple.com/app/id6844906320`
      (vəziyyət və qalanlar: `store/app-store.md` → «Vəziyyət»)
- [ ] App Store linkini admin panelinə yaz (App Store → Məcburi yeniləmə → Mağaza səhifəsi)
- [ ] Mövcud test telefonu debug açarı ilə quraşdırılıb — release açarına keçəndə bir dəfə silib yenidən quraşdırmaq lazımdır

### Hesablar və paylaşma (2026-12-08)

- [x] Server: `lisany_accounts`, dostluq, IP limitləri, RPC-lər; SQL testi
- [x] Giriş dizaynı dəyişdi → **Supabase Auth + giriş açarı (passkey)**: GoTrue passkey (beta) yandırıldı,
  `before_user_created` hook-u (yalnız app e-poçtu), gizli e-poçt = bərpa kodundan, `assetlinks.json` (debug açarı);
  `smoke_test.py` 42/42 həm daxildən, həm domen üzərindən
- [x] App: giriş açarı ilə daxil olma, qeydiyyat (parol + ad → bərpa kodu → giriş açarı), bərpa (kod + parol →
  yeni açar), giriş açarlarının siyahısı/silinməsi, bərpa kodu/parol yeniləmə, silmə; 24 hesab testi
- [x] İrəliləyiş sinxronu (birləşmə, ziddiyyət, sıfırlama), reytinq, dostlar, profil ekranları
- [x] Admin panelində istifadəçi moderasiyası (2026-12-11): «İstifadəçilər · moderasiya» — ad ilə axtarış, gizlət/göstər, 50-lik səhifələmə; SQL testi genişləndi
- [x] Admin paneli serverdədir (2026-12-11): bütün fayllar + `vendor/supabase-2.119.2.js` (SHA-256 README ilə eyni); serverdə köhnə CDN-li versiya idi.
  5 SQL test paketi serverdə keçdi (moderasiya yoxlamaları da)
- [ ] Ceyhun: canlı paneldə giriş açarı ilə gir, «İstifadəçilər · moderasiya» bölməsinə bax
- [x] `/admin/` CSP canlıdır (2026-12-11): repodakı Caddyfile serverə köçürüldü (`caddy validate` keçdi, ehtiyat `Caddyfile.bak-20261211024557`); sayt, /privacy, /support, AASA, API yoxlandı
- [x] Release açarının SHA-256-sı → `WEBAUTHN_RP_ORIGINS` + `assetlinks.json` (2026-12-09, serverdə; Google DAL `linked: true`)
- [x] iOS: Associated Domains (`webcredentials:lisany.cafarovceyxun.com`, `Runner.entitlements`) + AASA faylı (repoda)
- [x] AASA + `/support` + yeni Caddyfile serverdədir (2026-12-09)
- [ ] Real iPhone-da giriş açarı (qeydiyyat + giriş)
- [ ] Telefonda uçdan-uca: giriş açarı (Google + Bitwarden, Android 14+), iki cihaz, eyni hesab, sinxron, bərpa

### Xatırlatma, şifrə, müəllim modu (2026-12-08)

- [x] Gündəlik dərs xatırlatması: vaxtı istifadəçi özü seçir (İrəliləyiş ekranı + dərs sonu təklifi);
  oxunan gün bildiriş gəlmir, 14 gün qabağa planlanır, seriya varsa "Seriyan qırılmasın"
- [x] Gündəlik fəaliyyət qeydi (tapşırıq, düzgün, təkrar, dəqiqə) — cihaz üzrə, sinxronda birləşir; həftə qrafiki real oldu
- [x] Uçdan-uca şifrə: irəliləyiş/səhvlər/fəaliyyət telefonda AES-256-GCM, açar paroldan (Argon2id);
  serverdə açıq yalnız reytinq rəqəmləri; yeni telefonda parol bir dəfə soruşulur
- [x] Müəllim modu (v3-dən qabağa çəkildi): sinif kodu, şagird razılığı (qoşulmaq = razılıq, ayrılmaq = geri götürmək),
  müəllim şagirdin səhvlərini, gündəlik tapşırıq/təkrar sayını görür; nüsxə müəllimin açarı ilə şifrəli
- [x] Server: `…185000_lisany_e2e.sql` + `…190000_lisany_teachers.sql` tətbiq olundu, SQL testləri keçdi
- [x] Müəllim: ev tapşırığı (2026-12-11) — sinif ekranında «Ev tapşırığı ver»: dərs + səviyyə (1–5) + son tarix
  (tarixsiz / sabah / 3 gün / 1–2 həftə). Şagird onu yolun başında görür («Ev tapşırığı» paneli, vaxtı keçən qırmızı),
  toxunanda dərs açılır. Müəllim kim bitirib / kim yox görür (şifrəli nüsxədən, server bilmir). Server:
  `20261211120000_lisany_class_assignments.sql` + SQL testi (serverdə geri qaytarılan tranzaksiyada keçdi)
- [x] Ev tapşırığı miqrasiyası Oracle-dadır (2026-12-11): bir tranzaksiyada tətbiq olundu, 6 SQL test paketi canlı sxemdə keçdi,
  PostgREST yeni RPC-ni görür (anon → permission denied)
- [ ] Telefonda: müəllim ev tapşırığı verir → şagird yolun başında görür → bitirir → müəllimdə «bitirib»
- [ ] Telefonda: iki hesabla (müəllim + şagird) uçdan-uca sınaq

### İlk açılış və müəllim baxışı (2026-12-09)

- [x] İlk açılış axını (`screens/onboarding_screen.dart`): üstünlüklər böyük hərflə (reklamsız/pulsuz, açıq mənbəli,
  verilər şifrəli, məlumat toplanmır), 3D düymə vurğusu hər 2 saniyədən bir növbəti bəndə sürüşür →
  bildiriş icazəsi → hesab (istəyə bağlı) → «Müəllimsən?» → müəllim modunun tanıtımı və aktivləşdirmə
- [x] Müəllim baxışı (`AppState.teacherMode`, İrəliləyiş → «Müəllim baxışı»): bütün dərslər və səviyyələr açıq
  (`LessonStatus.open`), ürək itmir; dərsi adi qaydada bitirmək də olur
- [x] Canlı yoxlandı: Android telefonda (release APK) və iOS simulyatorda — bildiriş icazəsi, müəllim modu, 3-cü səviyyəyə birbaşa giriş
- [x] «Müəllim baxışı» açarı yalnız müəllimə görünür (`AppState.isTeacher`: «Müəllimsən? → Bəli» və ya sinif ekranını açanda)
- [x] Sinif demosu (`widgets/class_demo.dart`, video üslubu, 0:33, 7 səhnə): sinif yarat → kodu ver → şagird kodu yazır →
  razılıq → siyahı → irəliləyiş/səhvlər → sinif lövhəsi. İlk açılışda müəllim səhifəsində, sinif ekranında boş halda və ▶ düyməsi ilə
- [x] Sinif lövhəsi: müəllim açsa sinfin ümumi rəqəmləri şagirdlərə; adlı sıralama qarşılıqlı razılıqla
  (`20261209120000_lisany_class_board.sql` + SQL testi, `screens/class_board_screen.dart`, qoşulmada ikinci razılıq)
- [x] Paylaşmanı geri götürmək: sıralamaya baxmayıbsa dərhal, baxıbsa 1 gün sonra (`peeked_at`, «Sıralamaya bax» qapısı);
  müəllim — şagirdi çıxar / yeni kod / sinfi sil, şagird — ayrıl (widget testləri əlavə olundu)
- [x] Şagird demosu (`ClassDemo.student`, 0:24): ilk açılışda «Xeyr, öyrənirəm» → «Sinfinlə birlikdə», «Sinfə qoşul»-da ▶
- [x] Sinif lövhəsi miqrasiyasını Oracle-a tətbiq et (2026-12-09, paylaşma kilidi ilə; 3 SQL test paketi serverdə keçdi)
- [ ] Lövhə və qoşulma razılığını real hesabla (2 telefon / müəllim + şagird) uçdan-uca yoxla
- [ ] «Açıq mənbəli» bəndi qalır (istifadəçinin qərarı, 2026-12-09: repo açıq olacaq) — App Store-a göndərməzdən əvvəl repo public olmalıdır, yoxsa iddia yanlış sayılır
- [x] Müəllim baxışında bölmə təkrarı və Quran düyünləri dərs keçilmədən açıqdır, bölmənin bütün dərsləri ilə (`unitPracticeLessons`, 2026-12-11; iOS simulyatorda yoxlandı)

### Audit qalığı (2026-12-11, `audit/SEHER_HESABAT.md`)

- [x] SQL sərtləşdirməsi (`20261211150000_lisany_hardening.sql` + SQL testi): reytinq keşi (60 s), irəliləyiş hədləri və yazı limiti
  (`rate_limited`), sinif üzvü adı silə bilmir (`in_class`), gizli hesab dostluqda `not_found`, IP-siz qeydiyyat qovası; `unlock`/`sync` növbəsi
- [x] Caddyfile: olmayan yol 404, `/media/*` və demo şəkil/səsinə keş
- [x] XP cihaz üzrə sayğac (`xpBy`, oflayn iki cihazda XP itmir; 1.5.0 ilə uyğunluq testi), `mistakesCleared` 90 günlük təmizləmə,
  Mistake JSON formatı, ürək taymeri yalnız ürək əskik olanda, `_save` yalnız dəyişəni yazır
- [x] Kitab 2–4 səs paketləri: APK 205 → 108 MB, səslər serverdən sha256 yoxlaması ilə endirilir, təklif Dərs 23 sonunda
- [x] DB yedəyi skripti (`backend/oracle/backup/`: pg_dump → age → Oracle Object Storage, systemd timer, bərpa təlimatı)
- [x] CI: GitHub Actions (analyze, test, Corpus say yoxlaması, Kitab 3–4 generator uyğunluğu)
- [x] Dil auditi: `ex68_10` (`فَمَا يَنْسَى`), `ex81_09` real cümlə, yeni səsləri ilə
- [x] Serverə: hardening miqrasiyası (5 SQL test paketi əvvəl rollback-da keçdi), Caddyfile (404, keş; ehtiyat `Caddyfile.bak-2026-12-11`), `smoke_test.py` — HAMISI KEÇDİ (2026-12-11). Smoke test reytinq keşindəki WHERE-siz `DELETE`-i tutdu (`pg_safeupdate`), düzəldilib; smoke test admin JWT-sinə `amr: passkey` əlavə olundu
- [x] Serverə: səs paketləri `/audio/` (3 paket, 2795 fayl; 25 təsadüfi fayl HTTPS ilə sha256 yoxlandı, 2026-12-11)
- [ ] Backup: OCI bucket + lifecycle + PAR, `age-keygen`, serverdə `install.sh`, ilk bərpa sınağı
- [ ] `git rm --cached workspace.xml`, commit; repo public olanda CI-ın ilk işləməsinə bax
- [ ] Caddy səviyyəsində IP limiti (rate_limit modullu obraz və ya Cloudflare)
- [ ] APK < 60 MB: yalnız arm64 və ya ABI bölgüsü (`release_android.sh` qərarı)
- [ ] Qalan audit: R8, çökmə hesabatı, lüğətdə təsrif formaları (`يَلِدْ`, `تَتَّقُوا`), vəsl həmzəsi vahidliyi, Kitab 3–4 mövzu sıxlığı

### Blender şəkilləri (2026-12-14-də planlandı, `content/blender/PLAN.md`)

- [x] 0. Blender quraşdırmaq, `render.py` skeleti, 4 sınaq şəkli, üslub qərarı
- [ ] 1. ~~19 şəkli Blender-lə əvəz etmək~~ — render edildi, istifadəçi köhnələri üstün tutdu, geri qaytarıldı (2026-12-14). Qalan mərhələlər gözləmədədir
- [ ] 2. Məkan seriyası: ön qoşmalar, yaxın/uzaq, `هَذَا`/`ذَلِكَ` — bir səhnə, bir kamera
- [ ] 3. ~35 fel: fəaliyyətdə olan üzsüz fiqur
- [ ] 4. Qrammatika səhnələri (say/müsənna, əvəzliklər, müqayisə) + yeni «şəklə uyğun formanı seç» sualı
- [ ] 5. Bədən üzvləri ayrıca; 6. (sonra) məxrəc animasiyaları

**(2026-12-14) Blender dayandırıldı — istifadəçi köhnə üslubu (SVG) seçdi.** Yeni lüğət şəkilləri SVG ilə:

- [x] Kitab 2 felləri, 1-ci partiya: yazdı, oxudu, açdı, yedi, içdi, qayıtdı, tikdi, atdı, təvaf etdi + xəstə (10 SVG, 18 söz; `needs_audit: true`)
- [ ] İstifadəçi baxışı (`content/vocab_images/review.html`), sonra `needs_audit: false`
- [ ] Növbəti partiya: konkret fellər (daşıyır, baxır, götürdü, verdi, qoydu, qalxdı…), müqayisə dərəcəsi (daha çox/az/kiçik)

---

## 18. Axtarış sorğuları

```
Madinah Arabic Book 1 table of contents
```

```
Dr V Abdur Rahim drvaniya contact
```

```
Tanzil Quran text download
```

```
Quranic Arabic Corpus morphology download
```

```
QuranMorph corpus Birzeit
```

```
quran-align word timing releases
```

```
Azure TTS Arabic voices ar-SA
```

```
Cloudflare R2 custom domain public bucket
```

```
camel-tools diacritization disambiguator
```

```
pub.dev fsrs
```

```
Google Play Families policy requirements
```

```
App Store Kids category guidelines
```

---

## 19. Mənbələr

- [Google Play: yeni fərdi hesablar üçün test tələbləri](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Azure Speech qiymətləri](https://azure.microsoft.com/pricing/details/cognitive-services/speech-services)
- [Cloudflare R2 qiymətləri](https://developers.cloudflare.com/r2/pricing)
- [Tanzil Quran mətni (yükləmə və şərtlər)](http://tanzil.net/download)
- [Tanzil tərcümələri](http://tanzil.net/trans)
- [Tanzil tərcümələrinin istifadə şərtləri (OPUS-da sitat)](https://opus.nlpl.eu/Tanzil/corpus/version/Tanzil)
- [Quranic Arabic Corpus — FAQ](https://corpus.quran.com/faq.jsp)
- [QuranMorph (Birzeit Universiteti)](https://sina.birzeit.edu/quran)
- [quran-align](https://github.com/cpfair/quran-align)
- [Söz-söz Quran audio dataseti](https://huggingface.co/datasets/zaibihassan/Quranic-Word-By-Word-Audio-Data)
- [fsrs — Dart paketi](https://pub.dev/packages/fsrs)
- [Mədinə metodu, Kitab 1 — 23 dərs](https://www.al-dirassa.com/en/methode-medine-livre-1)
- [Mədinə kitabları: müəllifin audiosu və açarlar](https://abdurrahman.org/arabic-learning/madina-arabic)
- [Dr. V. Abdur Rahim — Madinah Arabic Reader (archive.org)](https://archive.org/details/DrV.AbdurRahim.MadinahArabicReader)
