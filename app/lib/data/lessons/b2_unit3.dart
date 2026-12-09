import '../course.dart';
import '../demo_data.dart';
import '../exercises.dart';
import '../levels/levels_b2_unit3.dart';

// Kitab 2 · Bölmə 3. Dərslər ümumi nömrə ilə saxlanır (Kitab 2 · Dərs 7 = n 30).
// Qrammatika mənbəyi: Şəkərov, qrammatika 1-2, II kitab 7–9-cu dərslər
// (s. 110–118).

// ─────────────────────────── Kitab 2 · Dərs 7 ───────────────────────────

const lesson30 = Lesson(
  n: 30,
  ar: 'كَانَ',
  az: 'كَانَ — "idi" feli (xəbər mənsub olur)',
  objectives: [
    'كَانَ ismi cümləni keçmişə aparır ("idi"): ismi MƏRFU (ـُ) qalır, xəbəri MƏNSUB (ـًا) olur',
    'Şəxslərə görə: كُنْتُ، كُنْتَ، كُنْتِ، كَانَ، كَانَتْ، كُنَّا، كُنْتُمْ، كَانُوا',
    'Fərq: إِنَّ ismi mənsub edir, كَانَ isə xəbəri mənsub edir',
  ],
  diagram: ('كَانَ الْجَوُّ', 'بَارِدًا', 'Hava soyuq idi.'),
  diagramLabels: ('كَانَ + ismi (ـُ)', 'xəbəri (ـًا)'),
  structure:
      'كَانَ ismi cümləyə girib onu keçmişə aparır: الْبَيْتُ كَبِيرٌ (ev böyükdür) → '
      'كَانَ الْبَيْتُ كَبِيرًا (ev böyük idi). Qayda لَيْسَ ilə eynidir: mübtəda MƏRFU qalır '
      '(كَانَ-ın ismi), xəbər isə MƏNSUB olur (ـًا) — yəni إِنَّ-in əksi. كَانَ keçmiş zaman '
      'feli kimi şəxsə görə dəyişir: كُنْتُ (idim)، كُنْتَ / كُنْتِ (idin)، كَانَ / كَانَتْ (idi)، '
      'كُنَّا (idik)، كُنْتُمْ (idiniz)، كَانُوا (idilər). Fel isimdən əvvəl gələndə təkdə '
      'qalır və ismin cinsinə uyğunlaşır: كَانَ الْبَيْتُ، كَانَتِ الْبِنْتُ. Xəbər kişi cəmi '
      'olanda mənsubda ـِينَ alır: كُنْتُمْ غَافِلِينَ. İsm əvəzlikdirsə, felin içində gizlidir: '
      'إِنَّهُ كَانَ غَفَّارًا — "O, bağışlayan idi".',
  keyTitle: 'كَانَ şəxslərə görə',
  keyWords: [
    ('كُنْتُ', 'idim', 'أَنَا'),
    ('كُنْتَ / كُنْتِ', 'idin', 'أَنْتَ / أَنْتِ'),
    ('كَانَ / كَانَتْ', 'idi', 'هُوَ / هِيَ'),
    ('كُنَّا', 'idik', 'نَحْنُ'),
    ('كُنْتُمْ / كَانُوا', 'idiniz / idilər', 'أَنْتُمْ / هُمْ'),
  ],
  examples: [
    Example('ex30_01', 'كَانَ الْجَوُّ بَارِدًا.', 'Hava soyuq idi.', 'm'),
    Example('ex30_02', 'كَانَ الْبَيْتُ كَبِيرًا.', 'Ev böyük idi.', 'f'),
    Example(
      'ex30_03',
      'كَانَتِ الْمَدِينَةُ جَمِيلَةً.',
      'Şəhər gözəl idi.',
      'm',
    ),
    Example('ex30_04', 'كُنْتُ مَرِيضًا.', 'Mən xəstə idim.', 'f'),
    Example(
      'ex30_05',
      'كُنْتَ فِي الْمَسْجِدِ.',
      'Sən (kişi) məsciddə idin.',
      'm',
    ),
    Example('ex30_06', 'كُنْتِ صَغِيرَةً.', 'Sən (qadın) kiçik idin.', 'f'),
    Example('ex30_07', 'كُنَّا فِي مَكَّةَ.', 'Biz Məkkədə idik.', 'm'),
    Example(
      'ex30_08',
      'كُنْتُمْ غَافِلِينَ.',
      'Siz (kişilər) qafil idiniz.',
      'f',
    ),
    Example('ex30_09', 'كَانَ أَبِي غَنِيًّا.', 'Atam zəngin idi.', 'm'),
    Example('ex30_10', 'كَانَ الْمَاءُ قَلِيلًا.', 'Su az idi.', 'f'),
  ],
  quranWord: 'كَانَ / كَانَتْ',
  quranNote:
      '78:21-də كَانَتْ qadın formasıdır (جَهَنَّمُ) və xəbəri مِرْصَادًا — tənvinli fəthə ilə '
      'MƏNSUBDUR. 71:10-da إِنَّهُ كَانَ غَفَّارًا: كَانَ-ın ismi felin içində gizlidir '
      '(O — Allah), xəbər غَفَّارًا isə yenə mənsubdur.',
  quranRefs: [QuranRef(78, 21, 'Nəbə', 2), QuranRef(71, 10, 'Nuh', 4)],
  vocab: [
    Vocab('lex:kana', 'كَانَ', 'idi, oldu', 'ك و ن', 1358),
    Vocab('lex:kanat', 'كَانَتْ', 'idi (qadın)', 'ك و ن', 40),
    Vocab('lex:kuntu', 'كُنْتُ', 'idim', 'ك و ن', 57),
    Vocab('lex:kunna', 'كُنَّا', 'idik', 'ك و ن', 83),
    Vocab(
      'lex:khabir',
      'خَبِيرٌ',
      'xəbərdar, hər şeydən xəbəri olan',
      'خ ب ر',
      45,
    ),
    Vocab('lex:khaif', 'خَائِفٌ', 'qorxan', 'خ و ف', 3),
    Vocab('lex:qawiyy', 'قَوِيٌّ', 'güclü', 'ق و ي', 12),
    Vocab(
      'lex:fasiq',
      'فَاسِقٌ',
      'fasiq, itaətsiz',
      'ف س ق',
      19,
      plural: 'فَاسِقُونَ',
    ),
  ],
  exercises: lesson30Exercises,
  level2: lesson30Level2,
  level3: lesson30Level3,
);

// ─────────────────────────── Kitab 2 · Dərs 8 ───────────────────────────

const lesson31 = Lesson(
  n: 31,
  ar: 'الْفِعْلُ الْمَاضِي',
  az: 'Keçmiş zaman felinin şəxslərdə hallanması',
  objectives: [
    'Fel kök formasına şəxs sonluğu qoşulur: ـتُ (mən)، ـتَ / ـتِ (sən)، ـنَا (biz)',
    'Cəmdə: ـتُمْ (siz, kişi)، ـتُنَّ (siz, qadın)، ـُوا (onlar, kişi)، ـْنَ (onlar, qadın)',
    'Sonluq həm də faildir — ayrıca əvəzlik lazım deyil: نَصَرْتُ = mən kömək etdim',
  ],
  diagram: ('نَصَرْ', 'ـنَا', 'نَصَرْنَا — Biz kömək etdik.'),
  diagramLabels: ('fel (kök forma)', 'şəxs sonluğu = fail'),
  structure:
      'Keçmiş zaman feli 3-cü şəxs tək kişi formasından (نَصَرَ — "kömək etdi") düzəlir və ona '
      'şəxs sonluğu qoşulur. Bu sonluqlar fail əvəzliyidir, ona görə ayrıca əvəzlik yazmaq '
      'lazım deyil: نَصَرْتُ — "mən kömək etdim". Tək: ـتُ (mən)، ـتَ (sən, kişi)، ـتِ (sən, '
      'qadın)، ـَتْ (o, qadın): نَصَرْتُ، نَصَرْتَ، نَصَرْتِ، نَصَرَتْ. Cəm: ـنَا (biz)، ـتُمْ (siz, kişi)، '
      'ـتُنَّ (siz, qadın)، ـُوا (onlar, kişi)، ـْنَ (onlar, qadın): نَصَرْنَا، نَصَرْتُمْ، نَصَرْتُنَّ، '
      'نَصَرُوا، نَصَرْنَ. ـتُ، ـتَ، ـتِ، ـنَا، ـتُمْ، ـتُنَّ، ـْنَ qoşulanda felin son hərfi sakin olur '
      '(نَصَرْـ); ـُوا-nın sonundakı əlif yazılır, amma oxunmur. Fail ayrıca isimdirsə, fel '
      'təkdə qalır: فَتَحَتِ الْبِنْتُ الْبَابَ.',
  keyTitle: 'Keçmiş zaman sonluqları',
  keyWords: [
    ('نَصَرَ / نَصَرَتْ', 'kömək etdi (kişi / qadın)', 'هُوَ / هِيَ'),
    ('نَصَرْتُ', 'kömək etdim', 'أَنَا'),
    ('نَصَرْتَ / نَصَرْتِ', 'kömək etdin (kişi / qadın)', 'أَنْتَ / أَنْتِ'),
    ('نَصَرْنَا', 'kömək etdik', 'نَحْنُ'),
    ('نَصَرْتُمْ / نَصَرُوا', 'etdiniz / etdilər (kişi)', 'أَنْتُمْ / هُمْ'),
  ],
  examples: [
    Example('ex31_01', 'نَصَرْتُ أَخِي.', 'Mən qardaşıma kömək etdim.', 'm'),
    Example(
      'ex31_02',
      'صَدَقْتَ يَا أَخِي.',
      'Sən doğru dedin, ey qardaşım.',
      'f',
    ),
    Example('ex31_03', 'فَتَحَتِ الْبِنْتُ الْبَابَ.', 'Qız qapını açdı.', 'm'),
    Example('ex31_04', 'نَزَلْنَا مِنَ الْجَبَلِ.', 'Biz dağdan endik.', 'f'),
    Example(
      'ex31_05',
      'سَمِعْتُمْ حَدِيثًا.',
      'Siz (kişilər) bir söz eşitdiniz.',
      'm',
    ),
    Example(
      'ex31_06',
      'شَكَرُوا رَبَّهُمْ.',
      'Onlar Rəbbinə şükür etdilər.',
      'f',
    ),
    Example(
      'ex31_07',
      'رَزَقَ اللَّهُ الْعَبْدَ.',
      'Allah bəndəyə ruzi verdi.',
      'm',
    ),
    Example(
      'ex31_08',
      'عَمِلْنَ فِي الْبَيْتِ.',
      'Onlar (qadınlar) evdə işlədilər.',
      'f',
    ),
    Example(
      'ex31_09',
      'صَدَقْتِ يَا أُخْتِي.',
      'Sən (qadın) doğru dedin, ey bacım.',
      'm',
    ),
    Example(
      'ex31_10',
      'فَتَحْتُنَّ الْبَابَ.',
      'Siz (qadınlar) qapını açdınız.',
      'f',
    ),
  ],
  quranWord: 'فَتَحْنَا / سَمِعْنَا',
  quranNote:
      '54:11-də فَفَتَحْنَا — فَتَحَ + ـنَا: "Biz açdıq"; fel sakinləşib, ـنَا fail kimi qoşulub. '
      '21:60-da قَالُوا — ـُوا sonluğu ("onlar dedilər"; sondakı əlif oxunmur) və سَمِعْنَا — '
      '"eşitdik" (yenə ـنَا).',
  quranRefs: [QuranRef(54, 11, 'Qəmər', 0), QuranRef(21, 60, 'Ənbiya', 1)],
  vocab: [
    Vocab('lex:nasara', 'نَصَرَ', 'kömək etdi, yardım etdi', 'ن ص ر', 40),
    Vocab('lex:sadaqa', 'صَدَقَ', 'doğru dedi', 'ص د ق', 25),
    Vocab('lex:razaqa', 'رَزَقَ', 'ruzi verdi', 'ر ز ق', 69),
    Vocab('lex:qatala', 'قَتَلَ', 'öldürdü', 'ق ت ل', 36),
    Vocab('lex:shakara', 'شَكَرَ', 'şükür etdi', 'ش ك ر', 12),
    Vocab('lex:abada', 'عَبَدَ', 'ibadət etdi, qulluq etdi', 'ع ب د', 32),
    Vocab('lex:dhakara', 'ذَكَرَ', 'zikr etdi, xatırladı', 'ذ ك ر', 127),
    Vocab('lex:amila', 'عَمِلَ', 'etdi, işlədi', 'ع م ل', 52),
  ],
  exercises: lesson31Exercises,
  level2: lesson31Level2,
  level3: lesson31Level3,
);

// ─────────────────────────── Kitab 2 · Dərs 9 ───────────────────────────

const lesson32 = Lesson(
  n: 32,
  ar: 'نُونُ الْوِقَايَةِ',
  az: 'Qoruyucu nun — fel + ـنِي ("məni")',
  objectives: [
    'Felə "məni" əlavə olunanda arada qoruyucu nun gəlir: خَلَقَنِي (məni yaratdı)',
    'Nun felin sonunu kəsrədən qoruyur — fel kəsrə qəbul etmir: يُحِبُّنِي',
    'إِنَّنِي، لَيْتَنِي، مِنِّي، عَنِّي — eyni səbəbdən nun alır',
  ],
  diagram: ('خَلَقَ', 'ـنِي', 'خَلَقَنِي — O, məni yaratdı.'),
  diagramLabels: ('fel', 'qoruyucu nun + ـي'),
  structure:
      '"Mən" bitişən əvəzliyi (ـِي) özündən əvvəlki hərfin kəsrəli olmasını tələb edir. Kəsrə '
      'isə isimlərə xasdır, fellər kəsrə ilə bitə bilməz. Ona görə fellə ـِي arasına ـنـ '
      'hərfi qoyulur — bu, qoruyucu nun (نُونُ الْوِقَايَةِ) adlanır: o, kəsrəni öz üzərinə '
      'götürüb felin sonunu qoruyur. Beləliklə ـِي → ـنِي olur: خَلَقَ → خَلَقَنِي، هَدَى → '
      'هَدَانِي، يُحِبُّ → يُحِبُّنِي، أَطْعَمَتْ → أَطْعَمَتْنِي. Eyni qayda إِنَّ və لَيْتَ üçün də '
      'keçərlidir: إِنَّنِي، لَيْتَنِي (إِنِّي də işlənir). مِنْ və عَنْ-də nun ikiqat olur: مِنِّي، '
      'عَنِّي. İsimlərdə və لِي، بِي kimi sözlərdə nun lazım deyil: كِتَابِي، لِي.',
  keyTitle: 'Qoruyucu nun',
  keyWords: [
    ('خَلَقَنِي', 'məni yaratdı', 'keçmiş + ـنِي'),
    ('يُحِبُّنِي', 'məni sevir', 'indiki + ـنِي'),
    ('إِنَّنِي', 'həqiqətən, mən', 'إِنَّ + نِي'),
    ('مِنِّي', 'məndən', 'مِنْ + نِّي'),
    ('عَنِّي', 'məndən, haqqımda', 'عَنْ + نِّي'),
  ],
  examples: [
    Example('ex32_01', 'خَلَقَنِي اللَّهُ.', 'Allah məni yaratdı.', 'm'),
    Example(
      'ex32_02',
      'هَدَانِي رَبِّي.',
      'Rəbbim məni doğru yola yönəltdi.',
      'f',
    ),
    Example('ex32_03', 'يُحِبُّنِي أَبِي.', 'Atam məni sevir.', 'm'),
    Example(
      'ex32_04',
      'عَلَّمَنِي أَخِي كَلِمَةً.',
      'Qardaşım mənə bir söz öyrətdi.',
      'f',
    ),
    Example(
      'ex32_05',
      'أَرْسَلَنِي أَبِي إِلَى السُّوقِ.',
      'Atam məni bazara göndərdi.',
      'm',
    ),
    Example('ex32_06', 'أَطْعَمَتْنِي أُمِّي.', 'Anam məni yedizdirdi.', 'f'),
    Example('ex32_07', 'إِنَّنِي مُسْلِمٌ.', 'Həqiqətən, mən müsəlmanam.', 'm'),
    Example(
      'ex32_08',
      'لَيْتَنِي كُنْتُ صَالِحًا.',
      'Kaş mən saleh olaydım.',
      'f',
    ),
    Example('ex32_09', 'أَنْتَ قَرِيبٌ مِنِّي.', 'Sən mənə yaxınsan.', 'm'),
    Example('ex32_10', 'أَنْتَ بَعِيدٌ عَنِّي.', 'Sən məndən uzaqsan.', 'f'),
  ],
  quranWord: 'خَلَقَنِي / إِنَّنِي',
  quranNote:
      '26:78-də خَلَقَنِى — خَلَقَ + نِي: qoruyucu nun fellə "mən" arasındadır. Ayənin sonundakı '
      'يَهْدِينِ-də ـي yazılmayıb, amma nun qalıb. 20:46-da إِنَّنِى — إِنَّ + نِي: "həqiqətən, '
      'Mən" (Allah Musaya və Haruna deyir).',
  quranRefs: [QuranRef(26, 78, 'Şuəra', 1), QuranRef(20, 46, 'Taha', 3)],
  vocab: [
    Vocab('lex:rahima', 'رَحِمَ', 'rəhm etdi', 'ر ح م', 7),
    Vocab('lex:akhraja', 'أَخْرَجَ', 'çıxartdı', 'خ ر ج', 37),
    Vocab('lex:ata', 'أَعْطَى', 'verdi', 'ع ط و', 3),
    Vocab('lex:allama', 'عَلَّمَ', 'öyrətdi', 'ع ل م', 60),
    Vocab('lex:arsala', 'أَرْسَلَ', 'göndərdi', 'ر س ل', 81),
    Vocab('lex:najja', 'نَجَّى', 'xilas etdi, qurtardı', 'ن ج و', 14),
    Vocab('lex:atama', 'أَطْعَمَ', 'yedizdirdi', 'ط ع م', 6),
    Vocab('lex:anha', 'عَنْ', 'dan/dən, haqqında', '—', 430),
  ],
  exercises: lesson32Exercises,
  level2: lesson32Level2,
  level3: lesson32Level3,
);

const lesson30Exercises = <Ex>[
  Ex(
    'q30_01',
    ExKind.choice,
    label: 'كَانَ-ın xəbəri',
    promptAr: 'كَانَ الْبَيْتُ ___.',
    options: ['كَبِيرًا', 'كَبِيرٌ'],
    answer: 0,
    hint: 'كَانَ-ın xəbəri mənsubdur — كَبِيرًا.',
    focus: ['كَانَ', 'بَيْتٌ', 'كَبِيرٌ', 'ـًا'],
  ),
  Ex(
    'q30_02',
    ExKind.ending,
    promptAr: 'كَانَ الْجَوُّ ___',
    options: ['بَارِدًا', 'بَارِدٌ', 'بَارِدٍ'],
    answer: 0,
    hint: 'Xəbər mənsubdur — tənvinli fəthə: بَارِدًا.',
    focus: ['كَانَ', 'ـًا'],
  ),
  Ex(
    'q30_03',
    ExKind.listen,
    promptAr: 'كَانَ الْجَوُّ بَارِدًا.',
    options: ['Hava soyuq idi.', 'Hava soyuqdur.', 'Hava isti idi.'],
    answer: 0,
    focus: ['كَانَ'],
  ),
  Ex(
    'q30_04',
    ExKind.order,
    promptAz: 'Mən xəstə idim.',
    options: ['كُنْتُ', 'مَرِيضًا', 'مَرِيضٌ'],
    orderAnswer: 'كُنْتُ مَرِيضًا',
    hint: 'كُنْتُ — "idim"; xəbər mənsubdur: مَرِيضًا.',
    focus: ['كُنْتُ', 'مَرِيضٌ', 'ـًا'],
  ),
  Ex(
    'q30_05',
    ExKind.match,
    pairs: {
      'كَانَ': 'idi',
      'كُنْتُ': 'idim',
      'كُنَّا': 'idik',
      'كَانَتْ': 'idi (qadın)',
    },
  ),
  Ex(
    'q30_06',
    ExKind.choice,
    label: '"Mən qafil idim" — 1-ci şəxs',
    promptAr: '___ غَافِلًا.',
    options: ['كُنْتُ', 'كَانَ'],
    answer: 0,
    hint: 'أَنَا üçün كُنْتُ işlənir; كَانَ — o (kişi) idi.',
    focus: ['كُنْتُ', 'غَافِلٌ'],
  ),
  Ex(
    'q30_07',
    ExKind.ending,
    promptAr: 'كَانَتِ الْمَدِينَةُ ___',
    options: ['جَمِيلَةً', 'جَمِيلَةٌ', 'جَمِيلَةٍ'],
    answer: 0,
    hint: 'Xəbər mənsubdur: جَمِيلَةً (ة üzərində tənvinli fəthə).',
    focus: ['كَانَتْ', 'مَدِينَةٌ', 'جَمِيلٌ', 'ـًا'],
  ),
  Ex(
    'q30_08',
    ExKind.listen,
    promptAr: 'كُنْتُ مَرِيضًا.',
    options: ['Mən xəstə idim.', 'Mən xəstəyəm.', 'Sən xəstə idin.'],
    answer: 0,
    focus: ['كُنْتُ', 'مَرِيضٌ'],
  ),
  Ex(
    'q30_09',
    ExKind.choice,
    label: 'Qadın ismi — fel uyğunlaşır',
    promptAr: '___ الْبِنْتُ صَغِيرَةً.',
    options: ['كَانَتِ', 'كَانَ'],
    answer: 0,
    hint: 'Fail qız olduğu üçün fel də qadın formasındadır: كَانَتِ.',
    focus: ['كَانَتْ', 'بِنْتٌ', 'صَغِيرٌ'],
  ),
  Ex(
    'q30_10',
    ExKind.order,
    promptAz: 'Biz Məkkədə idik.',
    options: ['كُنَّا', 'فِي', 'مَكَّةَ', 'مَكَّةُ'],
    orderAnswer: 'كُنَّا فِي مَكَّةَ',
    hint: 'فِي-dən sonra məcrur: مَكَّةَ (qeyri-münsərif — fəthə).',
    focus: ['كُنَّا', 'فِي', 'مَكَّةُ'],
  ),
  Ex(
    'q30_11',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'idik',
    options: ['كُنَّا', 'كُنْتُ', 'كَانَ'],
    answer: 0,
    hint: 'نَحْنُ üçün كُنَّا.',
    focus: ['كُنَّا'],
  ),
  Ex(
    'q30_12',
    ExKind.ending,
    promptAr: 'كُنْتُ ___',
    options: ['غَافِلًا', 'غَافِلٌ', 'غَافِلٍ'],
    answer: 0,
    hint: 'Xəbər mənsubdur: غَافِلًا.',
    focus: ['كُنْتُ', 'غَافِلٌ', 'ـًا'],
  ),
  Ex(
    'q30_13',
    ExKind.listen,
    promptAr: 'كَانَ أَبِي غَنِيًّا.',
    options: ['Atam zəngin idi.', 'Atam zəngindir.', 'Atam kasıb idi.'],
    answer: 0,
    focus: ['كَانَ', 'أَبٌ', 'غَنِيٌّ'],
  ),
  Ex(
    'q30_14',
    ExKind.choice,
    label: 'كَانَ-ın xəbəri',
    promptAr: 'كَانَتِ الْبِنْتُ ___.',
    options: ['صَغِيرَةً', 'صَغِيرَةٌ'],
    answer: 0,
    hint: 'Xəbər mənsub olur — صَغِيرَةً.',
    focus: ['كَانَتْ', 'بِنْتٌ', 'صَغِيرٌ', 'ـًا'],
  ),
  Ex(
    'q30_15',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'sən (kişi) idin',
    options: ['كُنْتَ', 'كُنْتِ', 'كُنْتُ'],
    answer: 0,
    hint: 'Kişiyə müraciətdə sonluq fəthəlidir: كُنْتَ. Qadına — كُنْتِ.',
    focus: ['كَانَ', 'أَنْتَ'],
  ),
];

const lesson31Exercises = <Ex>[
  Ex(
    'q31_01',
    ExKind.choice,
    label: '"Mən kömək etdim" — 1-ci şəxs',
    promptAr: '___ أَخِي.',
    options: ['نَصَرْتُ', 'نَصَرْتَ'],
    answer: 0,
    hint: 'Mən üçün sonluq ـتُ (damma): نَصَرْتُ. Sən üçün ـتَ.',
    focus: ['نَصَرَ', 'أَخٌ'],
  ),
  Ex(
    'q31_02',
    ExKind.ending,
    promptAr: 'نَحْنُ ___',
    options: ['نَصَرْنَا', 'نَصَرْتُ', 'نَصَرْتُمْ'],
    answer: 0,
    hint: 'نَحْنُ üçün sonluq ـنَا: نَصَرْنَا.',
    focus: ['نَصَرَ', 'نَحْنُ'],
  ),
  Ex(
    'q31_03',
    ExKind.listen,
    promptAr: 'نَصَرْتُ أَخِي.',
    options: [
      'Mən qardaşıma kömək etdim.',
      'Sən qardaşıma kömək etdin.',
      'Mən qardaşıma kömək edirəm.',
    ],
    answer: 0,
    focus: ['نَصَرَ', 'أَخٌ'],
  ),
  Ex(
    'q31_04',
    ExKind.order,
    promptAz: 'Mən qapını açdım.',
    options: ['فَتَحْتُ', 'الْبَابَ', 'الْبَابُ'],
    orderAnswer: 'فَتَحْتُ الْبَابَ',
    hint: 'Fəal-dan sonra obyekt mənsub olur — الْبَابَ.',
    focus: ['فَتَحَ', 'بَابٌ'],
  ),
  Ex(
    'q31_05',
    ExKind.match,
    pairs: {
      'نَصَرَ': 'kömək etdi',
      'صَدَقَ': 'doğru dedi',
      'فَتَحَ': 'açdı',
      'نَزَلَ': 'endi',
    },
  ),
  Ex(
    'q31_06',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'sən (qadın) doğru dedin',
    options: ['صَدَقْتِ', 'صَدَقْتَ', 'صَدَقَتْ'],
    answer: 0,
    hint: 'Qadına müraciətdə sonluq kəsrəlidir: ـتِ.',
    focus: ['صَدَقَ', 'أَنْتِ'],
  ),
  Ex(
    'q31_07',
    ExKind.choice,
    label: 'Qadın faili — fel uyğunlaşır',
    promptAr: '___ الْبِنْتُ الْبَابَ.',
    options: ['فَتَحَتِ', 'فَتَحَ'],
    answer: 0,
    hint: 'Fail qızdırsa, fel qadın formasını alır: فَتَحَتْ.',
    focus: ['فَتَحَ', 'بِنْتٌ', 'بَابٌ'],
  ),
  Ex(
    'q31_08',
    ExKind.ending,
    promptAr: 'أَنْتُمْ ___',
    options: ['سَمِعْتُمْ', 'سَمِعْتُ', 'سَمِعْنَا'],
    answer: 0,
    hint: 'أَنْتُمْ üçün sonluq ـتُمْ.',
    focus: ['سَمِعَ', 'أَنْتُمْ'],
  ),
  Ex(
    'q31_09',
    ExKind.listen,
    promptAr: 'نَزَلْنَا مِنَ الْجَبَلِ.',
    options: [
      'Biz dağdan endik.',
      'Onlar dağdan endilər.',
      'Mən dağdan endim.',
    ],
    answer: 0,
    focus: ['نَزَلَ', 'جَبَلٌ', 'مِنْ'],
  ),
  Ex(
    'q31_10',
    ExKind.choice,
    label: 'Əvəzliyə uyğun fel',
    promptAr: 'هُمْ ___ رَبَّهُمْ.',
    options: ['شَكَرُوا', 'شَكَرْتُمْ'],
    answer: 0,
    hint: 'هُمْ (onlar, kişi) üçün sonluq ـُوا: شَكَرُوا.',
    focus: ['شَكَرَ', 'هُمْ', 'رَبٌّ'],
  ),
  Ex(
    'q31_11',
    ExKind.ending,
    promptAr: 'أَنَا ___',
    options: ['عَمِلْتُ', 'عَمِلْتَ', 'عَمِلْنَا'],
    answer: 0,
    hint: 'أَنَا üçün sonluq ـتُ.',
    focus: ['عَمِلَ', 'أَنَا'],
  ),
  Ex(
    'q31_12',
    ExKind.listen,
    promptAr: 'سَمِعْتُمْ حَدِيثًا.',
    options: [
      'Siz bir söz eşitdiniz.',
      'Biz bir söz eşitdik.',
      'Onlar bir söz eşitdilər.',
    ],
    answer: 0,
    focus: ['سَمِعَ', 'حَدِيثٌ'],
  ),
  Ex(
    'q31_13',
    ExKind.order,
    promptAz: 'Biz dağdan endik.',
    options: ['نَزَلْنَا', 'مِنَ', 'الْجَبَلِ', 'الْجَبَلُ'],
    orderAnswer: 'نَزَلْنَا مِنَ الْجَبَلِ',
    hint: 'مِنْ-dan sonra məcrur: الْجَبَلِ.',
    focus: ['نَزَلَ', 'جَبَلٌ', 'مِنْ'],
  ),
  Ex(
    'q31_14',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'onlar (kişi) kömək etdilər',
    options: ['نَصَرُوا', 'نَصَرْتُمْ', 'نَصَرْنَ'],
    answer: 0,
    hint: 'Kişi cəmi (onlar): ـُوا.',
    focus: ['نَصَرَ', 'هُمْ'],
  ),
  Ex(
    'q31_15',
    ExKind.match,
    pairs: {
      'رَزَقَ': 'ruzi verdi',
      'شَكَرَ': 'şükür etdi',
      'سَمِعَ': 'eşitdi',
      'عَمِلَ': 'etdi, işlədi',
    },
  ),
];

const lesson32Exercises = <Ex>[
  Ex(
    'q32_01',
    ExKind.choice,
    label: '"Allah məni yaratdı" — fel + "məni"',
    promptAr: '___ اللَّهُ.',
    options: ['خَلَقَنِي', 'خَلَقِي'],
    answer: 0,
    hint: 'Fel kəsrə qəbul etmir — arada ـنـ əlavə olunur: خَلَقَ + نِي.',
    focus: ['خَلَقَ', 'ـِي'],
  ),
  Ex(
    'q32_02',
    ExKind.ending,
    label: '"Məni sevir"',
    promptAr: 'أَبِي ___',
    options: ['يُحِبُّنِي', 'يُحِبِّي', 'يُحِبُّي'],
    answer: 0,
    hint: 'يُحِبُّ + نِي = يُحِبُّنِي.',
    focus: ['يُحِبُّ', 'أَبٌ', 'ـِي'],
  ),
  Ex(
    'q32_03',
    ExKind.listen,
    promptAr: 'خَلَقَنِي اللَّهُ.',
    options: [
      'Allah məni yaratdı.',
      'Allah bizi yaratdı.',
      'Allah səni yaratdı.',
    ],
    answer: 0,
    focus: ['خَلَقَ', 'ـِي'],
  ),
  Ex(
    'q32_04',
    ExKind.order,
    promptAz: 'Həqiqətən, mən müsəlmanam.',
    options: ['إِنَّنِي', 'مُسْلِمٌ', 'مُسْلِمًا'],
    orderAnswer: 'إِنَّنِي مُسْلِمٌ',
    hint: 'إِنَّ + نِي = إِنَّنِي; xəbər mərfu qalır.',
    focus: ['إِنَّ', 'مُسْلِمٌ', 'ـِي'],
  ),
  Ex(
    'q32_05',
    ExKind.match,
    pairs: {
      'خَلَقَ': 'yaratdı',
      'هَدَى': 'doğru yola yönəltdi',
      'عَلَّمَ': 'öyrətdi',
      'أَرْسَلَ': 'göndərdi',
    },
  ),
  Ex(
    'q32_06',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'məni sevir',
    options: ['يُحِبُّنِي', 'يُحِبُّنَا', 'يُحِبُّهُ'],
    answer: 0,
    hint: 'Fel + ـنِي: يُحِبُّنِي.',
    focus: ['يُحِبُّ', 'ـِي'],
  ),
  Ex(
    'q32_07',
    ExKind.choice,
    label: '"Məni göndərdi"',
    promptAr: '___ أَبِي إِلَى السُّوقِ.',
    options: ['أَرْسَلَنِي', 'أَرْسَلِي'],
    answer: 0,
    hint: 'Fel + qoruyucu nun + ـي: أَرْسَلَنِي.',
    focus: ['أَرْسَلَ', 'أَبٌ', 'سُوقٌ'],
  ),
  Ex(
    'q32_08',
    ExKind.ending,
    label: '"Məni öyrətdi"',
    promptAr: 'أَخِي ___',
    options: ['عَلَّمَنِي', 'عَلَّمِي', 'عَلَّمَنِّي'],
    answer: 0,
    hint: 'عَلَّمَ + نِي = عَلَّمَنِي.',
    focus: ['عَلَّمَ', 'أَخٌ', 'ـِي'],
  ),
  Ex(
    'q32_09',
    ExKind.listen,
    promptAr: 'يُحِبُّنِي أَبِي.',
    options: ['Atam məni sevir.', 'Mən atamı sevirəm.', 'Atam səni sevir.'],
    answer: 0,
    focus: ['يُحِبُّ', 'أَبٌ'],
  ),
  Ex(
    'q32_10',
    ExKind.choice,
    label: '"Həqiqətən, mən"',
    promptAr: '___ مُسْلِمٌ.',
    options: ['إِنَّنِي', 'إِنَّنَا'],
    answer: 0,
    hint: 'إِنَّ + نِي = إِنَّنِي (إِنِّي də olur).',
    focus: ['إِنَّ', 'مُسْلِمٌ', 'ـِي'],
  ),
  Ex(
    'q32_11',
    ExKind.listen,
    promptAr: 'هَدَانِي رَبِّي.',
    options: [
      'Rəbbim məni doğru yola yönəltdi.',
      'Rəbbim bizi doğru yola yönəltdi.',
      'Rəbbim onu doğru yola yönəltdi.',
    ],
    answer: 0,
    focus: ['هَدَى', 'رَبٌّ'],
  ),
  Ex(
    'q32_12',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'məndən',
    options: ['مِنِّي', 'مِنْهُ', 'مِنَّا'],
    answer: 0,
    hint: 'مِنْ + نِّي = مِنِّي.',
    focus: ['مِنْ', 'ـِي'],
  ),
  Ex(
    'q32_13',
    ExKind.order,
    promptAz: 'Sən məndən uzaqsan.',
    options: ['أَنْتَ', 'بَعِيدٌ', 'عَنِّي', 'عَنْكَ'],
    orderAnswer: 'أَنْتَ بَعِيدٌ عَنِّي',
    hint: 'عَنْ + نِّي = عَنِّي.',
    focus: ['عَنْ', 'بَعِيدٌ', 'ـِي'],
  ),
  Ex(
    'q32_14',
    ExKind.choice,
    label: '"Kaş mən…"',
    promptAr: '___ كُنْتُ صَالِحًا.',
    options: ['لَيْتَنِي', 'لَيْتَنَا'],
    answer: 0,
    hint: 'لَيْتَ + نِي = لَيْتَنِي.',
    focus: ['لَيْتَ', 'كَانَ', 'صَالِحٌ'],
  ),
  Ex(
    'q32_15',
    ExKind.ending,
    label: '"Həqiqətən, mən"',
    promptAr: 'إِنَّ___',
    options: ['نِي', 'نَا', 'كَ'],
    answer: 0,
    hint: 'إِنَّ + نِي = إِنَّنِي.',
    focus: ['إِنَّ', 'ـِي'],
  ),
];
