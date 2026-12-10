# Lisany — 4-cü və 5-ci səviyyə sualları + köhnə suallara tərcümə

Lisany Mədinə kitabları (Durus al-luğa al-arabiyya) ardıcıllığı ilə ərəb dili öyrədən app-dır, izahlar
**Azərbaycan dilində**. Hər dərsin indi 3 səviyyəsi var (hər biri 15 sual). Sən bir bölmənin (2–5 dərs)
hər dərsi üçün **4-cü (Möhkəmləndirmə) və 5-ci (Ustalıq)** səviyyəni yazırsan — hər biri 15 YENİ sual —
və köhnə 1–3-cü səviyyədəki bütün `choice`/`ending` suallarına tam cümlə tərcüməsi (`tr`) əlavə edirsən.

Qovluq: `/Users/macbook/Desktop/Lisany-agentler/scratchpad/l45/`
- Giriş (yalnız oxu): `in_<bölmə>.json` — hər dərs: başlıq, `structure` (qrammatika izahı), `keyWords`,
  `examples` (ərəbcə, Azərbaycanca), `vocab`, `knownSoFar` (bu dərsə qədər keçilmiş BÜTÜN sözlər ar→az),
  `levels` 1/2/3 (mövcud suallar — üslubu onlardan götür).
- `grammar_keys.json` — `focus`-a yazıla bilən qrammatik işarələr (`ـٌ`, `الـ`, `ـِي` …).
- Çıxış (yazırsan): `out_<bölmə>.json`.
- Yoxlama: `python3 -I validate.py <bölmə>` — **XƏTA qalmayana qədər** düzəlt. Başqa fayla toxunma
  (app koduna, digər bölmələrin fayllarına yazma).

## Çıxış formatı
```json
{
  "lessons": {
    "34": {
      "level4": [ {sual}, ... 15 ədəd, id q34_46 … q34_60 ardıcıl ],
      "level5": [ {sual}, ... 15 ədəd, id q34_61 … q34_75 ardıcıl ]
    }
  },
  "tr": { "q34_01": "Tam cümlənin tərcüməsi.", ... bu dərslərin 1–3-cü səviyyəsindəki BÜTÜN choice/ending id-ləri }
}
```
Sual açarları mövcud sualların açarları ilə eynidir: `id, kind, label?, promptAr?, promptAz?, options,
answer (0-dan indeks; order-də yox), orderAnswer (yalnız order), hint, focus, pairs (yalnız match), tr`.
İd sıfırla doldurulur: dərs 3 → `q3_46`; dərs 1 → `q1_46`.

## Sual növləri (hər səviyyədə: ≥2 choice, ≥2 ending, ≥2 listen, ≥2 order, 1–2 match, qalanı istənilən, pick də ola bilər)
- **choice** — `promptAr` cümlə, boşluq `___`; `options` ərəbcə (2–4); `label` istəyə bağlı başlıq. **`tr`** — boşluğu
  DÜZGÜN cavabla doldurulmuş tam cümlənin Azərbaycanca tərcüməsi. İki boşluqlu cümlədə variant `"X ... Y"` formatındadır.
  Diqqət: choice `promptAz`-ı göstərmir — mənaya görə seçim lazımdırsa mənanı `label`-ə yaz.
- **ending** — eyni söz müxtəlif sonluqla (`الْمَسْجِدَ / الْمَسْجِدُ / الْمَسْجِدِ`), `tr` da var.
- **listen** — `promptAr` ərəbcə cümlə; `options` 3 Azərbaycanca tərcümə (biri düz, ikisi yaxın amma səhv — zaman,
  şəxs, inkar, sual/təsdiq fərqi). `tr` lazım deyil.
- **order** — `promptAz` Azərbaycanca cümlə; `options` ərəbcə kafellər (cavabın sözləri + 0–1 distraktor);
  `orderAnswer` sözlərin boşluqla birləşməsi — hər söz `options`-dakı ilə **hərfi-hərfinə eyni** (hərəkə, durğu `؟` daxil).
- **pick** — `label` (məs. «Cəmini seç», «Ərəbcəsini seç», «Gələcək formanı seç»), `promptAz` və ya `promptAr`, ərəbcə `options`.
- **match** — `pairs`: 4 cüt ərəbcə → Azərbaycanca, mənalar təkrarsız; `hint`/`focus` lazım deyil.

**Hər sualda (match xaric) `hint` MÜTLƏQDİR** — səhv edəndə göstərilən qısa (1–2 cümlə) Azərbaycanca izah: niyə bu
cavab düzdür, hansı qayda. Mövcud hint-lərin üslubunda (məs. «إِنَّ-dən sonra isim mənsub olur: اللَّهَ.»).
`focus` — sualın yoxladığı sözlər/işarələr; **yalnız** `knownSoFar` açarlarından (dəqiq eyni yazılış, tənvinli lüğət
forması, məs. `مَسْجِدٌ`) və ya `grammar_keys.json`-dan.

## Səviyyələrin çətinliyi
- **4-cü (Möhkəmləndirmə):** bu dərsin qaydası + əvvəlki dərslərin sözləri qarışıq; 3-cü səviyyədən bir az uzun cümlələr.
- **5-ci (Ustalıq):** ən çətin — daha uzun cümlələr, iki boşluqlu choice, bu dərsin qaydasını əvvəlki qaydalarla
  birləşdirən suallar, yaxın distraktorlar. Yenə də yalnız keçilmiş söz və qayda.
- Cümlələr **YENİ** olmalıdır — 1–3-cü səviyyədəki `promptAr`/`orderAnswer`-i təkrarlama, 4–5 arasında da təkrar yox.
- Yalnız `knownSoFar` sözləri və bu dərsə qədər keçilmiş qrammatika (sonrakı dərsin qaydasını işlətmə).

## Qrammatika tələləri (layihənin qeydlərindən — mütləq əməl et)
- **Ərəbcə tam hərəkəli** yaz, mövcud suallardakı yazılışla eyni (şəddə, tənvin, həmzə oturacağı).
- **order yoxlaması dəqiq sətir müqayisəsidir:** distraktor başqa *düzgün* cümlə qurmağa imkan verməsin
  (`ذَهَبَتِ الْبَنَاتُ` cavabında `ذَهَبْنَ` distraktoru `الْبَنَاتُ ذَهَبْنَ…` düzgün variantını açır; `لِي`-nin yanında `عِنْدِي` də belədir).
  Söz sırası sərbəst ola bilən cümləni (xəbəri qabağa çəkmək mümkün olan) order-ə qoyma.
- `لَيْسَ` cümləsini order-ə qoyma (isim + لَيْسَ ayrı kafel olanda): `الْبَيْتُ لَيْسَ كَبِيرًا` də düzgündür. Əvəzlikli forma (`لَسْتُ…`) və ya `لَيْسَ لِي…`.
  `إِنَّ` + ön qoşmalı xəbər (`إِنَّ فِي الْبَيْتِ رَجُلًا`) də order-də yox.
- Sual həmzəsi + الـ = `آلْ` (`آلْبَابُ جَدِيدٌ؟`), `أَالْبَابُ` yazma.
- Fel cəm fail-dən əvvəl gələndə təkdə qalır: `ذَهَبَتِ الْبَنَاتُ`, `ذَهَبْنَ الْبَنَاتُ` yox. Cəm qırıq (`الرِّجَالُ`)
  qadın feli ilə də işlənə bilər — onu «səhv» variant kimi vermə.
- choice/ending-də səhv variant **həqiqətən səhv** olmalıdır — ikinci düzgün cavab olmasın.
- listen-də səhv variant tərcümələri cümlənin mümkün mənası olmasın.
- Peyğəmbərlər haqqında uydurma fakt yazma (neçə övladı var, harada neçə il qalıb) — ümumi isim işlət (`الرَّجُلُ`).
  Elmi cəhətdən yanlış cümlə də yox («ay ulduzdan böyükdür»). Dini mövzularda hörmətli, düzgün məzmun.
- Azərbaycanca tərcümə təbii, ədəbi dildə; durğu ilə bitsin. `tr` ərəb hərfi daşımasın.

## Köhnə suallara `tr`
Bu bölmədəki dərslərin `levels` 1, 2, 3-dəki hər `choice`/`ending` sualı üçün: boşluğu `options[answer]` ilə doldur
(iki boşluqda `"X ... Y"` hissələri sırayla) və tam cümləni tərcümə et → `"tr": {"<id>": "..."}`. Köhnə sualları dəyişmə.

İş bitəndə `validate.py` OK deməlidir. Sonda qısa hesabat: neçə sual, hansı qaydaları yoxladın, şübhəli qaldığın yer varsa.
