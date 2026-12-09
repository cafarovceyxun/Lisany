import '../course.dart';
import '../demo_data.dart';
import '../exercises.dart';
import '../levels/levels_b2_unit7.dart';

// Kitab 2 · Bölmə 7. Dərslər ümumi nömrə ilə saxlanır (Kitab 2 · Dərs 21 = n 44).
// Qrammatika mənbəyi: Şəkərov, qrammatika 1-2, II kitab 21–23-cü dərslər
// (s. 169–177).

// ─────────────────────────── Kitab 2 · Dərs 21 ───────────────────────────

const lesson44 = Lesson(
  n: 44,
  ar: 'لَمْ وَلَمَّا',
  az: 'لَمْ və لَمَّا — muzarini cəzm edib keçmişi inkar edir',
  objectives: [
    'لَمْ + muzari CƏZM (ـْ) = keçmişdə inkar: لَمْ يَذْهَبْ — getmədi',
    'لَمَّا + muzari cəzm = "hələ … məyib": لَمَّا يَخْرُجْ — hələ çıxmayıb',
    'Cəm və 2-ci şəxs qadın formalarında ن düşür: لَمْ يَذْهَبُوا، لَمْ تَذْهَبِي',
  ],
  diagram: ('لَمْ', 'يَذْهَبْ', 'Getmədi.'),
  diagramLabels: ('cəzm ədatı', 'muzari (ـْ)'),
  structure:
      'لَمْ və لَمَّا muzari felinin əvvəlinə gəlir və onu CƏZM edir — felin sonu sükun alır. '
      'Məna isə keçmiş zamana aiddir: لَمْ يَذْهَبْ = مَا ذَهَبَ ("getmədi"). Cəm formalarda və '
      '2-ci şəxs qadında cəzmin əlaməti ن-in düşməsidir: يَذْهَبُونَ → لَمْ يَذْهَبُوا, '
      'تَذْهَبِينَ → لَمْ تَذْهَبِي. لَمَّا da eyni qaydada işləyir, amma "hələ … məyib" '
      'deməkdir — yəni inkar indiyə qədərdir, sonra baş verə bilər: لَمَّا يَخْرُجْ. لَمَّا-dan '
      'sonra fel məlumdursa, buraxıla bilər: أَذَهَبَ أَبُوكَ؟ لَمَّا ("Hələ yox"); لَمْ-dən sonra '
      'isə fel mütləq olmalıdır. Sükunlu sonluqdan sonra الـ gələndə sükun kəsrəyə dəyişir: '
      'لَمْ يَفْتَحِ الرَّجُلُ الْبَابَ.',
  keyTitle: 'لَمْ və لَمَّا',
  keyWords: [
    ('لَمْ + يَفْعَلْ', '… madı / -mədi', 'cəzm: sonu sükun'),
    ('لَمْ يَذْهَبُوا', 'getmədilər', 'ن düşür'),
    ('لَمْ تَذْهَبِي', 'getmədin (qadın)', 'ن düşür'),
    ('لَمَّا + يَفْعَلْ', 'hələ … məyib', 'gözlənti qalır'),
    ('أَذَهَبَ؟ لَمَّا.', 'getdimi? hələ yox', 'fel buraxıla bilər'),
  ],
  examples: [
    Example('ex44_01', 'لَمْ يَذْهَبْ أَخِي.', 'Qardaşım getmədi.', 'm'),
    Example(
      'ex44_02',
      'لَمْ تَدْخُلِ الْبِنْتُ الْغُرْفَةَ.',
      'Qız otağa girmədi.',
      'f',
    ),
    Example(
      'ex44_03',
      'لَمْ يَفْتَحِ الرَّجُلُ الْبَابَ.',
      'Kişi qapını açmadı.',
      'm',
    ),
    Example(
      'ex44_04',
      'لَمْ يَذْهَبُوا إِلَى السُّوقِ.',
      'Onlar bazara getmədilər.',
      'f',
    ),
    Example(
      'ex44_05',
      'لَمَّا يَخْرُجِ الرَّجُلُ مِنَ الْبَيْتِ.',
      'Kişi hələ evdən çıxmayıb.',
      'm',
    ),
    Example(
      'ex44_06',
      'أَذَهَبَ أَبُوكَ؟ لَمَّا.',
      'Atan getdimi? Hələ yox.',
      'f',
    ),
    Example('ex44_07', 'لَمْ نَسْمَعْ شَيْئًا.', 'Biz heç nə eşitmədik.', 'm'),
    Example('ex44_08', 'لَمْ أَعْلَمْ ذَلِكَ.', 'Mən onu bilmədim.', 'f'),
    Example(
      'ex44_09',
      'لَمْ تَدْخُلِي الْبَيْتَ.',
      'Sən (qadın) evə girmədin.',
      'm',
    ),
    Example(
      'ex44_10',
      'لَمَّا يَدْخُلِ الْمُؤْمِنُ الْمَسْجِدَ.',
      'Mömin hələ məscidə girməyib.',
      'f',
    ),
  ],
  quranWord: 'لَمْ / لَمَّا',
  quranNote:
      '112:3-də لَمْ iki dəfə cəzmli fel gətirir: لَمْ يَلِدْ (sonu sükun) — "doğmayıb"; '
      'ikincisində məchul fel يُولَدْ də cəzmlidir. 38:8-də لَمَّا يَذُوقُوا — "hələ '
      'dadmayıblar": ن düşüb, deməli sonra dadacaqlar. Yəni لَمَّا inkarı indiyə qədər '
      'edir, gələcəyi açıq qoyur.',
  quranRefs: [QuranRef(112, 3, 'İxlas', 0), QuranRef(38, 8, 'Sad', 12)],
  vocab: [
    Vocab('lex:lamma', 'لَمَّا', 'hələ … məyib', '—', 219),
    Vocab('lex:yalid', 'يَلِدْ', 'doğur (لَمْ يَلِدْ — doğmayıb)', 'و ل د', 4),
    Vocab('lex:yakun', 'يَكُنْ', 'olur (لَمْ يَكُنْ — olmadı)', 'ك و ن', 32),
    Vocab('lex:yajid', 'يَجِدْ', 'tapır (لَمْ يَجِدْ — tapmadı)', 'و ج د', 27),
    Vocab(
      'lex:yadhuqu',
      'يَذُوقُوا',
      'dadırlar (لَمْ يَذُوقُوا — dadmadılar)',
      'ذ و ق',
      3,
    ),
    Vocab(
      'lex:yadkhul_jazm',
      'يَدْخُلْ',
      'daxil olur (لَمْ يَدْخُلْ — girmədi)',
      'د خ ل',
      22,
    ),
    Vocab(
      'lex:yalam_jazm',
      'يَعْلَمْ',
      'bilir (لَمْ يَعْلَمْ — bilmədi)',
      'ع ل م',
      119,
    ),
    Vocab(
      'lex:yarham_jazm',
      'يَرْحَمْ',
      'rəhm edir (لَمْ يَرْحَمْ — rəhm etmədi)',
      'ر ح م',
      5,
    ),
  ],
  exercises: lesson44Exercises,
  level2: lesson44Level2,
  level3: lesson44Level3,
);

const lesson44Exercises = <Ex>[
  Ex(
    'q44_01',
    ExKind.choice,
    label: 'لَمْ-dən sonra muzari',
    promptAr: 'لَمْ ___ أَخِي.',
    options: ['يَذْهَبْ', 'يَذْهَبُ'],
    answer: 0,
    hint: 'لَمْ muzarini cəzm edir: يَذْهَبُ → لَمْ يَذْهَبْ (sonu sükun).',
    focus: ['لَمْ', 'ذَهَبَ', 'أَخٌ'],
  ),
  Ex(
    'q44_02',
    ExKind.ending,
    promptAr: 'الْوَلَدُ لَمْ ___',
    options: ['يَدْخُلْ', 'يَدْخُلُ', 'يَدْخُلَ'],
    answer: 0,
    hint: 'لَمْ-dən sonra muzari sükunla bitir — يَدْخُلْ.',
    focus: ['لَمْ', 'يَدْخُلْ', 'وَلَدٌ'],
  ),
  Ex(
    'q44_03',
    ExKind.listen,
    promptAr: 'لَمْ يَذْهَبْ أَخِي.',
    options: ['Qardaşım getmədi.', 'Qardaşım gedir.', 'Qardaşım getdi.'],
    answer: 0,
    focus: ['لَمْ', 'ذَهَبَ', 'أَخٌ'],
  ),
  Ex(
    'q44_04',
    ExKind.order,
    promptAz: 'Qardaşım getmədi.',
    options: ['أَخِي', 'يَذْهَبْ', 'لَمْ', 'يَذْهَبُ'],
    orderAnswer: 'لَمْ يَذْهَبْ أَخِي',
    focus: ['لَمْ', 'ذَهَبَ', 'أَخٌ'],
  ),
  Ex(
    'q44_05',
    ExKind.match,
    pairs: {
      'لَمْ': 'yox, -madı/-mədi',
      'لَمَّا': 'hələ … məyib',
      'يَلِدْ': 'doğur',
      'يَجِدْ': 'tapır',
    },
  ),
  Ex(
    'q44_06',
    ExKind.choice,
    label: '"Hələ … məyib" mənasında',
    promptAr: '___ يَخْرُجْ أَبِي.',
    options: ['لَمَّا', 'لَمْ'],
    answer: 0,
    hint: 'لَمَّا — "hələ … məyib" (sonra ola bilər). لَمْ — sadəcə "… madı".',
    focus: ['لَمَّا', 'خَرَجَ', 'أَبٌ'],
  ),
  Ex(
    'q44_07',
    ExKind.ending,
    promptAr: 'الرَّجُلُ لَمْ ___',
    options: ['يَعْلَمْ', 'يَعْلَمُ', 'يَعْلَمَ'],
    answer: 0,
    hint: 'لَمْ-dən sonra — يَعْلَمْ (cəzm).',
    focus: ['لَمْ', 'يَعْلَمْ', 'رَجُلٌ'],
  ),
  Ex(
    'q44_08',
    ExKind.listen,
    promptAr: 'لَمَّا يَخْرُجِ الرَّجُلُ مِنَ الْبَيْتِ.',
    options: [
      'Kişi hələ evdən çıxmayıb.',
      'Kişi evdən çıxmadı.',
      'Kişi evdən çıxır.',
    ],
    answer: 0,
    focus: ['لَمَّا', 'خَرَجَ', 'رَجُلٌ', 'بَيْتٌ'],
  ),
  Ex(
    'q44_09',
    ExKind.choice,
    label: 'Sükun + الـ',
    promptAr: 'لَمْ ___ الْبِنْتُ الْغُرْفَةَ.',
    options: ['تَدْخُلِ', 'تَدْخُلُ'],
    answer: 0,
    hint: 'Cəzm: تَدْخُلْ. Ardınca الْ gəldiyi üçün sükun kəsrəyə keçir: تَدْخُلِ الْبِنْتُ.',
    focus: ['لَمْ', 'دَخَلَ', 'بِنْتٌ', 'غُرْفَةٌ'],
  ),
  Ex(
    'q44_10',
    ExKind.order,
    promptAz: 'Mən bilmədim.',
    options: ['أَعْلَمْ', 'لَمْ', 'أَعْلَمُ'],
    orderAnswer: 'لَمْ أَعْلَمْ',
    focus: ['لَمْ', 'يَعْلَمْ'],
  ),
  Ex(
    'q44_11',
    ExKind.ending,
    promptAr: 'هُمْ لَمْ ___',
    options: ['يَذْهَبُوا', 'يَذْهَبُونَ', 'يَذْهَبْنَ'],
    answer: 0,
    hint: 'Cəmdə cəzmin əlaməti ن-in düşməsidir: لَمْ يَذْهَبُوا.',
    focus: ['لَمْ', 'ذَهَبَ', 'هُمْ'],
  ),
  Ex(
    'q44_12',
    ExKind.listen,
    promptAr: 'لَمْ تَدْخُلِي الْبَيْتَ.',
    options: [
      'Sən (qadın) evə girmədin.',
      'Sən (qadın) evə girirsən.',
      'Sən (kişi) evə girmədin.',
    ],
    answer: 0,
    focus: ['لَمْ', 'دَخَلَ', 'بَيْتٌ'],
  ),
  Ex(
    'q44_13',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: '"hələ … məyib"',
    options: ['لَمَّا', 'لَمْ', 'لَا'],
    answer: 0,
    hint: 'لَمَّا — hələ … məyib: لَمَّا يَدْخُلْ — hələ girməyib.',
    focus: ['لَمَّا'],
  ),
  Ex(
    'q44_14',
    ExKind.choice,
    label: 'Onlar getmədilər',
    promptAr: 'لَمْ ___ إِلَى السُّوقِ.',
    options: ['يَذْهَبُوا', 'يَذْهَبُونَ'],
    answer: 0,
    hint: 'Cəzm halında ن düşür: يَذْهَبُونَ → لَمْ يَذْهَبُوا.',
    focus: ['لَمْ', 'ذَهَبَ', 'سُوقٌ'],
  ),
  Ex(
    'q44_15',
    ExKind.match,
    pairs: {
      'يَكُنْ': 'olur',
      'يَدْخُلْ': 'daxil olur',
      'يَعْلَمْ': 'bilir',
      'يَذُوقُوا': 'dadırlar',
    },
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 22 ───────────────────────────

const lesson45 = Lesson(
  n: 45,
  ar: 'حَالَاتُ الْمُضَارِعِ',
  az: 'Muzarinin üç halı — raf, nasb, cəzm',
  objectives: [
    'Muzari 3 haldadır: raf يَكْتُبُ، nasb لَنْ يَكْتُبَ / أَنْ يَكْتُبَ، cəzm لَمْ يَكْتُبْ',
    'Sonu ن olmayan fellərdə əlamət: raf ـُ، nasb ـَ، cəzm ـْ',
    'ن ilə bitən fellərdə (يَكْتُبُونَ، تَكْتُبِينَ): raf — ن qalır, nasb və cəzm — ن düşür',
  ],
  diagram: ('لَنْ / أَنْ', 'يَكْتُبَ', 'Nasb: sonu fəthə.'),
  diagramLabels: ('nasb ədatı', 'muzari (ـَ)'),
  structure:
      'Muzari fel hallanır — sonu qarşısındakı ədata görə dəyişir. Ədat yoxdursa RAF: '
      'يَكْتُبُ (damma). لَنْ ("əsla … mayacaq") və أَنْ ("ki") gələndə NASB: لَنْ يَكْتُبَ، '
      'أَنْ يَكْتُبَ (fəthə). لَمْ, لَمَّا gələndə CƏZM: لَمْ يَكْتُبْ (sükun). ن ilə bitən '
      'formalarda hərəkə yoxdur, əlamət ن-dədir: raf halında ن qalır (يَكْتُبُونَ، تَكْتُبِينَ), '
      'nasb və cəzmdə düşür (لَنْ يَكْتُبُوا، لَمْ تَكْتُبِي). Qadın cəmi يَكْتُبْنَ isə '
      'hallanmır — sonu həmişə eynidir. Bu üç halı qarışdırmamaq üçün əvvəlcə ədata baxın.',
  keyTitle: 'Muzarinin üç halı',
  keyWords: [
    ('يَكْتُبُ', 'yazır', 'raf: ədat yoxdur, ـُ'),
    ('لَنْ / أَنْ يَكْتُبَ', 'yazmayacaq / yazmaq', 'nasb: ـَ'),
    ('لَمْ يَكْتُبْ', 'yazmadı', 'cəzm: ـْ'),
    ('يَكْتُبُونَ', 'yazırlar', 'raf: ن qalır'),
    (
      'لَنْ / لَمْ يَكْتُبُوا',
      'yazmayacaqlar / yazmadılar',
      'nasb, cəzm: ن düşür',
    ),
  ],
  examples: [
    Example(
      'ex45_01',
      'الْوَلَدُ يَكْتُبُ رِسَالَةً.',
      'Oğlan məktub yazır.',
      'm',
    ),
    Example(
      'ex45_02',
      'أُرِيدُ أَنْ أَكْتُبَ رِسَالَةً.',
      'Mən məktub yazmaq istəyirəm.',
      'f',
    ),
    Example(
      'ex45_03',
      'لَنْ يَذْهَبَ أَخِي إِلَى السُّوقِ.',
      'Qardaşım bazara getməyəcək.',
      'm',
    ),
    Example(
      'ex45_04',
      'لَمْ يَذْهَبْ أَخِي إِلَى السُّوقِ.',
      'Qardaşım bazara getmədi.',
      'f',
    ),
    Example(
      'ex45_05',
      'أَنْتِ تَذْهَبِينَ إِلَى الْمَدِينَةِ.',
      'Sən (qadın) şəhərə gedirsən.',
      'm',
    ),
    Example(
      'ex45_06',
      'لَنْ تَذْهَبِي إِلَى الْمَدِينَةِ.',
      'Sən (qadın) şəhərə getməyəcəksən.',
      'f',
    ),
    Example(
      'ex45_07',
      'الرِّجَالُ يَدْخُلُونَ الْمَسْجِدَ.',
      'Kişilər məscidə girirlər.',
      'm',
    ),
    Example(
      'ex45_08',
      'يُرِيدُونَ أَنْ يَدْخُلُوا الْمَسْجِدَ.',
      'Onlar məscidə girmək istəyirlər.',
      'f',
    ),
    Example(
      'ex45_09',
      'لَمْ يَدْخُلُوا الْمَسْجِدَ.',
      'Onlar məscidə girmədilər.',
      'm',
    ),
    Example(
      'ex45_10',
      'لَنْ نَخْرُجَ مِنَ الْبَيْتِ.',
      'Biz evdən çıxmayacağıq.',
      'f',
    ),
  ],
  quranWord: 'لَن / لَمْ',
  quranNote:
      '2:24-də eyni fel iki halda yan-yana gəlib: لَمْ تَفْعَلُوا (cəzm) və لَن تَفْعَلُوا '
      '(nasb) — hər ikisində ن düşüb, yalnız ədat fərqli məna verir. 3:92-də تُحِبُّونَ '
      'ədatsızdır — raf, ن qalır; تُنفِقُوا isə حَتَّىٰ-dən sonra nasbdır — ن düşüb.',
  quranRefs: [QuranRef(2, 24, 'Bəqərə', 3), QuranRef(3, 92, 'Ali-İmran', 4)],
  vocab: [
    Vocab('lex:yazlim_raf', 'يَظْلِمُ', 'zülm edir', 'ظ ل م', 11),
    Vocab('lex:yasbir', 'يَصْبِرُ', 'səbr edir', 'ص ب ر', 2),
    Vocab('lex:yarham', 'يَرْحَمُ', 'rəhm edir', 'ر ح م', 5),
    Vocab('lex:yaqtul', 'يَقْتُلُ', 'öldürür', 'ق ت ل', 6),
    Vocab('lex:yadrib', 'يَضْرِبُ', 'vurur, misal çəkir', 'ض ر ب', 6),
    Vocab('lex:yabath', 'يَبْعَثُ', 'dirildir, göndərir', 'ب ع ث', 12),
    Vocab('lex:yahzan', 'يَحْزَنُ', 'qəmlənir', 'ح ز ن', 18),
    Vocab('lex:yakhlud', 'يَخْلُدُ', 'əbədi qalır', 'خ ل د', 2),
  ],
  exercises: lesson45Exercises,
  level2: lesson45Level2,
  level3: lesson45Level3,
);

const lesson45Exercises = <Ex>[
  Ex(
    'q45_01',
    ExKind.choice,
    label: 'Ədat yoxdur — raf',
    promptAr: 'الرَّجُلُ ___ إِلَى الْبَيْتِ.',
    options: ['يَرْجِعُ', 'يَرْجِعَ'],
    answer: 0,
    hint: 'Qarşısında nasb/cəzm ədatı yoxdursa muzari mərfudur — يَرْجِعُ.',
    focus: ['يَرْجِعُ', 'رَجُلٌ', 'بَيْتٌ'],
  ),
  Ex(
    'q45_02',
    ExKind.choice,
    label: 'لَنْ-dən sonra',
    promptAr: 'لَنْ ___ الرَّجُلُ إِلَى الْبَيْتِ.',
    options: ['يَرْجِعَ', 'يَرْجِعُ', 'يَرْجِعْ'],
    answer: 0,
    hint: 'لَنْ muzarini nasb edir — fəthə: يَرْجِعَ.',
    focus: ['يَرْجِعُ', 'رَجُلٌ', 'بَيْتٌ'],
  ),
  Ex(
    'q45_03',
    ExKind.ending,
    promptAr: 'الرَّجُلُ لَنْ ___',
    options: ['يَرْجِعَ', 'يَرْجِعُ', 'يَرْجِعْ'],
    answer: 0,
    hint: 'لَنْ — nasb: يَرْجِعَ.',
    focus: ['يَرْجِعُ', 'رَجُلٌ'],
  ),
  Ex(
    'q45_04',
    ExKind.listen,
    promptAr: 'لَنْ يَذْهَبَ أَخِي إِلَى السُّوقِ.',
    options: [
      'Qardaşım bazara getməyəcək.',
      'Qardaşım bazara getmədi.',
      'Qardaşım bazara gedir.',
    ],
    answer: 0,
    focus: ['ذَهَبَ', 'أَخٌ', 'سُوقٌ'],
  ),
  Ex(
    'q45_05',
    ExKind.order,
    promptAz: 'Qardaşım bazara getmədi.',
    options: ['لَمْ', 'يَذْهَبْ', 'أَخِي', 'إِلَى', 'السُّوقِ', 'يَذْهَبَ'],
    orderAnswer: 'لَمْ يَذْهَبْ أَخِي إِلَى السُّوقِ',
    focus: ['لَمْ', 'ذَهَبَ', 'أَخٌ', 'سُوقٌ'],
  ),
  Ex(
    'q45_06',
    ExKind.match,
    pairs: {
      'يَرْجِعُ': 'qayıdır',
      'يَسْجُدُ': 'səcdə edir',
      'يَشْكُرُ': 'şükür edir',
      'أَنْ': 'ki, -maq/-mək',
    },
  ),
  Ex(
    'q45_07',
    ExKind.choice,
    label: 'أَنْ-dən sonra',
    promptAr: 'أُرِيدُ أَنْ ___ إِلَى الْبَيْتِ.',
    options: ['أَرْجِعَ', 'أَرْجِعُ'],
    answer: 0,
    hint: 'أَنْ muzarini nasb edir: أَرْجِعُ → أَنْ أَرْجِعَ.',
    focus: ['أَنْ', 'يَرْجِعُ', 'بَيْتٌ'],
  ),
  Ex(
    'q45_08',
    ExKind.ending,
    promptAr: 'هُوَ لَمْ ___',
    options: ['يَسْجُدْ', 'يَسْجُدُ', 'يَسْجُدَ'],
    answer: 0,
    hint: 'لَمْ — cəzm: يَسْجُدْ.',
    focus: ['لَمْ', 'يَسْجُدُ', 'هُوَ'],
  ),
  Ex(
    'q45_09',
    ExKind.listen,
    promptAr: 'الرَّجُلُ يَنْظُرُ إِلَى الْجَبَلِ.',
    options: [
      'Kişi dağa baxır.',
      'Kişi dağa baxmadı.',
      'Kişi dağa baxmayacaq.',
    ],
    answer: 0,
    focus: ['يَنْظُرُ', 'رَجُلٌ', 'جَبَلٌ'],
  ),
  Ex(
    'q45_10',
    ExKind.pick,
    label: 'Cəzm formasını seç',
    promptAz: 'Qardaşım şükür etmədi.',
    options: ['لَمْ يَشْكُرْ أَخِي', 'لَنْ يَشْكُرَ أَخِي', 'أَخِي يَشْكُرُ'],
    answer: 0,
    hint: '"Etmədi" — لَمْ + cəzm: لَمْ يَشْكُرْ.',
    focus: ['لَمْ', 'يَشْكُرُ', 'أَخٌ'],
  ),
  Ex(
    'q45_11',
    ExKind.choice,
    label: 'Onlar qayıtmayacaqlar',
    promptAr: 'لَنْ ___ إِلَى الْبَيْتِ.',
    options: ['يَرْجِعُوا', 'يَرْجِعُونَ'],
    answer: 0,
    hint: 'Nasb və cəzmdə ن düşür: يَرْجِعُونَ → لَنْ يَرْجِعُوا.',
    focus: ['يَرْجِعُ', 'بَيْتٌ'],
  ),
  Ex(
    'q45_12',
    ExKind.ending,
    promptAr: 'نَحْنُ لَنْ ___',
    options: ['نَذْهَبَ', 'نَذْهَبُ', 'نَذْهَبْ'],
    answer: 0,
    hint: 'لَنْ — nasb: نَذْهَبَ.',
    focus: ['نَحْنُ', 'ذَهَبَ'],
  ),
  Ex(
    'q45_13',
    ExKind.listen,
    promptAr: 'أُرِيدُ أَنْ أَدْخُلَ الْمَسْجِدَ.',
    options: [
      'Mən məscidə girmək istəyirəm.',
      'Mən məscidə girmədim.',
      'Mən məscidə girirəm.',
    ],
    answer: 0,
    focus: ['أَنْ', 'دَخَلَ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q45_14',
    ExKind.choice,
    label: 'Raf — ن qalır',
    promptAr: 'الرِّجَالُ ___ إِلَى الْمَسْجِدِ.',
    options: ['يَذْهَبُونَ', 'يَذْهَبُوا'],
    answer: 0,
    hint: 'Ədat yoxdur — raf: ن qalır, يَذْهَبُونَ.',
    focus: ['رَجُلٌ', 'ذَهَبَ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q45_15',
    ExKind.order,
    promptAz: 'Kişi evə qayıtmayacaq.',
    options: [
      'لَنْ',
      'يَرْجِعَ',
      'الرَّجُلُ',
      'إِلَى',
      'الْبَيْتِ',
      'يَرْجِعُ',
    ],
    orderAnswer: 'لَنْ يَرْجِعَ الرَّجُلُ إِلَى الْبَيْتِ',
    focus: ['يَرْجِعُ', 'رَجُلٌ', 'بَيْتٌ'],
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 23 ───────────────────────────

const lesson46 = Lesson(
  n: 46,
  ar: 'جَمْعُ الْمُذَكَّرِ السَّالِمِ',
  az: 'Düzgün kişi cəminin hallanması — ـُونَ / ـِينَ',
  objectives: [
    'Mərfu halda: ـُونَ — الْمُسْلِمُونَ؛ mənsub və məcrur halda: ـِينَ — الْمُسْلِمِينَ',
    'İzafədə ن düşür: مُعَلِّمُو الْمَدْرَسَةِ، رَأَيْتُ مُعَلِّمِي الْمَدْرَسَةِ',
    'Hal sözün cümlədəki yerindən asılıdır: ön qoşmadan sonra məcrur, إِنَّ / لَيْسَ-dən sonra mənsub',
  ],
  diagram: (
    'الْمُسْلِمُونَ',
    'الْمُسْلِمِينَ',
    'Müsəlmanlar (raf / nasb-cərr)',
  ),
  diagramLabels: ('mərfu: ـُونَ', 'mənsub, məcrur: ـِينَ'),
  structure:
      'Düzgün kişi cəmi təkin sonuna ـُونَ artırmaqla düzəlir: مُسْلِمٌ → مُسْلِمُونَ. Bu — MƏRFU '
      'haldır (mübtəda, xəbər, fail). MƏNSUB (məfulun bih, إِنَّ-nin ismi, لَيْسَ-in xəbəri) və '
      'MƏCRUR (ön qoşmadan və izafədən sonra) halda و "yə" hərfinə çevrilir: ـِينَ. Yəni '
      'mənsub və məcrur eynidir; hansı olduğunu cümlədəki yeri göstərir: رَأَيْتُ الْمُسْلِمِينَ '
      '(mənsub), مَعَ الْمُسْلِمِينَ (məcrur). Sonluqlara diqqət: ـُونَ-də "yə" yoxdur, ـِينَ-də '
      'isə "yə"-dən əvvəl kəsrə var. Sözün ardınca isim gəlib izafə yaranırsa, ن düşür: '
      'جَاءَ مُعَلِّمُو الْمَدْرَسَةِ ("məktəbin müəllimləri gəldi"), رَأَيْتُ مُعَلِّمِي '
      'الْمَدْرَسَةِ.',
  keyTitle: 'ـُونَ və ـِينَ',
  keyWords: [
    ('الْمُسْلِمُونَ', 'müsəlmanlar (mərfu)', 'ـُونَ'),
    ('الْمُسْلِمِينَ', 'müsəlmanları / müsəlmanlara', 'mənsub, məcrur: ـِينَ'),
    ('مُعَلِّمُو الْمَدْرَسَةِ', 'məktəbin müəllimləri', 'izafə: ن düşür'),
    ('مُعَلِّمِي الْمَدْرَسَةِ', 'məktəbin müəllimlərini', 'izafə: ـِي'),
  ],
  examples: [
    Example(
      'ex46_01',
      'الْمُسْلِمُونَ فِي الْمَسْجِدِ.',
      'Müsəlmanlar məsciddədir.',
      'm',
    ),
    Example(
      'ex46_02',
      'رَأَيْتُ الْمُسْلِمِينَ فِي الْمَسْجِدِ.',
      'Müsəlmanları məsciddə gördüm.',
      'f',
    ),
    Example(
      'ex46_03',
      'ذَهَبْتُ مَعَ الْمُؤْمِنِينَ إِلَى الْمَسْجِدِ.',
      'Mən möminlərlə məscidə getdim.',
      'm',
    ),
    Example(
      'ex46_04',
      'جَاءَ مُعَلِّمُو الْمَدْرَسَةِ.',
      'Məktəbin müəllimləri gəldi.',
      'f',
    ),
    Example(
      'ex46_05',
      'رَأَيْتُ مُعَلِّمِي الْمَدْرَسَةِ.',
      'Məktəbin müəllimlərini gördüm.',
      'm',
    ),
    Example(
      'ex46_06',
      'هَؤُلَاءِ مُؤْمِنُونَ صَالِحُونَ.',
      'Bunlar saleh möminlərdir.',
      'f',
    ),
    Example(
      'ex46_07',
      'إِنَّ الْمُؤْمِنِينَ صَادِقُونَ.',
      'Həqiqətən, möminlər doğru danışandırlar.',
      'm',
    ),
    Example(
      'ex46_08',
      'لَيْسَ الْكَافِرُونَ مُفْلِحِينَ.',
      'Kafirlər nicat tapanlar deyillər.',
      'f',
    ),
    Example(
      'ex46_09',
      'لَا يُحِبُّ اللَّهُ الظَّالِمِينَ.',
      'Allah zalımları sevmir.',
      'm',
    ),
    Example(
      'ex46_10',
      'ذَهَبَ مُسْلِمُو الْمَدِينَةِ إِلَى الْمَسْجِدِ.',
      'Şəhərin müsəlmanları məscidə getdi.',
      'f',
    ),
  ],
  quranWord: 'ٱلْمُفْلِحُونَ / ٱلصَّٰبِرِينَ',
  quranNote:
      '2:5-də ٱلْمُفْلِحُونَ xəbərdir (هُمُ ٱلْمُفْلِحُونَ), buna görə mərfudur — ـُونَ. '
      '2:153-də ٱلصَّٰبِرِينَ مَعَ ön qoşmasından sonra gəlib — məcrurdur, ـِينَ. Eyni söz '
      'iki halda: cümlədəki yeri sonluğu müəyyən edir.',
  quranRefs: [QuranRef(2, 5, 'Bəqərə', 7), QuranRef(2, 153, 'Bəqərə', 9)],
  vocab: [
    Vocab(
      'lex:muflih',
      'مُفْلِحٌ',
      'nicat tapan, uğur qazanan',
      'ف ل ح',
      13,
      plural: 'مُفْلِحُونَ',
    ),
    Vocab(
      'lex:sabir',
      'صَابِرٌ',
      'səbirli, səbr edən',
      'ص ب ر',
      20,
      plural: 'صَابِرُونَ',
    ),
    Vocab(
      'lex:muhsin',
      'مُحْسِنٌ',
      'yaxşılıq edən',
      'ح س ن',
      38,
      plural: 'مُحْسِنُونَ',
    ),
    Vocab(
      'lex:kafir',
      'كَافِرٌ',
      'kafir, inkar edən',
      'ك ف ر',
      129,
      plural: 'كَافِرُونَ',
    ),
    Vocab(
      'lex:khasir',
      'خَاسِرٌ',
      'ziyana uğrayan',
      'خ س ر',
      32,
      plural: 'خَاسِرُونَ',
    ),
    Vocab(
      'lex:shakir',
      'شَاكِرٌ',
      'şükür edən',
      'ش ك ر',
      14,
      plural: 'شَاكِرُونَ',
    ),
    Vocab(
      'lex:sajid',
      'سَاجِدٌ',
      'səcdə edən',
      'س ج د',
      12,
      plural: 'سَاجِدُونَ',
    ),
    Vocab(
      'lex:mushrik',
      'مُشْرِكٌ',
      'Allaha ortaq qoşan',
      'ش ر ك',
      44,
      plural: 'مُشْرِكُونَ',
    ),
  ],
  exercises: lesson46Exercises,
  level2: lesson46Level2,
  level3: lesson46Level3,
);

const lesson46Exercises = <Ex>[
  Ex(
    'q46_01',
    ExKind.choice,
    label: 'Mübtəda — mərfu',
    promptAr: '___ فِي الْمَسْجِدِ.',
    options: ['الْمُسْلِمُونَ', 'الْمُسْلِمِينَ'],
    answer: 0,
    hint: 'Mübtəda mərfudur — kişi cəmində ـُونَ.',
    focus: ['مُسْلِمٌ', 'ـُونَ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q46_02',
    ExKind.ending,
    promptAr: 'هَؤُلَاءِ ___',
    options: ['مُسْلِمُونَ', 'مُسْلِمِينَ', 'مُسْلِمٌ'],
    answer: 0,
    hint: 'Xəbər mərfudur — مُسْلِمُونَ.',
    focus: ['هَؤُلَاءِ', 'مُسْلِمٌ', 'ـُونَ'],
  ),
  Ex(
    'q46_03',
    ExKind.listen,
    promptAr: 'الْمُسْلِمُونَ فِي الْمَسْجِدِ.',
    options: [
      'Müsəlmanlar məsciddədir.',
      'Müsəlman məsciddədir.',
      'Müsəlmanları məsciddə gördüm.',
    ],
    answer: 0,
    focus: ['مُسْلِمٌ', 'ـُونَ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q46_04',
    ExKind.order,
    promptAz: 'Həqiqətən, möminlər doğru danışandırlar.',
    options: [
      'إِنَّ',
      'الْمُؤْمِنِينَ',
      'صَادِقُونَ',
      'الْمُؤْمِنُونَ',
      'صَادِقِينَ',
    ],
    orderAnswer: 'إِنَّ الْمُؤْمِنِينَ صَادِقُونَ',
    hint: 'إِنَّ-nin ismi mənsubdur (ـِينَ), xəbəri mərfu qalır (ـُونَ).',
    focus: ['إِنَّ', 'مُؤْمِنٌ', 'صَادِقٌ', 'ـُونَ'],
  ),
  Ex(
    'q46_05',
    ExKind.match,
    pairs: {
      'مُفْلِحٌ': 'nicat tapan',
      'صَابِرٌ': 'səbirli',
      'مُحْسِنٌ': 'yaxşılıq edən',
      'كَافِرٌ': 'kafir',
    },
  ),
  Ex(
    'q46_06',
    ExKind.choice,
    label: 'مَعَ-dən sonra — məcrur',
    promptAr: 'ذَهَبْتُ مَعَ ___ إِلَى الْمَسْجِدِ.',
    options: ['الْمُسْلِمِينَ', 'الْمُسْلِمُونَ'],
    answer: 0,
    hint: 'Ön qoşmadan sonra məcrur: ـِينَ.',
    focus: ['مَعَ', 'مُسْلِمٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q46_07',
    ExKind.ending,
    promptAr: 'رَأَيْتُ ___',
    options: ['الْمُؤْمِنِينَ', 'الْمُؤْمِنُونَ', 'الْمُؤْمِنَانِ'],
    answer: 0,
    hint: 'Məfulun bih — mənsub: الْمُؤْمِنِينَ.',
    focus: ['مُؤْمِنٌ', 'ـُونَ'],
  ),
  Ex(
    'q46_08',
    ExKind.listen,
    promptAr: 'رَأَيْتُ الْمُسْلِمِينَ فِي الْمَسْجِدِ.',
    options: [
      'Müsəlmanları məsciddə gördüm.',
      'Müsəlmanlar məsciddədir.',
      'Müsəlman məsciddədir.',
    ],
    answer: 0,
    focus: ['مُسْلِمٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q46_09',
    ExKind.order,
    promptAz: 'Məktəbin müəllimləri gəldi.',
    options: ['جَاءَ', 'مُعَلِّمُو', 'الْمَدْرَسَةِ', 'مُعَلِّمُونَ'],
    orderAnswer: 'جَاءَ مُعَلِّمُو الْمَدْرَسَةِ',
    hint: 'İzafədə ن düşür: مُعَلِّمُونَ → مُعَلِّمُو الْمَدْرَسَةِ.',
    focus: ['ـُونَ', 'ـِ'],
  ),
  Ex(
    'q46_10',
    ExKind.choice,
    label: 'إِنَّ-dən sonra',
    promptAr: 'إِنَّ ___ فِي الْمَسْجِدِ.',
    options: ['الْمُؤْمِنِينَ', 'الْمُؤْمِنُونَ'],
    answer: 0,
    hint: 'إِنَّ-nin ismi mənsubdur — ـِينَ.',
    focus: ['إِنَّ', 'مُؤْمِنٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q46_11',
    ExKind.ending,
    promptAr: 'هُمْ ___',
    options: ['صَابِرُونَ', 'صَابِرِينَ', 'صَابِرٌ'],
    answer: 0,
    hint: 'Xəbər mərfudur — ـُونَ.',
    focus: ['هُمْ', 'صَابِرٌ', 'ـُونَ'],
  ),
  Ex(
    'q46_12',
    ExKind.listen,
    promptAr: 'هَؤُلَاءِ مُؤْمِنُونَ صَالِحُونَ.',
    options: [
      'Bunlar saleh möminlərdir.',
      'Bunlar saleh qadınlardır.',
      'Bunlar müsəlmanlardır.',
    ],
    answer: 0,
    focus: ['هَؤُلَاءِ', 'مُؤْمِنٌ', 'صَالِحٌ'],
  ),
  Ex(
    'q46_13',
    ExKind.pick,
    label: 'Cəmini seç',
    promptAr: 'مُفْلِحٌ',
    options: ['مُفْلِحُونَ', 'مُفْلِحَاتٌ', 'مُفْلِحَانِ'],
    answer: 0,
    hint: 'Düzgün kişi cəmi (mərfu): təkin sonuna ـُونَ artırılır.',
    focus: ['مُفْلِحٌ', 'ـُونَ'],
  ),
  Ex(
    'q46_14',
    ExKind.choice,
    label: 'لَيْسَ-in xəbəri',
    promptAr: 'لَيْسَ الْكَافِرُونَ ___.',
    options: ['مُفْلِحِينَ', 'مُفْلِحُونَ'],
    answer: 0,
    hint: 'لَيْسَ-in xəbəri mənsubdur — ـِينَ.',
    focus: ['لَيْسَ', 'كَافِرٌ', 'مُفْلِحٌ'],
  ),
  Ex(
    'q46_15',
    ExKind.match,
    pairs: {
      'خَاسِرٌ': 'ziyana uğrayan',
      'شَاكِرٌ': 'şükür edən',
      'سَاجِدٌ': 'səcdə edən',
      'مُشْرِكٌ': 'Allaha ortaq qoşan',
    },
  ),
];
