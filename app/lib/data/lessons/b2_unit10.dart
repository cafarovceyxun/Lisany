import '../course.dart';
import '../demo_data.dart';
import '../exercises.dart';
import '../levels/levels_b2_unit10.dart';

// Kitab 2 · Bölmə 10. Dərslər ümumi nömrə ilə saxlanır (Kitab 2 · Dərs 30 = n 53).
// Qrammatika mənbəyi: Şəkərov, qrammatika 1-2, II kitab 30–31-ci dərslər (s. 221–226).

// ─────────────────────────── Kitab 2 · Dərs 30 ───────────────────────────

const lesson53 = Lesson(
  n: 53,
  ar: 'الْمُثَنَّى فِي الْفِعْلِ',
  az: 'Fellər təsniyədə (ikilikdə)',
  objectives: [
    'II və III şəxsin ikilik əvəzlikləri: هُمَا (o ikisi), أَنْتُمَا (siz ikiniz)',
    'Keçmiş zaman: ذَهَبَا (ikisi getdi), ذَهَبَتَا (iki qadın getdi), ذَهَبْتُمَا (ikiniz getdiniz)',
    'Indiki zaman: يَذْهَبَانِ / تَذْهَبَانِ; əmr: اِذْهَبَا (ن düşür)',
  ],
  diagram: ('الْوَلَدَانِ', 'ذَهَبَا', 'İki oğlan getdi.'),
  diagramLabels: ('fail: ikilik', 'fel: ا ilə ikilik'),
  structure:
      'Birinci şəxsin ikiliyini cəm əvəz edir (نَحْنُ), II və III şəxsin isə öz ikilik əvəzliyi var: '
      'أَنْتُمَا (siz ikiniz — kişi də, qadın da) və هُمَا (o ikisi — kişi də, qadın da). '
      'Keçmiş zamanda III şəxsə ا (kişi) və تَا (qadın) artırılır: ذَهَبَا، ذَهَبَتَا; II şəxs '
      'hər iki cins üçün eynidir: ذَهَبْتُمَا. İndiki zamanda ikilik sonluğu ـَانِ olur: '
      'يَذْهَبَانِ (o ikisi, kişi), تَذْهَبَانِ (o ikisi qadın və ya siz ikiniz — forma eynidir). '
      'Əmr II şəxs muzaridən düzəlir və ikilikdə sondakı ن düşür: تَذْهَبَانِ → اِذْهَبَا. '
      'Fail fellən əvvəl gələndə fel ona uyğunlaşır (الْوَلَدَانِ ذَهَبَا); fail fellən sonra '
      'gələndə fel təkdə qalır (ذَهَبَ الْوَلَدَانِ).',
  keyTitle: 'Fel ikilikdə',
  keyWords: [
    ('ذَهَبَا / ذَهَبَتَا', 'ikisi getdi (kişi / qadın)', 'هُمَا'),
    ('ذَهَبْتُمَا', 'ikiniz getdiniz', 'أَنْتُمَا'),
    ('يَذْهَبَانِ', 'ikisi gedir (kişi)', 'هُمَا'),
    (
      'تَذْهَبَانِ',
      'ikisi gedir (qadın) / ikiniz gedirsiniz',
      'هُمَا / أَنْتُمَا',
    ),
    ('اِذْهَبَا', 'ikiniz gedin!', 'أَنْتُمَا'),
  ],
  examples: [
    Example(
      'ex53_01',
      'الْوَلَدَانِ ذَهَبَا إِلَى الْمَسْجِدِ.',
      'İki oğlan məscidə getdi.',
      'm',
    ),
    Example(
      'ex53_02',
      'الْبِنْتَانِ ذَهَبَتَا إِلَى السُّوقِ.',
      'İki qız bazara getdi.',
      'f',
    ),
    Example(
      'ex53_03',
      'أَنْتُمَا ذَهَبْتُمَا إِلَى الْبَيْتِ.',
      'Siz ikiniz evə getdiniz.',
      'm',
    ),
    Example(
      'ex53_04',
      'هُمَا يَذْهَبَانِ إِلَى الْمَسْجِدِ.',
      'O ikisi məscidə gedir.',
      'f',
    ),
    Example(
      'ex53_05',
      'الْبِنْتَانِ تَذْهَبَانِ إِلَى الْمَدِينَةِ.',
      'İki qız şəhərə gedir.',
      'm',
    ),
    Example(
      'ex53_06',
      'أَنْتُمَا تَذْهَبَانِ إِلَى الْمَدِينَةِ.',
      'Siz ikiniz şəhərə gedirsiniz.',
      'f',
    ),
    Example(
      'ex53_07',
      'اِذْهَبَا إِلَى الْمَسْجِدِ.',
      'İkiniz məscidə gedin.',
      'm',
    ),
    Example(
      'ex53_08',
      'الرَّجُلَانِ خَرَجَا مِنَ الْبَيْتِ.',
      'İki kişi evdən çıxdı.',
      'f',
    ),
    Example(
      'ex53_09',
      'الْمَرْأَتَانِ دَخَلَتَا الْغُرْفَةَ.',
      'İki qadın otağa girdi.',
      'm',
    ),
    Example(
      'ex53_10',
      'هُمَا لَا يَذْهَبَانِ إِلَى السُّوقِ.',
      'O ikisi bazara getmir.',
      'f',
    ),
  ],
  quranWord: 'ٱذْهَبَآ / تُكَذِّبَانِ',
  quranNote:
      '20:43-də ٱذْهَبَآ — ikilik əmridir: "ikiniz gedin"; sondakı ا ikiliyi göstərir və ن yoxdur. '
      '55:13-də تُكَذِّبَانِ — II şəxs ikilik muzaridir ("ikiniz yalanlayırsınız"): '
      'ـَانِ sonluğu, ن qalıb, çünki fel mərfudur.',
  quranRefs: [QuranRef(20, 43, 'Taha', 0), QuranRef(55, 13, 'Rəhman', 3)],
  vocab: [
    Vocab('lex:huma', 'هُمَا', 'o ikisi', '—', 2),
    Vocab('lex:antuma', 'أَنْتُمَا', 'siz ikiniz', '—', 1),
    Vocab('lex:qalaa_du', 'قَالَا', 'o ikisi dedi', 'ق و ل', 3),
    Vocab('lex:qalata_du', 'قَالَتَا', 'o ikisi (qadın) dedi', 'ق و ل', 2),
    Vocab('lex:kanata_du', 'كَانَتَا', 'o ikisi (qadın) idi', 'ك و ن', 3),
    Vocab('lex:idhhabaa', 'اِذْهَبَا', 'ikiniz gedin', 'ذ ه ب', 3),
    Vocab('lex:yasjudan', 'يَسْجُدَانِ', 'o ikisi səcdə edir', 'س ج د', 1),
    Vocab('lex:tajriyan', 'تَجْرِيَانِ', 'o ikisi axır (qadın)', 'ج ر ي', 1),
  ],
  exercises: lesson53Exercises,
  level2: lesson53Level2,
  level3: lesson53Level3,
  level4: lesson53Level4,
  level5: lesson53Level5,
);

const lesson53Exercises = <Ex>[
  Ex(
    'q53_01',
    ExKind.choice,
    label: 'İki qız — keçmiş zaman',
    promptAr: 'الْبِنْتَانِ ___ إِلَى السُّوقِ.',
    tr: 'İki qız bazara getdi.',
    options: ['ذَهَبَتَا', 'ذَهَبَتْ'],
    answer: 0,
    hint: 'Fail fellən əvvəl gələndə fel ona uyğunlaşır: iki qız — ذَهَبَتَا.',
    focus: ['ذَهَبَ', 'بِنْتٌ', 'سُوقٌ'],
  ),
  Ex(
    'q53_02',
    ExKind.ending,
    promptAr: 'الْوَلَدَانِ ___',
    tr: 'İki oğlan getdi.',
    options: ['ذَهَبَا', 'ذَهَبَتَا', 'ذَهَبُوا'],
    answer: 0,
    hint: 'İki oğlan — III şəxs, kişi ikiliyi: ذَهَبَا.',
    focus: ['ذَهَبَ', 'وَلَدٌ', 'ـَا'],
  ),
  Ex(
    'q53_03',
    ExKind.ending,
    promptAr: 'أَنْتُمَا ___',
    tr: 'Siz ikiniz getdiniz.',
    options: ['ذَهَبْتُمَا', 'ذَهَبْتُمْ', 'ذَهَبْتُنَّ'],
    answer: 0,
    hint: 'أَنْتُمَا (siz ikiniz) üçün keçmiş zaman sonluğu ـتُمَا-dır.',
    focus: ['أَنْتُمَا', 'ذَهَبَ', 'ـْتُمَا'],
  ),
  Ex(
    'q53_04',
    ExKind.listen,
    promptAr: 'الْوَلَدَانِ ذَهَبَا إِلَى الْمَسْجِدِ.',
    options: [
      'İki oğlan məscidə getdi.',
      'İki qız məscidə getdi.',
      'İki oğlan məsciddən çıxdı.',
    ],
    answer: 0,
    focus: ['ذَهَبَ', 'وَلَدٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q53_05',
    ExKind.listen,
    promptAr: 'هُمَا يَذْهَبَانِ إِلَى السُّوقِ.',
    options: [
      'O ikisi bazara gedir.',
      'O ikisi bazara getdi.',
      'Siz ikiniz bazara gedirsiniz.',
    ],
    answer: 0,
    focus: ['هُمَا', 'ذَهَبَ', 'سُوقٌ'],
  ),
  Ex(
    'q53_06',
    ExKind.order,
    promptAz: 'İki qız bazara getdi.',
    options: ['السُّوقِ', 'إِلَى', 'ذَهَبَتَا', 'الْبِنْتَانِ', 'ذَهَبَا'],
    orderAnswer: 'الْبِنْتَانِ ذَهَبَتَا إِلَى السُّوقِ',
    hint: 'İki qız — qadın ikiliyi: ذَهَبَتَا.',
    focus: ['ذَهَبَ', 'بِنْتٌ', 'سُوقٌ'],
  ),
  Ex(
    'q53_07',
    ExKind.match,
    pairs: {
      'هُمَا': 'o ikisi',
      'أَنْتُمَا': 'siz ikiniz',
      'نَحْنُ': 'biz',
      'أَنْتُمْ': 'siz (kişi cəm)',
    },
  ),
  Ex(
    'q53_08',
    ExKind.choice,
    label: 'İki qız — indiki zaman',
    promptAr: 'الْبِنْتَانِ ___ إِلَى الْمَدِينَةِ.',
    tr: 'İki qız şəhərə gedir.',
    options: ['تَذْهَبَانِ', 'يَذْهَبَانِ'],
    answer: 0,
    hint: 'Qadın ikiliyinin muzarisi ت ilə başlayır: تَذْهَبَانِ.',
    focus: ['ذَهَبَ', 'بِنْتٌ', 'مَدِينَةٌ', 'ـَانِ'],
  ),
  Ex(
    'q53_09',
    ExKind.choice,
    label: 'Siz ikiniz — indiki zaman',
    promptAr: 'أَنْتُمَا ___ إِلَى السُّوقِ.',
    tr: 'Siz ikiniz bazara gedirsiniz.',
    options: ['تَذْهَبَانِ', 'يَذْهَبَانِ'],
    answer: 0,
    hint: 'II şəxs (أَنْتُمَا) həmişə ت ilə başlayır: تَذْهَبَانِ.',
    focus: ['أَنْتُمَا', 'ذَهَبَ', 'سُوقٌ', 'ـَانِ'],
  ),
  Ex(
    'q53_10',
    ExKind.pick,
    label: 'Əmr formasını seç',
    promptAz: 'İkiniz gedin!',
    options: ['اِذْهَبَا', 'اِذْهَبُوا', 'اِذْهَبْ'],
    answer: 0,
    hint: 'Əmr ikilikdə sondakı ن-i atır: تَذْهَبَانِ → اِذْهَبَا.',
    focus: ['اِذْهَبَا'],
  ),
  Ex(
    'q53_11',
    ExKind.listen,
    promptAr: 'اِذْهَبَا إِلَى الْبَيْتِ.',
    options: ['İkiniz evə gedin.', 'Hamınız evə gedin.', 'O ikisi evə getdi.'],
    answer: 0,
    focus: ['اِذْهَبَا', 'بَيْتٌ'],
  ),
  Ex(
    'q53_12',
    ExKind.ending,
    promptAr: 'هُمَا لَا ___',
    tr: 'O ikisi getmir.',
    options: ['يَذْهَبَانِ', 'يَذْهَبَا', 'يَذْهَبَ'],
    answer: 0,
    hint:
        'لَا cəzm və ya nəsb etmir — fel mərfu qalır, ن saxlanır: يَذْهَبَانِ.',
    focus: ['هُمَا', 'ذَهَبَ', 'ـَانِ'],
  ),
  Ex(
    'q53_13',
    ExKind.order,
    promptAz: 'İkiniz bazara getdiniz.',
    options: ['ذَهَبْتُمَا', 'إِلَى', 'السُّوقِ', 'ذَهَبْتُمْ'],
    orderAnswer: 'ذَهَبْتُمَا إِلَى السُّوقِ',
    hint: 'İkiniz — ـتُمَا sonluğu; ـتُمْ cəm üçündür.',
    focus: ['أَنْتُمَا', 'ذَهَبَ', 'سُوقٌ'],
  ),
  Ex(
    'q53_14',
    ExKind.choice,
    label: 'Düzgün əvəzliyi seç',
    promptAr: '___ يَذْهَبَانِ إِلَى الْمَسْجِدِ.',
    tr: 'O ikisi məscidə gedir.',
    options: ['هُمَا', 'هُمْ'],
    answer: 0,
    hint: 'يَذْهَبَانِ ikilikdir — ona هُمَا uyğundur.',
    focus: ['هُمَا', 'هُمْ', 'ذَهَبَ'],
  ),
  Ex(
    'q53_15',
    ExKind.match,
    pairs: {
      'قَالَا': 'o ikisi dedi',
      'قَالَتَا': 'o ikisi (qadın) dedi',
      'كَانَتَا': 'o ikisi (qadın) idi',
      'اِذْهَبَا': 'ikiniz gedin',
    },
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 31 ───────────────────────────

const lesson54 = Lesson(
  n: 54,
  ar: 'النَّعْتُ وَالْمَنْعُوتُ',
  az: 'Sifət isimlə uyğunlaşır',
  objectives: [
    'Sifət isimdən dərhal sonra gəlir və 4 şeydə uyğunlaşır: hal, cins, say, müəyyənlik',
    'Cansız cəmin sifəti tək qadın olur: بُيُوتٌ كَبِيرَةٌ',
    'İkilikdə və cəmdə sifət də ikilik/cəm olur: الْوَلَدَانِ الصَّغِيرَانِ',
  ],
  diagram: ('الْمَدِينَةُ', 'الْجَمِيلَةُ', 'Gözəl şəhər'),
  diagramLabels: ('mənut (təyin olunan)', 'nəət: hal, cins, say, müəyyənlik'),
  structure:
      'Ərəb dilində sifət (النَّعْتُ) təyin etdiyi isimdən (الْمَنْعُوتُ) dərhal sonra gəlir və onunla '
      'dörd şeydə uyğunlaşır: halda (ـُ / ـَ / ـِ), cinsdə, kəmiyyətdə (tək, ikilik, cəm) və '
      'müəyyənlikdə. İsim الـ ilə müəyyəndirsə, sifət də müəyyəndir: الْمَدِينَةُ الْجَمِيلَةُ '
      '(gözəl şəhər); isim qeyri-müəyyəndirsə, sifət də: مَدِينَةٌ جَمِيلَةٌ. Fərqə fikir ver: '
      'الْمَدِينَةُ جَمِيلَةٌ — tam cümlədir ("şəhər gözəldir"), الْمَدِينَةُ الْجَمِيلَةُ isə söz '
      'birləşməsidir. Cansız varlıqların cəmi (بُيُوتٌ) üçün sifət tək qadın formasında gəlir: '
      'بُيُوتٌ كَبِيرَةٌ; təkcə qadın cəmi də (ـَاتٌ) mümkündür. İkilikdə sifət də ikilikdir: '
      'الْوَلَدَانِ الصَّغِيرَانِ, cəmdə isə cəmdir: الرِّجَالُ الصَّالِحُونَ.',
  keyTitle: 'Sifətin 4 uyğunluğu',
  keyWords: [
    ('الْكِتَابُ الْجَدِيدُ', 'yeni kitab', 'müəyyən + mərfu'),
    ('كِتَابٌ جَدِيدٌ', 'bir yeni kitab', 'qeyri-müəyyən'),
    ('امْرَأَةٌ صَالِحَةٌ', 'saleh qadın', 'qadın: ـَة'),
    ('بُيُوتٌ كَبِيرَةٌ', 'böyük evlər', 'cansız cəm: tək qadın'),
    ('الْوَلَدَانِ الصَّغِيرَانِ', 'iki kiçik oğlan', 'ikilik: ـَانِ'),
  ],
  examples: [
    Example(
      'ex54_01',
      'اللَّهُ سَمِيعٌ بَصِيرٌ.',
      'Allah eşidəndir, görəndir.',
      'm',
    ),
    Example(
      'ex54_02',
      'اللَّهُ عَلِيمٌ حَكِيمٌ.',
      'Allah biləndir, hikmətlidir.',
      'f',
    ),
    Example(
      'ex54_03',
      'هَذَا كِتَابٌ مُبِينٌ.',
      'Bu, açıq-aydın bir kitabdır.',
      'm',
    ),
    Example(
      'ex54_04',
      'الرَّجُلُ الْعَزِيزُ فِي الْبَيْتِ.',
      'Əziz kişi evdədir.',
      'f',
    ),
    Example(
      'ex54_05',
      'لِلظَّالِمِينَ عَذَابٌ أَلِيمٌ.',
      'Zalımlar üçün ağrılı əzab var.',
      'm',
    ),
    Example(
      'ex54_06',
      'رَأَيْتُ رَجُلًا صَالِحًا.',
      'Mən saleh bir kişi gördüm.',
      'f',
    ),
    Example(
      'ex54_07',
      'ذَهَبْتُ إِلَى الْمَسْجِدِ الْكَبِيرِ.',
      'Mən böyük məscidə getdim.',
      'm',
    ),
    Example(
      'ex54_08',
      'الْمَدِينَةُ الْجَمِيلَةُ قَرِيبَةٌ.',
      'Gözəl şəhər yaxındır.',
      'f',
    ),
    Example(
      'ex54_09',
      'فِي الْمَدِينَةِ بُيُوتٌ كَبِيرَةٌ.',
      'Şəhərdə böyük evlər var.',
      'm',
    ),
    Example(
      'ex54_10',
      'الْوَلَدَانِ الصَّغِيرَانِ فِي الْبَيْتِ.',
      'İki kiçik oğlan evdədir.',
      'f',
    ),
  ],
  quranWord: 'ٱلْمُبِينِ / مَّعْدُودَٰتٍ',
  quranNote:
      '44:2-də ٱلْمُبِينِ sifətdir: ٱلْكِتَٰبِ kimi müəyyəndir (الـ), məcrurdur (ـِ), kişi cinsli təkdir. '
      '2:203-də أَيَّامٍ cansız cəmdir (qeyri-müəyyən, məcrur), sifəti مَّعْدُودَٰتٍ isə '
      'qadın cəmindədir və yenə məcrur, qeyri-müəyyəndir.',
  quranRefs: [QuranRef(44, 2, 'Duxan', 1), QuranRef(2, 203, 'Bəqərə', 4)],
  vocab: [
    Vocab('lex:mubin', 'مُبِينٌ', 'açıq-aydın', 'ب ي ن', 119),
    Vocab('lex:alim_adj', 'أَلِيمٌ', 'ağrılı, şiddətli', 'أ ل م', 72),
    Vocab('lex:aziz', 'عَزِيزٌ', 'qüdrətli, əziz', 'ع ز ز', 101),
    Vocab('lex:rahim', 'رَحِيمٌ', 'rəhmli', 'ر ح م', 116),
    Vocab('lex:sami', 'سَمِيعٌ', 'eşidən', 'س م ع', 47),
    Vocab('lex:basir', 'بَصِيرٌ', 'görən', 'ب ص ر', 51),
    Vocab('lex:qadir', 'قَدِيرٌ', 'gücü hər şeyə çatan', 'ق د ر', 45),
    Vocab('lex:alim_all', 'عَلِيمٌ', 'hər şeyi bilən', 'ع ل م', 163),
  ],
  exercises: lesson54Exercises,
  level2: lesson54Level2,
  level3: lesson54Level3,
  level4: lesson54Level4,
  level5: lesson54Level5,
);

const lesson54Exercises = <Ex>[
  Ex(
    'q54_01',
    ExKind.choice,
    label: 'Sifət: hal',
    promptAr: 'رَأَيْتُ رَجُلًا ___.',
    tr: 'Mən saleh bir kişi gördüm.',
    options: ['صَالِحًا', 'صَالِحٌ'],
    answer: 0,
    hint: 'Sifət isimlə halda uyğunlaşır: رَجُلًا mənsubdur — صَالِحًا.',
    focus: ['رَجُلٌ', 'صَالِحٌ', 'ـًا'],
  ),
  Ex(
    'q54_02',
    ExKind.choice,
    label: 'Sifət: cins',
    promptAr: 'هَذِهِ مَدِينَةٌ ___.',
    tr: 'Bu, böyük bir şəhərdir.',
    options: ['كَبِيرَةٌ', 'كَبِيرٌ'],
    answer: 0,
    hint: 'مَدِينَةٌ qadın cinsindədir — sifət də qadın: كَبِيرَةٌ.',
    focus: ['مَدِينَةٌ', 'كَبِيرٌ', 'ة'],
  ),
  Ex(
    'q54_03',
    ExKind.ending,
    promptAr: 'هَذَا كِتَابٌ ___',
    tr: 'Bu, açıq-aydın bir kitabdır.',
    options: ['مُبِينٌ', 'مُبِينًا', 'مُبِينٍ'],
    answer: 0,
    hint: 'كِتَابٌ mərfudur — sifəti də mərfu: مُبِينٌ.',
    focus: ['كِتَابٌ', 'مُبِينٌ', 'ـٌ'],
  ),
  Ex(
    'q54_04',
    ExKind.ending,
    promptAr: 'لَهُمْ عَذَابٌ ___',
    tr: 'Onlar üçün ağrılı əzab var.',
    options: ['أَلِيمٌ', 'أَلِيمًا', 'أَلِيمٍ'],
    answer: 0,
    hint: 'عَذَابٌ mərfu və qeyri-müəyyəndir — أَلِيمٌ.',
    focus: ['أَلِيمٌ', 'ـٌ'],
  ),
  Ex(
    'q54_05',
    ExKind.listen,
    promptAr: 'اللَّهُ سَمِيعٌ بَصِيرٌ.',
    options: [
      'Allah eşidəndir, görəndir.',
      'Allah biləndir, hikmətlidir.',
      'Allah bağışlayandır, rəhmlidir.',
    ],
    answer: 0,
    focus: ['سَمِيعٌ', 'بَصِيرٌ'],
  ),
  Ex(
    'q54_06',
    ExKind.listen,
    promptAr: 'اللَّهُ عَلِيمٌ حَكِيمٌ.',
    options: [
      'Allah biləndir, hikmətlidir.',
      'Allah qüdrətlidir, rəhmlidir.',
      'Allah eşidəndir, görəndir.',
    ],
    answer: 0,
    focus: ['عَلِيمٌ', 'حَكِيمٌ'],
  ),
  Ex(
    'q54_07',
    ExKind.order,
    promptAz: 'Mən saleh bir kişi gördüm.',
    options: ['رَأَيْتُ', 'رَجُلًا', 'صَالِحًا', 'صَالِحٌ'],
    orderAnswer: 'رَأَيْتُ رَجُلًا صَالِحًا',
    hint: 'رَجُلًا mənsub olduğu üçün sifət də mənsubdur: صَالِحًا.',
    focus: ['رَجُلٌ', 'صَالِحٌ', 'ـًا'],
  ),
  Ex(
    'q54_08',
    ExKind.order,
    promptAz: 'Gözəl şəhər yaxındır.',
    options: ['الْمَدِينَةُ', 'الْجَمِيلَةُ', 'قَرِيبَةٌ', 'الْجَمِيلُ'],
    orderAnswer: 'الْمَدِينَةُ الْجَمِيلَةُ قَرِيبَةٌ',
    hint: 'Sifət də müəyyəndir və qadındır: الْمَدِينَةُ الْجَمِيلَةُ.',
    focus: ['مَدِينَةٌ', 'جَمِيلٌ', 'قَرِيبٌ', 'الـ'],
  ),
  Ex(
    'q54_09',
    ExKind.match,
    pairs: {
      'عَزِيزٌ': 'qüdrətli, əziz',
      'رَحِيمٌ': 'rəhmli',
      'سَمِيعٌ': 'eşidən',
      'بَصِيرٌ': 'görən',
    },
  ),
  Ex(
    'q54_10',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'açıq-aydın',
    options: ['مُبِينٌ', 'أَلِيمٌ', 'عَزِيزٌ'],
    answer: 0,
    hint: 'مُبِينٌ — açıq-aydın: كِتَابٌ مُبِينٌ.',
    focus: ['مُبِينٌ'],
  ),
  Ex(
    'q54_11',
    ExKind.choice,
    label: 'Sifət: müəyyənlik və hal',
    promptAr: 'ذَهَبْتُ إِلَى الْبَيْتِ ___.',
    tr: 'Mən böyük evə getdim.',
    options: ['الْكَبِيرِ', 'كَبِيرٍ'],
    answer: 0,
    hint: 'الْبَيْتِ müəyyən və məcrurdur; sifət də: الْكَبِيرِ.',
    focus: ['بَيْتٌ', 'كَبِيرٌ', 'الـ', 'ـِ'],
  ),
  Ex(
    'q54_12',
    ExKind.choice,
    label: 'Cansız cəmin sifəti',
    promptAr: 'فِي الْمَدِينَةِ بُيُوتٌ ___.',
    tr: 'Şəhərdə böyük evlər var.',
    options: ['كَبِيرَةٌ', 'كَبِيرٌ'],
    answer: 0,
    hint: 'Cansız cəm (بُيُوتٌ) üçün sifət tək qadın formasındadır: كَبِيرَةٌ.',
    focus: ['بَيْتٌ', 'كَبِيرٌ', 'ة'],
  ),
  Ex(
    'q54_13',
    ExKind.listen,
    promptAr: 'فِي الْمَدِينَةِ بُيُوتٌ كَبِيرَةٌ.',
    options: [
      'Şəhərdə böyük evlər var.',
      'Şəhər böyükdür.',
      'Evdə böyük şəhər var.',
    ],
    answer: 0,
    focus: ['مَدِينَةٌ', 'بَيْتٌ', 'كَبِيرٌ'],
  ),
  Ex(
    'q54_14',
    ExKind.ending,
    promptAr: 'الْوَلَدَانِ ___',
    tr: 'İki kiçik oğlan.',
    options: ['الصَّغِيرَانِ', 'الصَّغِيرُونَ', 'الصَّغِيرَةُ'],
    answer: 0,
    hint: 'İkilik isimin sifəti də ikilikdir: الصَّغِيرَانِ.',
    focus: ['وَلَدٌ', 'صَغِيرٌ', 'ـَانِ'],
  ),
  Ex(
    'q54_15',
    ExKind.match,
    pairs: {
      'عَلِيمٌ': 'hər şeyi bilən',
      'قَدِيرٌ': 'gücü hər şeyə çatan',
      'أَلِيمٌ': 'ağrılı, şiddətli',
      'مُبِينٌ': 'açıq-aydın',
    },
  ),
];
