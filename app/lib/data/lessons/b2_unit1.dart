import '../course.dart';
import '../demo_data.dart';
import '../exercises.dart';
import '../levels/levels_b2_unit1.dart';

// Kitab 2 · Bölmə 1. Dərslər ümumi nömrə ilə saxlanır (Kitab 2 · Dərs 1 = n 24,
// bax: book1Lessons). Qrammatika mənbəyi: Şəkərov, qrammatika 1-2, II kitab
// 1–3-cü dərslər (s. 73–90).

// ─────────────────────────── Kitab 2 · Dərs 1 ───────────────────────────

const lesson24 = Lesson(
  n: 24,
  ar: 'إِنَّ وَأَخَوَاتُهَا',
  az: 'إِنَّ və bacıları — mübtəda mənsub olur',
  objectives: [
    'إِنَّ ismi cümləyə girəndə mübtədanı MƏNSUB (ـَ) edir, xəbər MƏRFU (ـٌ) qalır',
    'Bacıları: لَعَلَّ (bəlkə), لَكِنَّ (lakin), كَأَنَّ (sanki), لَيْتَ (kaş ki)',
    'Əvəzliklə: إِنَّهُ، إِنَّهَا، إِنَّكَ، إِنِّي، إِنَّا',
  ],
  diagram: ('إِنَّ الْبَيْتَ', 'كَبِيرٌ', 'Həqiqətən, ev böyükdür.'),
  diagramLabels: ('إِنَّ + ismi (ـَ)', 'xəbəri (ـٌ)'),
  structure:
      'Kitab 2 "nəvasix" — ismi cümlənin hallarını dəyişən sözlərlə başlayır. '
      'إِنَّ (həqiqətən, şübhəsiz) cümləni gücləndirir və qaydası belədir: mübtəda MƏNSUB '
      'olur (ـَ / ـًا) və إِنَّ-nin ismi adlanır, xəbər isə MƏRFU qalır (ـٌ): '
      'الْبَيْتُ كَبِيرٌ → إِنَّ الْبَيْتَ كَبِيرٌ. Bacıları da eyni təsiri göstərir, yalnız məna '
      'dəyişir: لَعَلَّ (bəlkə), لَكِنَّ (lakin — cümlənin ortasında), كَأَنَّ (sanki), لَيْتَ (kaş ki). '
      'Mübtəda əvəzlikdirsə, ona bitişən forma qoşulur: إِنَّهُ، إِنَّهَا، إِنَّكَ، إِنِّي، إِنَّا. '
      'Xəbər ön qoşmalı söz olub önə keçəndə də isim mənsubdur: إِنَّ فِي الْبَيْتِ رَجُلًا.',
  keyTitle: 'إِنَّ və bacıları',
  keyWords: [
    ('إِنَّ', 'həqiqətən', 'təkid'),
    ('لَعَلَّ', 'bəlkə, ola bilsin', 'ümid, ehtimal'),
    ('لَكِنَّ', 'lakin, amma', 'cümlənin ortasında'),
    ('كَأَنَّ', 'sanki, elə bil', 'bənzətmə'),
    ('لَيْتَ', 'kaş ki', 'arzu'),
  ],
  examples: [
    Example(
      'ex24_01',
      'إِنَّ اللَّهَ غَفُورٌ.',
      'Həqiqətən, Allah bağışlayandır.',
      'm',
    ),
    Example(
      'ex24_02',
      'إِنَّ الدِّينَ يُسْرٌ.',
      'Həqiqətən, din asanlıqdır.',
      'f',
    ),
    Example(
      'ex24_03',
      'إِنَّ الْبَيْتَ كَبِيرٌ.',
      'Həqiqətən, ev böyükdür.',
      'm',
    ),
    Example(
      'ex24_04',
      'إِنَّ بَعْدَ الْعُسْرِ يُسْرًا.',
      'Həqiqətən, çətinlikdən sonra asanlıq var.',
      'f',
    ),
    Example(
      'ex24_05',
      'لَعَلَّ أَخِي فِي الْمَسْجِدِ.',
      'Bəlkə qardaşım məsciddədir.',
      'm',
    ),
    Example(
      'ex24_06',
      'الْبَيْتُ قَدِيمٌ، لَكِنَّهُ جَمِيلٌ.',
      'Ev köhnədir, lakin gözəldir.',
      'f',
    ),
    Example('ex24_07', 'كَأَنَّهُ أَخِي.', 'Sanki o, mənim qardaşımdır.', 'm'),
    Example(
      'ex24_08',
      'لَيْتَ الْمَدِينَةَ قَرِيبَةٌ.',
      'Kaş şəhər yaxın olaydı.',
      'f',
    ),
    Example('ex24_09', 'إِنِّي مُسْلِمٌ.', 'Həqiqətən, mən müsəlmanam.', 'm'),
    Example(
      'ex24_10',
      'إِنَّهَا امْرَأَةٌ صَالِحَةٌ.',
      'Həqiqətən, o, saleh qadındır.',
      'f',
    ),
  ],
  quranWord: 'إِنَّ',
  quranNote:
      '94:6-da xəbər (مَعَ ٱلْعُسْرِ) önə keçib, ona görə إِنَّ-nin ismi sonda gəlir və '
      'mənsubdur: يُسْرًا (tənvinli fəthə). 103:2-də isə ism birbaşa إِنَّ-dən sonradır: '
      'ٱلْإِنسَٰنَ — fəthə ilə. لَفِى-dəki لَ xəbəri bir az da gücləndirir.',
  quranRefs: [QuranRef(94, 6, 'İnşirah', 0), QuranRef(103, 2, 'Əsr', 0)],
  vocab: [
    Vocab('lex:inna', 'إِنَّ', 'həqiqətən, şübhəsiz', '—', 1664),
    Vocab('lex:laalla', 'لَعَلَّ', 'bəlkə, ola bilsin', '—', 108),
    Vocab('lex:lakinna', 'لَكِنَّ', 'lakin, amma', '—', 67),
    Vocab('lex:kaanna', 'كَأَنَّ', 'sanki, elə bil', '—', 29),
    Vocab('lex:layta', 'لَيْتَ', 'kaş ki', '—', 14),
    Vocab('lex:ghafur', 'غَفُورٌ', 'bağışlayan', 'غ ف ر', 91),
    Vocab('lex:usr', 'عُسْرٌ', 'çətinlik', 'ع س ر', 7),
    Vocab('lex:yusr', 'يُسْرٌ', 'asanlıq', 'ي س ر', 16),
  ],
  exercises: lesson24Exercises,
  level2: lesson24Level2,
  level3: lesson24Level3,
);

const lesson24Exercises = <Ex>[
  Ex(
    'q24_01',
    ExKind.choice,
    label: 'إِنَّ-dən sonra isim',
    promptAr: 'إِنَّ ___ كَبِيرٌ.',
    options: ['الْبَيْتَ', 'الْبَيْتُ'],
    answer: 0,
    hint: 'إِنَّ mübtədanı mənsub edir — الْبَيْتَ (fəthə).',
    focus: ['إِنَّ', 'بَيْتٌ', 'ـَ'],
  ),
  Ex(
    'q24_02',
    ExKind.ending,
    promptAr: 'إِنَّ الْمَسْجِدَ ___',
    options: ['قَرِيبٌ', 'قَرِيبًا', 'قَرِيبٍ'],
    answer: 0,
    hint: 'إِنَّ-nin xəbəri mərfu qalır — قَرِيبٌ.',
    focus: ['إِنَّ', 'قَرِيبٌ', 'ـٌ'],
  ),
  Ex(
    'q24_03',
    ExKind.listen,
    promptAr: 'إِنَّ اللَّهَ غَفُورٌ.',
    options: [
      'Həqiqətən, Allah bağışlayandır.',
      'Həqiqətən, Allah biləndir.',
      'Allah böyükdür.',
    ],
    answer: 0,
    focus: ['إِنَّ', 'غَفُورٌ'],
  ),
  Ex(
    'q24_04',
    ExKind.order,
    promptAz: 'Həqiqətən, ev böyükdür.',
    options: ['كَبِيرٌ', 'الْبَيْتَ', 'إِنَّ', 'الْبَيْتُ'],
    orderAnswer: 'إِنَّ الْبَيْتَ كَبِيرٌ',
    focus: ['إِنَّ', 'بَيْتٌ', 'كَبِيرٌ'],
  ),
  Ex(
    'q24_05',
    ExKind.match,
    pairs: {
      'إِنَّ': 'həqiqətən',
      'لَعَلَّ': 'bəlkə, ola bilsin',
      'لَكِنَّ': 'lakin, amma',
      'لَيْتَ': 'kaş ki',
    },
  ),
  Ex(
    'q24_06',
    ExKind.choice,
    label: '"Bəlkə" mənasında ədat',
    promptAr: '___ أَخِي فِي الْمَسْجِدِ.',
    options: ['لَعَلَّ', 'لَيْتَ'],
    answer: 0,
    hint: 'لَعَلَّ — bəlkə, ola bilsin (ehtimal). لَيْتَ — kaş ki (arzu).',
    focus: ['لَعَلَّ', 'أَخٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q24_07',
    ExKind.ending,
    promptAr: 'لَيْتَ الْمَدِينَةَ ___',
    options: ['قَرِيبَةٌ', 'قَرِيبَةً', 'قَرِيبَةٍ'],
    answer: 0,
    hint: 'لَيْتَ-in xəbəri də mərfudur — قَرِيبَةٌ.',
    focus: ['لَيْتَ', 'مَدِينَةٌ', 'قَرِيبٌ'],
  ),
  Ex(
    'q24_08',
    ExKind.listen,
    promptAr: 'الْبَيْتُ قَدِيمٌ، لَكِنَّهُ جَمِيلٌ.',
    options: [
      'Ev köhnədir, lakin gözəldir.',
      'Ev yenidir, lakin kiçikdir.',
      'Sanki ev gözəldir.',
    ],
    answer: 0,
    focus: ['لَكِنَّ', 'قَدِيمٌ', 'جَمِيلٌ'],
  ),
  Ex(
    'q24_09',
    ExKind.choice,
    label: 'Əvəzlikli forma',
    promptAr: '___ رَجُلٌ صَالِحٌ.',
    options: ['إِنَّهُ', 'إِنَّهَا'],
    answer: 0,
    hint: 'Kişi haqqında: هُوَ → إِنَّهُ. Qadın haqqında: هِيَ → إِنَّهَا.',
    focus: ['إِنَّ', 'ـهُ', 'صَالِحٌ'],
  ),
  Ex(
    'q24_10',
    ExKind.order,
    promptAz: 'Həqiqətən, mən müsəlmanam.',
    options: ['مُسْلِمٌ', 'إِنِّي', 'إِنَّا'],
    orderAnswer: 'إِنِّي مُسْلِمٌ',
    hint: 'إِنَّ + أَنَا = إِنِّي; إِنَّا — "həqiqətən, biz".',
    focus: ['إِنَّ', 'ـِي', 'مُسْلِمٌ'],
  ),
  Ex(
    'q24_11',
    ExKind.ending,
    promptAr: 'إِنَّ الدِّينَ ___',
    options: ['يُسْرٌ', 'يُسْرًا', 'يُسْرٍ'],
    answer: 0,
    hint: 'Xəbər mərfudur — يُسْرٌ.',
    focus: ['إِنَّ', 'دِينٌ', 'يُسْرٌ'],
  ),
  Ex(
    'q24_12',
    ExKind.listen,
    promptAr: 'كَأَنَّهُ أَخِي.',
    options: [
      'Sanki o, mənim qardaşımdır.',
      'Kaş o, mənim qardaşım olaydı.',
      'Bəlkə o, mənim qardaşımdır.',
    ],
    answer: 0,
    focus: ['كَأَنَّ', 'أَخٌ'],
  ),
  Ex(
    'q24_13',
    ExKind.choice,
    label: 'Xəbər önə keçib',
    promptAr: 'إِنَّ بَعْدَ الْعُسْرِ ___.',
    options: ['يُسْرًا', 'يُسْرٌ'],
    answer: 0,
    hint: 'بَعْدَ الْعُسْرِ xəbərdir və önə keçib; إِنَّ-nin ismi sonda gəlsə də mənsubdur — يُسْرًا.',
    focus: ['إِنَّ', 'عُسْرٌ', 'يُسْرٌ', 'ـًا'],
  ),
  Ex(
    'q24_14',
    ExKind.listen,
    promptAr: 'إِنَّهَا امْرَأَةٌ صَالِحَةٌ.',
    options: [
      'Həqiqətən, o, saleh qadındır.',
      'Həqiqətən, o, saleh kişidir.',
      'Kaş o, saleh qadın olaydı.',
    ],
    answer: 0,
    focus: ['إِنَّ', 'ـهَا', 'امْرَأَةٌ'],
  ),
  Ex(
    'q24_15',
    ExKind.match,
    pairs: {
      'كَأَنَّ': 'sanki, elə bil',
      'غَفُورٌ': 'bağışlayan',
      'عُسْرٌ': 'çətinlik',
      'يُسْرٌ': 'asanlıq',
    },
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 2 ───────────────────────────

const lesson25 = Lesson(
  n: 25,
  ar: 'لَيْسَ',
  az: 'İnkar feli لَيْسَ — xəbər mənsub olur',
  objectives: [
    'لَيْسَ (deyil): ismi MƏRFU qalır, xəbəri MƏNSUB (ـًا) olur',
    'Xəbərə بِـ qoşulanda xəbər məcrurdur: لَيْسَ بِكَاذِبٍ',
    'Şəxslərə görə: لَسْتُ، لَسْتَ، لَسْتِ، لَيْسَتْ، لَسْنَا، لَسْتُمْ، لَيْسُوا',
  ],
  diagram: ('لَيْسَ الْبَيْتُ', 'كَبِيرًا', 'Ev böyük deyil.'),
  diagramLabels: ('لَيْسَ + ismi (ـُ)', 'xəbəri (ـًا)'),
  structure:
      'لَيْسَ — "deyil" mənasında inkar felidir və إِنَّ-nin əksinə işləyir: mübtəda MƏRFU '
      'qalır (لَيْسَ-in ismi), xəbər isə MƏNSUB olur (لَيْسَ-in xəbəri, ـًا): '
      'الْبَيْتُ كَبِيرٌ → لَيْسَ الْبَيْتُ كَبِيرًا. Xəbərə بِـ da qoşula bilər — onda xəbər '
      'məcrurdur, məna eynidir: لَيْسَ الرَّجُلُ بِكَاذِبٍ. لَيْسَ yalnız bu formada işlənən '
      'feldir, amma keçmiş zaman feli kimi şəxsə görə dəyişir: لَسْتُ (deyiləm), لَسْتَ / لَسْتِ '
      '(deyilsən), لَيْسَتْ (o, qadın — deyil), لَسْنَا (deyilik), لَسْتُمْ (deyilsiniz), لَيْسُوا '
      '(deyillər). لَيْسَ لِي… — "mənim … yoxdur": burada isim mərfu qalır: لَيْسَ لِي أَخٌ.',
  keyTitle: 'لَيْسَ şəxslərə görə',
  keyWords: [
    ('لَسْتُ', 'deyiləm', 'أَنَا'),
    ('لَسْتَ / لَسْتِ', 'deyilsən', 'أَنْتَ / أَنْتِ'),
    ('لَيْسَ / لَيْسَتْ', 'deyil', 'هُوَ / هِيَ'),
    ('لَسْنَا', 'deyilik', 'نَحْنُ'),
    ('لَسْتُمْ / لَيْسُوا', 'deyilsiniz / deyillər', 'أَنْتُمْ / هُمْ'),
  ],
  examples: [
    Example('ex25_01', 'لَيْسَ الْبَيْتُ كَبِيرًا.', 'Ev böyük deyil.', 'm'),
    Example('ex25_02', 'لَيْسَ أَبِي مَرِيضًا.', 'Atam xəstə deyil.', 'f'),
    Example('ex25_03', 'لَسْتُ غَافِلًا.', 'Mən qafil deyiləm.', 'm'),
    Example(
      'ex25_04',
      'أَأَنْتَ مِنْ مِصْرَ؟ لَا، لَسْتُ مِنْ مِصْرَ.',
      'Sən Misirdənsən? Xeyr, Misirdən deyiləm.',
      'f',
    ),
    Example(
      'ex25_05',
      'لَيْسَتِ السَّاعَةُ جَدِيدَةً.',
      'Saat yeni deyil.',
      'm',
    ),
    Example('ex25_06', 'لَيْسَ لِي أَخٌ.', 'Mənim qardaşım yoxdur.', 'f'),
    Example('ex25_07', 'لَسْنَا فِي الْبَيْتِ.', 'Biz evdə deyilik.', 'm'),
    Example(
      'ex25_08',
      'لَيْسُوا فِي الْمَسْجِدِ.',
      'Onlar məsciddə deyillər.',
      'f',
    ),
    Example(
      'ex25_09',
      'لَيْسَ الرَّجُلُ بِكَاذِبٍ.',
      'Kişi yalançı deyil.',
      'm',
    ),
    Example(
      'ex25_10',
      'إِنَّهُ صَادِقٌ، لَيْسَ كَاذِبًا.',
      'O, həqiqətən doğru danışandır, yalançı deyil.',
      'f',
    ),
  ],
  quranWord: 'لَسْتَ / أَلَيْسَ',
  quranNote:
      '88:22-də لَّسْتَ ("sən deyilsən") 2-ci şəxs formasıdır, xəbəri بِـ ilə gəlib: '
      'بِمُصَيْطِرٍ. 95:8-də أَ sual ədatı لَيْسَ-ə bitişib: أَلَيْسَ — "məgər … deyilmi?"; '
      'xəbər yenə بِـ ilədir: بِأَحْكَمِ — bu, növbəti dərsin أَفْعَلُ formasıdır (ən hikmətli).',
  quranRefs: [QuranRef(88, 22, 'Ğaşiyə', 0), QuranRef(95, 8, 'Tin', 0)],
  vocab: [
    Vocab('lex:laysa', 'لَيْسَ', 'deyil', '—', 69),
    Vocab('lex:lastu', 'لَسْتُ', 'deyiləm', '—', 2),
    Vocab('lex:marid', 'مَرِيضٌ', 'xəstə', 'م ر ض', 11, plural: 'مَرْضَى'),
    Vocab(
      'lex:sadiq',
      'صَادِقٌ',
      'doğru danışan, sadiq',
      'ص د ق',
      59,
      plural: 'صَادِقُونَ',
    ),
    Vocab(
      'lex:kadhib',
      'كَاذِبٌ',
      'yalançı',
      'ك ذ ب',
      30,
      plural: 'كَاذِبُونَ',
    ),
    Vocab('lex:zalim', 'ظَالِمٌ', 'zalım', 'ظ ل م', 131, plural: 'ظَالِمُونَ'),
    Vocab(
      'lex:ghafil',
      'غَافِلٌ',
      'qafil, xəbərsiz',
      'غ ف ل',
      27,
      plural: 'غَافِلُونَ',
    ),
    Vocab(
      'lex:jahil',
      'جَاهِلٌ',
      'cahil, bilməyən',
      'ج ه ل',
      10,
      plural: 'جَاهِلُونَ',
    ),
  ],
  exercises: lesson25Exercises,
  level2: lesson25Level2,
  level3: lesson25Level3,
);

const lesson25Exercises = <Ex>[
  Ex(
    'q25_01',
    ExKind.choice,
    label: 'لَيْسَ-in xəbəri',
    promptAr: 'لَيْسَ الْبَيْتُ ___.',
    options: ['كَبِيرًا', 'كَبِيرٌ'],
    answer: 0,
    hint: 'لَيْسَ-in xəbəri mənsubdur — كَبِيرًا.',
    focus: ['لَيْسَ', 'كَبِيرٌ', 'ـًا'],
  ),
  Ex(
    'q25_02',
    ExKind.ending,
    promptAr: 'لَيْسَ الْمَسْجِدُ ___',
    options: ['بَعِيدًا', 'بَعِيدٌ', 'بَعِيدٍ'],
    answer: 0,
    hint: 'Xəbər mənsubdur — بَعِيدًا.',
    focus: ['لَيْسَ', 'مَسْجِدٌ', 'بَعِيدٌ', 'ـًا'],
  ),
  Ex(
    'q25_03',
    ExKind.listen,
    promptAr: 'لَيْسَ أَبِي مَرِيضًا.',
    options: ['Atam xəstə deyil.', 'Atam xəstədir.', 'Qardaşım xəstə deyil.'],
    answer: 0,
    focus: ['لَيْسَ', 'أَبٌ', 'مَرِيضٌ'],
  ),
  Ex(
    'q25_04',
    ExKind.order,
    promptAz: 'Mən qafil deyiləm.',
    options: ['غَافِلًا', 'لَسْتُ', 'غَافِلٌ', 'لَيْسَ'],
    orderAnswer: 'لَسْتُ غَافِلًا',
    hint: 'أَنَا ilə — لَسْتُ; xəbər mənsub: غَافِلًا.',
    focus: ['لَسْتُ', 'غَافِلٌ'],
  ),
  Ex(
    'q25_05',
    ExKind.match,
    pairs: {
      'لَيْسَ': 'deyil',
      'مَرِيضٌ': 'xəstə',
      'صَادِقٌ': 'doğru danışan',
      'كَاذِبٌ': 'yalançı',
    },
  ),
  Ex(
    'q25_06',
    ExKind.choice,
    label: 'Şəxsə uyğun forma',
    promptAr: 'أَنَا ___ غَافِلًا.',
    options: ['لَسْتُ', 'لَيْسَ'],
    answer: 0,
    hint: 'أَنَا ilə — لَسْتُ (deyiləm).',
    focus: ['لَسْتُ', 'أَنَا'],
  ),
  Ex(
    'q25_07',
    ExKind.ending,
    promptAr: 'لَيْسَتِ السَّاعَةُ ___',
    options: ['جَدِيدَةً', 'جَدِيدَةٌ', 'جَدِيدًا'],
    answer: 0,
    hint: 'Xəbər mənsubdur və qadın cinsindədir — جَدِيدَةً.',
    focus: ['لَيْسَ', 'سَاعَةٌ', 'جَدِيدٌ'],
  ),
  Ex(
    'q25_08',
    ExKind.listen,
    promptAr: 'لَيْسَ لِي أَخٌ.',
    options: [
      'Mənim qardaşım yoxdur.',
      'Mənim qardaşım var.',
      'Mən qardaş deyiləm.',
    ],
    answer: 0,
    focus: ['لَيْسَ', 'لِـ', 'أَخٌ'],
  ),
  Ex(
    'q25_09',
    ExKind.choice,
    label: 'بِـ ilə xəbər',
    promptAr: 'لَيْسَ الرَّجُلُ ___.',
    options: ['بِكَاذِبٍ', 'بِكَاذِبٌ'],
    answer: 0,
    hint: 'بِـ-dən sonra xəbər məcrurdur — بِكَاذِبٍ.',
    focus: ['لَيْسَ', 'بِـ', 'كَاذِبٌ', 'ـٍ'],
  ),
  Ex(
    'q25_10',
    ExKind.order,
    promptAz: 'Onlar məsciddə deyillər.',
    options: ['فِي', 'لَيْسُوا', 'الْمَسْجِدِ', 'لَسْنَا'],
    orderAnswer: 'لَيْسُوا فِي الْمَسْجِدِ',
    hint: 'هُمْ ilə — لَيْسُوا; نَحْنُ ilə — لَسْنَا.',
    focus: ['لَيْسَ', 'هُمْ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q25_11',
    ExKind.ending,
    promptAr: 'إِنَّهُ صَادِقٌ، لَيْسَ ___',
    options: ['كَاذِبًا', 'كَاذِبٌ', 'كَاذِبٍ'],
    answer: 0,
    hint: 'إِنَّ-nin xəbəri mərfu (صَادِقٌ), لَيْسَ-in xəbəri mənsubdur — كَاذِبًا.',
    focus: ['لَيْسَ', 'صَادِقٌ', 'كَاذِبٌ'],
  ),
  Ex(
    'q25_12',
    ExKind.listen,
    promptAr: 'لَسْنَا فِي الْبَيْتِ.',
    options: ['Biz evdə deyilik.', 'Onlar evdə deyillər.', 'Biz evdəyik.'],
    answer: 0,
    focus: ['لَيْسَ', 'نَحْنُ', 'بَيْتٌ'],
  ),
  Ex(
    'q25_13',
    ExKind.choice,
    label: 'Şəxsə uyğun forma',
    promptAr: 'نَحْنُ ___ فِي السُّوقِ.',
    options: ['لَسْنَا', 'لَيْسُوا'],
    answer: 0,
    hint: 'نَحْنُ ilə — لَسْنَا (deyilik).',
    focus: ['لَيْسَ', 'نَحْنُ', 'سُوقٌ'],
  ),
  Ex(
    'q25_14',
    ExKind.listen,
    promptAr: 'أَأَنْتَ مِنْ مِصْرَ؟ لَا، لَسْتُ مِنْ مِصْرَ.',
    options: [
      'Sən Misirdənsən? Xeyr, Misirdən deyiləm.',
      'Sən Məkkədənsən? Bəli, Məkkədənəm.',
      'O, Misirdəndir? Xeyr, o, Misirdən deyil.',
    ],
    answer: 0,
    focus: ['لَسْتُ', 'مِصْرُ'],
  ),
  Ex(
    'q25_15',
    ExKind.match,
    pairs: {
      'لَسْتُ': 'deyiləm',
      'ظَالِمٌ': 'zalım',
      'غَافِلٌ': 'qafil, xəbərsiz',
      'جَاهِلٌ': 'cahil, bilməyən',
    },
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 3 ───────────────────────────

const lesson26 = Lesson(
  n: 26,
  ar: 'اسْمُ التَّفْضِيلِ',
  az: 'Müqayisə və üstünlük dərəcəsi — أَفْعَلُ',
  objectives: [
    'Sifəti أَفْعَلُ qəlibinə salmaq: كَبِيرٌ → أَكْبَرُ (daha böyük)',
    'Müqayisə: أَفْعَلُ + مِنْ — cins və saya görə dəyişmir',
    'Üstünlük (ən …): izafə ilə — أَكْبَرُ بَيْتٍ، أَكْبَرُ الْبُيُوتِ',
  ],
  diagram: ('الْجَبَلُ أَكْبَرُ', 'مِنَ الْبَيْتِ', 'Dağ evdən böyükdür.'),
  diagramLabels: ('mübtəda + أَفْعَلُ', 'مِنْ + müqayisə olunan'),
  structure:
      'Müqayisə üçün üç kök hərfli sifət أَفْعَلُ qəlibinə salınır: كَبِيرٌ → أَكْبَرُ (daha '
      'böyük), صَغِيرٌ → أَصْغَرُ, قَرِيبٌ → أَقْرَبُ, كَثِيرٌ → أَكْثَرُ. Ardınca مِنْ (-dan/-dən) '
      'gəlir; الـ-dan əvvəl مِنْ → مِنَ olur. Müqayisədə أَفْعَلُ cinsə və saya görə DƏYİŞMİR: '
      'الْمَدِينَةُ أَكْبَرُ مِنَ الْقَرْيَةِ. أَفْعَلُ qeyri-münsərifdir — tənvin almır. Üstünlük '
      'dərəcəsi (ən …) izafə ilə qurulur: أَكْبَرُ بَيْتٍ (ən böyük ev), أَكْبَرُ الْبُيُوتِ '
      '(evlərin ən böyüyü). İkinci və üçüncü kök eynidirsə birləşir: قَلِيلٌ → أَقَلُّ; '
      'son kök و/ي olanda ى ilə bitir: أَعْلَى (daha uca). مِنْ bəzən gizli qalır: اللَّهُ أَعْلَمُ.',
  keyTitle: 'Sifət və أَفْعَلُ',
  keyWords: [
    ('أَكْبَرُ', 'daha böyük', 'كَبِيرٌ-dən'),
    ('أَصْغَرُ', 'daha kiçik', 'صَغِيرٌ-dən'),
    ('أَقَلُّ', 'daha az', 'قَلِيلٌ — ل birləşir'),
    ('أَعْلَى', 'daha uca', 'sonu ى ilə'),
    ('أَكْبَرُ بَيْتٍ', 'ən böyük ev', 'izafə = üstünlük'),
  ],
  examples: [
    Example(
      'ex26_01',
      'الْجَبَلُ أَكْبَرُ مِنَ الْبَيْتِ.',
      'Dağ evdən böyükdür.',
      'm',
    ),
    Example(
      'ex26_02',
      'الْقَمَرُ أَصْغَرُ مِنَ الشَّمْسِ.',
      'Ay günəşdən kiçikdir.',
      'f',
    ),
    Example(
      'ex26_03',
      'الْمَسْجِدُ أَقْرَبُ مِنَ السُّوقِ.',
      'Məscid bazardan daha yaxındır.',
      'm',
    ),
    Example(
      'ex26_04',
      'الْمَدِينَةُ أَكْبَرُ مِنَ الْقَرْيَةِ.',
      'Şəhər kənddən böyükdür.',
      'f',
    ),
    Example(
      'ex26_05',
      'مَالُهُ أَكْثَرُ مِنْ مَالِي.',
      'Onun malı mənim malımdan çoxdur.',
      'm',
    ),
    Example(
      'ex26_06',
      'طَعَامِي أَقَلُّ مِنْ طَعَامِكَ.',
      'Mənim yeməyim sənin yeməyindən azdır.',
      'f',
    ),
    Example(
      'ex26_07',
      'الْجَبَلُ أَعْلَى مِنَ الشَّجَرَةِ.',
      'Dağ ağacdan ucadır.',
      'm',
    ),
    Example('ex26_08', 'اللَّهُ أَعْلَمُ.', 'Allah daha yaxşı bilir.', 'f'),
    Example(
      'ex26_09',
      'هَذَا أَكْبَرُ بَيْتٍ فِي الْقَرْيَةِ.',
      'Bu, kənddəki ən böyük evdir.',
      'm',
    ),
    Example(
      'ex26_10',
      'الْقُرْآنُ أَعْظَمُ الْكُتُبِ.',
      'Quran kitabların ən əzəmətlisidir.',
      'f',
    ),
  ],
  quranWord: 'أَقْرَبُ / وَأَبْقَىٰٓ',
  quranNote:
      '50:16-da tam müqayisə var: أَقْرَبُ … مِنْ — "…-dan daha yaxın". 87:17-də مِنْ '
      'gizlidir: وَأَبْقَىٰٓ — "və daha qalıcıdır" (son kök ي olduğu üçün ى ilə bitir). '
      'Ondan əvvəlki خَيْرٌ da burada müqayisə mənasındadır: "daha xeyirli".',
  quranRefs: [QuranRef(50, 16, 'Qaf', 9), QuranRef(87, 17, 'Əla', 2)],
  vocab: [
    Vocab('lex:asghar', 'أَصْغَرُ', 'daha kiçik', 'ص غ ر', 2),
    Vocab('lex:aqrab', 'أَقْرَبُ', 'daha yaxın', 'ق ر ب', 12),
    Vocab('lex:akthar', 'أَكْثَرُ', 'daha çox', 'ك ث ر', 80),
    Vocab('lex:aqall', 'أَقَلُّ', 'daha az', 'ق ل ل', 3),
    Vocab('lex:aala', 'أَعْلَى', 'daha uca, ən uca', 'ع ل و', 8),
    Vocab('lex:alam', 'أَعْلَمُ', 'daha yaxşı bilən', 'ع ل م', 66),
    Vocab('lex:azam', 'أَعْظَمُ', 'daha əzəmətli', 'ع ظ م', 3),
    Vocab('lex:ahabb', 'أَحَبُّ', 'daha sevimli', 'ح ب ب', 4),
  ],
  exercises: lesson26Exercises,
  level2: lesson26Level2,
  level3: lesson26Level3,
);

const lesson26Exercises = <Ex>[
  Ex(
    'q26_01',
    ExKind.choice,
    label: 'Müqayisə forması',
    promptAr: 'الْجَبَلُ ___ مِنَ الْبَيْتِ.',
    options: ['أَكْبَرُ', 'كَبِيرٌ'],
    answer: 0,
    hint: 'Müqayisədə أَفْعَلُ forması + مِنْ: أَكْبَرُ مِنَ…',
    focus: ['أَكْبَرُ', 'جَبَلٌ', 'مِنْ'],
  ),
  Ex(
    'q26_02',
    ExKind.ending,
    promptAr: 'الْقَمَرُ أَصْغَرُ مِنَ ___',
    options: ['الشَّمْسِ', 'الشَّمْسُ', 'الشَّمْسَ'],
    answer: 0,
    hint: 'مِنْ ön qoşmasından sonra isim məcrurdur — الشَّمْسِ.',
    focus: ['أَصْغَرُ', 'قَمَرٌ', 'شَمْسٌ', 'ـِ'],
  ),
  Ex(
    'q26_03',
    ExKind.listen,
    promptAr: 'الْمَسْجِدُ أَقْرَبُ مِنَ السُّوقِ.',
    options: [
      'Məscid bazardan daha yaxındır.',
      'Bazar məsciddən daha yaxındır.',
      'Məscid bazardan uzaqdır.',
    ],
    answer: 0,
    focus: ['أَقْرَبُ', 'مَسْجِدٌ', 'سُوقٌ'],
  ),
  Ex(
    'q26_04',
    ExKind.order,
    promptAz: 'Dağ evdən böyükdür.',
    options: ['مِنَ', 'الْبَيْتِ', 'أَكْبَرُ', 'الْجَبَلُ', 'كَبِيرٌ'],
    orderAnswer: 'الْجَبَلُ أَكْبَرُ مِنَ الْبَيْتِ',
    focus: ['أَكْبَرُ', 'جَبَلٌ', 'بَيْتٌ'],
  ),
  Ex(
    'q26_05',
    ExKind.match,
    pairs: {
      'أَصْغَرُ': 'daha kiçik',
      'أَقْرَبُ': 'daha yaxın',
      'أَكْثَرُ': 'daha çox',
      'أَقَلُّ': 'daha az',
    },
  ),
  Ex(
    'q26_06',
    ExKind.choice,
    label: 'Qadın cinsi ilə',
    promptAr: 'الْمَدِينَةُ ___ مِنَ الْقَرْيَةِ.',
    options: ['أَكْبَرُ', 'أَكْبَرَةُ'],
    answer: 0,
    hint: 'Müqayisədə أَفْعَلُ cinsə görə dəyişmir — الْمَدِينَةُ أَكْبَرُ.',
    focus: ['أَكْبَرُ', 'مَدِينَةٌ', 'قَرْيَةٌ'],
  ),
  Ex(
    'q26_07',
    ExKind.ending,
    promptAr: 'الشَّمْسُ أَكْبَرُ مِنَ ___',
    options: ['الْقَمَرِ', 'الْقَمَرُ', 'الْقَمَرَ'],
    answer: 0,
    hint: 'مِنَ-dən sonra məcrur — الْقَمَرِ.',
    focus: ['أَكْبَرُ', 'شَمْسٌ', 'قَمَرٌ', 'ـِ'],
  ),
  Ex(
    'q26_08',
    ExKind.listen,
    promptAr: 'اللَّهُ أَعْلَمُ.',
    options: [
      'Allah daha yaxşı bilir.',
      'Allah böyükdür.',
      'Allah bağışlayandır.',
    ],
    answer: 0,
    focus: ['أَعْلَمُ'],
  ),
  Ex(
    'q26_09',
    ExKind.choice,
    label: 'Ən … (üstünlük)',
    promptAr: 'هَذَا ___ بَيْتٍ فِي الْقَرْيَةِ.',
    options: ['أَكْبَرُ', 'الْأَكْبَرُ'],
    answer: 0,
    hint: 'Üstünlük: أَفْعَلُ + qeyri-müəyyən isim (izafə) — أَكْبَرُ بَيْتٍ "ən böyük ev". Müzaf الـ almır.',
    focus: ['أَكْبَرُ', 'بَيْتٌ', 'قَرْيَةٌ'],
  ),
  Ex(
    'q26_10',
    ExKind.order,
    promptAz: 'Ay günəşdən kiçikdir.',
    options: ['الشَّمْسِ', 'مِنَ', 'أَصْغَرُ', 'الْقَمَرُ', 'صَغِيرٌ'],
    orderAnswer: 'الْقَمَرُ أَصْغَرُ مِنَ الشَّمْسِ',
    focus: ['أَصْغَرُ', 'قَمَرٌ', 'شَمْسٌ'],
  ),
  Ex(
    'q26_11',
    ExKind.ending,
    promptAr: 'الْجَبَلُ أَعْلَى مِنَ ___',
    options: ['الشَّجَرَةِ', 'الشَّجَرَةُ', 'الشَّجَرَةَ'],
    answer: 0,
    hint: 'مِنَ-dən sonra məcrur — الشَّجَرَةِ.',
    focus: ['أَعْلَى', 'جَبَلٌ', 'شَجَرَةٌ'],
  ),
  Ex(
    'q26_12',
    ExKind.listen,
    promptAr: 'طَعَامِي أَقَلُّ مِنْ طَعَامِكَ.',
    options: [
      'Mənim yeməyim sənin yeməyindən azdır.',
      'Sənin yeməyin mənim yeməyimdən azdır.',
      'Mənim yeməyim çoxdur.',
    ],
    answer: 0,
    focus: ['أَقَلُّ', 'طَعَامٌ', 'ـِي', 'ـكَ'],
  ),
  Ex(
    'q26_13',
    ExKind.choice,
    label: 'Qoşa hərfli kök',
    promptAr: 'مَالِي ___ مِنْ مَالِكَ.',
    options: ['أَقَلُّ', 'أَقْلَلُ'],
    answer: 0,
    hint: 'قَلِيلٌ-da ل iki dəfədir — birləşib şəddə olur: أَقَلُّ.',
    focus: ['أَقَلُّ', 'قَلِيلٌ', 'مَالٌ'],
  ),
  Ex(
    'q26_14',
    ExKind.listen,
    promptAr: 'الْقُرْآنُ أَعْظَمُ الْكُتُبِ.',
    options: [
      'Quran kitabların ən əzəmətlisidir.',
      'Quran böyük kitabdır.',
      'Bu, kitabların ən yenisidir.',
    ],
    answer: 0,
    focus: ['أَعْظَمُ', 'كِتَابٌ'],
  ),
  Ex(
    'q26_15',
    ExKind.match,
    pairs: {
      'أَعْلَى': 'daha uca',
      'أَعْلَمُ': 'daha yaxşı bilən',
      'أَعْظَمُ': 'daha əzəmətli',
      'أَحَبُّ': 'daha sevimli',
    },
  ),
];
