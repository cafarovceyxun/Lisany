import '../course.dart';
import '../demo_data.dart';
import '../exercises.dart';
import '../levels/levels_b2_unit8.dart';

// Kitab 2 · Bölmə 8. Dərslər ümumi nömrə ilə saxlanır (Kitab 2 · Dərs 24 = n 47).
// Qrammatika mənbəyi: Şəkərov, qrammatika 1-2, II kitab 24–26-cı dərslər
// (s. 179–199).

// ─────────────────────────── Kitab 2 · Dərs 24 ───────────────────────────

const lesson47 = Lesson(
  n: 47,
  ar: 'الْأَعْدَادُ: ١١–٩٠',
  az: 'Mürəkkəb saylar (11–19) və onluqlar (20–90)',
  objectives: [
    '11–19: iki hissə, hər ikisi həmişə fəthəli (ـَ); sayılan isim TƏKDƏ və mənsubdur: أَحَدَ عَشَرَ كَوْكَبًا',
    'Təkliklər (3–9) sayılanın əks cinsindədir, عَشَرَ isə eyni cinsdədir; 11 və 12 hər iki hissədə eyni cinsdədir',
    'Onluqlar 20–90: ـُونَ (nasb/cərrdə ـِينَ), cinsə görə dəyişmir, sayılan isim təkdə və mənsubdur',
  ],
  diagram: ('أَحَدَ عَشَرَ', 'كَوْكَبًا', 'On bir ulduz'),
  diagramLabels: ('say (həmişə ـَ)', 'sayılan (təkdə, ـًا)'),
  structure:
      '3–10 sayları Kitab 1-dən tanışdır. 11–19 "mürəkkəb" saylardır: təklik və onluq bir söz kimi '
      'birləşir və hər iki hissə həmişə fəthə ilə bitir (hallanmır): أَحَدَ عَشَرَ، ثَلَاثَةَ عَشَرَ، '
      'تِسْعَةَ عَشَرَ. Yeganə istisna "12"-dir: اثْنَا عَشَرَ (nasb və cərrdə اثْنَيْ عَشَرَ). '
      'Cins qaydası: 3–9 təklikləri sayılanın əks cinsində olur, عَشَرَ isə eyni cinsdə: '
      'ثَلَاثَةَ عَشَرَ رَجُلًا, lakin ثَلَاثَ عَشْرَةَ امْرَأَةً (qadında عَشْرَةَ). Sayılan isim '
      '(təmyiz) təkdə və mənsubdur. Onluqlar 20–90 düzgün kişi cəmi kimi bitir: عِشْرُونَ، ثَلَاثُونَ، '
      'أَرْبَعُونَ (nasb və cərrdə عِشْرِينَ…); kişi və qadın sayılanla dəyişmir, sayılan yenə təkdə və '
      'mənsubdur: عِشْرُونَ رَجُلًا. مِائَةٌ və أَلْفٌ isə izafə qurur: sayılan təkdə və məcrurdur — '
      'مِائَةُ رَجُلٍ.',
  keyTitle: 'Saylar 11–90',
  keyWords: [
    ('أَحَدَ عَشَرَ', 'on bir', 'iki hissə də həmişə ـَ'),
    ('اثْنَا عَشَرَ', 'on iki', 'nasb və cərrdə اثْنَيْ عَشَرَ'),
    ('تِسْعَةَ عَشَرَ', 'on doqquz', 'təklik əks cinsdə'),
    ('عِشْرُونَ', 'iyirmi', 'nasb və cərrdə عِشْرِينَ'),
    ('مِائَةُ رَجُلٍ', 'yüz kişi', 'izafə: sayılan təkdə, məcrur'),
  ],
  examples: [
    Example(
      'ex47_01',
      'عِنْدِي أَحَدَ عَشَرَ كِتَابًا.',
      'Mənim on bir kitabım var.',
      'm',
    ),
    Example(
      'ex47_02',
      'فِي السَّنَةِ اثْنَا عَشَرَ شَهْرًا.',
      'İldə on iki ay var.',
      'f',
    ),
    Example(
      'ex47_03',
      'فِي الْفَصْلِ ثَلَاثَةَ عَشَرَ طَالِبًا.',
      'Sinifdə on üç şagird var.',
      'm',
    ),
    Example(
      'ex47_04',
      'فِي الْقَرْيَةِ خَمْسَ عَشْرَةَ شَجَرَةً.',
      'Kənddə on beş ağac var.',
      'f',
    ),
    Example(
      'ex47_05',
      'قَرَأْتُ سَبْعَةَ عَشَرَ كِتَابًا.',
      'On yeddi kitab oxudum.',
      'm',
    ),
    Example(
      'ex47_06',
      'فِي الْمَدِينَةِ ثَلَاثَ عَشْرَةَ مَدْرَسَةً.',
      'Şəhərdə on üç məktəb var.',
      'f',
    ),
    Example(
      'ex47_07',
      'فِي الْمَسْجِدِ عِشْرُونَ رَجُلًا.',
      'Məsciddə iyirmi kişi var.',
      'm',
    ),
    Example(
      'ex47_08',
      'رَأَيْتُ أَرْبَعِينَ رَجُلًا.',
      'Qırx kişi gördüm.',
      'f',
    ),
    Example(
      'ex47_09',
      'عِنْدِي ثَلَاثُونَ قَلَمًا.',
      'Mənim otuz qələmim var.',
      'm',
    ),
    Example(
      'ex47_10',
      'عِنْدَهُ مِائَةُ كِتَابٍ وَأَلْفُ قَلَمٍ.',
      'Onun yüz kitabı və min qələmi var.',
      'f',
    ),
  ],
  quranWord: 'أَحَدَ عَشَرَ',
  quranNote:
      '12:4-də أَحَدَ عَشَرَ iki hissəlidir, hər ikisi fəthəlidir; sayılan كَوْكَبًا təkdədir və '
      'mənsubdur (ـًا). 74:30-da تِسْعَةَ عَشَرَ — "on doqquz": təklik və onluq yenə fəthə ilə '
      'bitir, sayılan isim ayədə buraxılıb.',
  quranRefs: [QuranRef(12, 4, 'Yusuf', 7), QuranRef(74, 30, 'Muddəssir', 1)],
  vocab: [
    Vocab('lex:ahada_ashar', 'أَحَدَ عَشَرَ', 'on bir', 'أ ح د', 1),
    Vocab('lex:ithna_ashar', 'اثْنَا عَشَرَ', 'on iki', 'ث ن ي', 5),
    Vocab('lex:tisata_ashar', 'تِسْعَةَ عَشَرَ', 'on doqquz', 'ت س ع', 1),
    Vocab('lex:ishrun', 'عِشْرُونَ', 'iyirmi', 'ع ش ر', 4),
    Vocab('lex:thalathun', 'ثَلَاثُونَ', 'otuz', 'ث ل ث', 4),
    Vocab('lex:arbaun', 'أَرْبَعُونَ', 'qırx', 'ر ب ع', 5),
    Vocab('lex:mia', 'مِائَةٌ', 'yüz', 'م ء ي', 17),
    Vocab('lex:alf', 'أَلْفٌ', 'min', 'أ ل ف', 28, plural: 'آلَافٌ'),
  ],
  exercises: lesson47Exercises,
  level2: lesson47Level2,
  level3: lesson47Level3,
);

const lesson47Exercises = <Ex>[
  Ex(
    'q47_01',
    ExKind.choice,
    label: 'Sayılan isim',
    promptAr: 'عِنْدِي أَحَدَ عَشَرَ ___.',
    options: ['كِتَابًا', 'كِتَابٌ'],
    answer: 0,
    hint: '11–19-dan sonra sayılan isim təkdə və mənsubdur — كِتَابًا.',
    focus: ['أَحَدَ عَشَرَ', 'كِتَابٌ', 'ـًا'],
  ),
  Ex(
    'q47_02',
    ExKind.ending,
    promptAr: 'عِنْدِي ثَلَاثُونَ ___',
    options: ['قَلَمًا', 'قَلَمٌ', 'قَلَمٍ'],
    answer: 0,
    hint: 'Onluqdan sonra sayılan təkdə və mənsubdur — قَلَمًا.',
    focus: ['ثَلَاثُونَ', 'قَلَمٌ', 'ـًا'],
  ),
  Ex(
    'q47_03',
    ExKind.listen,
    promptAr: 'فِي السَّنَةِ اثْنَا عَشَرَ شَهْرًا.',
    options: [
      'İldə on iki ay var.',
      'İldə on bir ay var.',
      'Ayda on iki gün var.',
    ],
    answer: 0,
    focus: ['اثْنَا عَشَرَ', 'سَنَةٌ', 'شَهْرٌ'],
  ),
  Ex(
    'q47_04',
    ExKind.order,
    promptAz: 'Mənim iyirmi kitabım var.',
    options: ['عِنْدِي', 'عِشْرُونَ', 'كِتَابًا', 'كِتَابٌ'],
    orderAnswer: 'عِنْدِي عِشْرُونَ كِتَابًا',
    hint: 'Onluqdan sonra sayılan təkdə və mənsubdur.',
    focus: ['عِشْرُونَ', 'كِتَابٌ', 'ـًا'],
  ),
  Ex(
    'q47_05',
    ExKind.match,
    pairs: {
      'أَحَدَ عَشَرَ': 'on bir',
      'اثْنَا عَشَرَ': 'on iki',
      'تِسْعَةَ عَشَرَ': 'on doqquz',
      'عِشْرُونَ': 'iyirmi',
    },
  ),
  Ex(
    'q47_06',
    ExKind.choice,
    label: 'Qadın isimlə',
    promptAr: 'فِي الْقَرْيَةِ ___ شَجَرَةً.',
    options: ['خَمْسَ عَشْرَةَ', 'خَمْسَةَ عَشَرَ'],
    answer: 0,
    hint: 'شَجَرَةٌ qadın cinsindədir: təklik təcrid olunur (خَمْسَ), عَشْرَةَ qadın formasında.',
    focus: ['شَجَرَةٌ', 'خَمْسٌ', 'ة'],
  ),
  Ex(
    'q47_07',
    ExKind.ending,
    promptAr: 'رَأَيْتُ عِشْرِينَ ___',
    options: ['رَجُلًا', 'رَجُلٌ', 'رَجُلٍ'],
    answer: 0,
    hint: 'Sayılan isim həmişə təkdə və mənsubdur — رَجُلًا.',
    focus: ['عِشْرُونَ', 'رَجُلٌ', 'ـًا'],
  ),
  Ex(
    'q47_08',
    ExKind.listen,
    promptAr: 'فِي الْقَرْيَةِ مِائَةُ رَجُلٍ.',
    options: [
      'Kənddə yüz kişi var.',
      'Kənddə yüz qadın var.',
      'Kənddə on kişi var.',
    ],
    answer: 0,
    focus: ['مِائَةٌ', 'قَرْيَةٌ', 'رَجُلٌ'],
  ),
  Ex(
    'q47_09',
    ExKind.choice,
    label: 'Sayılan isim (təmyiz)',
    promptAr: 'فِي الْمَسْجِدِ ثَلَاثَةَ عَشَرَ ___.',
    options: ['رَجُلًا', 'رِجَالًا'],
    answer: 0,
    hint: '11–19-dan sonra sayılan cəmdə yox, təkdə olur.',
    focus: ['رَجُلٌ', 'مَسْجِدٌ', 'ـًا'],
  ),
  Ex(
    'q47_10',
    ExKind.order,
    promptAz: 'Mənim on iki kitabım var.',
    options: ['عِنْدِي', 'اثْنَا', 'عَشَرَ', 'كِتَابًا', 'كِتَابٌ'],
    orderAnswer: 'عِنْدِي اثْنَا عَشَرَ كِتَابًا',
    hint: '12 mübtədadır — اثْنَا عَشَرَ; sayılan təkdə, mənsub.',
    focus: ['اثْنَا عَشَرَ', 'كِتَابٌ'],
  ),
  Ex(
    'q47_11',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'otuz',
    options: ['ثَلَاثُونَ', 'أَرْبَعُونَ', 'عِشْرُونَ'],
    answer: 0,
    hint: 'ثَلَاثَةٌ (3) + ـُونَ = ثَلَاثُونَ (30).',
    focus: ['ثَلَاثُونَ', 'أَرْبَعُونَ', 'عِشْرُونَ'],
  ),
  Ex(
    'q47_12',
    ExKind.ending,
    promptAr: 'فِي السَّنَةِ اثْنَا عَشَرَ ___',
    options: ['شَهْرًا', 'شَهْرٌ', 'شَهْرٍ'],
    answer: 0,
    hint: 'Sayılan təkdə və mənsubdur — شَهْرًا.',
    focus: ['اثْنَا عَشَرَ', 'شَهْرٌ', 'ـًا'],
  ),
  Ex(
    'q47_13',
    ExKind.listen,
    promptAr: 'عِنْدِي ثَلَاثُونَ قَلَمًا.',
    options: [
      'Mənim otuz qələmim var.',
      'Mənim üç qələmim var.',
      'Mənim on üç qələmim var.',
    ],
    answer: 0,
    focus: ['ثَلَاثُونَ', 'قَلَمٌ'],
  ),
  Ex(
    'q47_14',
    ExKind.choice,
    label: 'Qadın isimlə',
    promptAr: 'فِي الْبَلَدِ ثَلَاثَ عَشْرَةَ ___.',
    options: ['قَرْيَةً', 'قَرْيَةٌ'],
    answer: 0,
    hint: 'Sayılan təkdə və mənsubdur — قَرْيَةً.',
    focus: ['قَرْيَةٌ', 'ثَلَاثٌ', 'ـًا'],
  ),
  Ex(
    'q47_15',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'on doqquz',
    options: ['تِسْعَةَ عَشَرَ', 'ثَلَاثَةَ عَشَرَ', 'عِشْرُونَ'],
    answer: 0,
    hint: 'تِسْعَةٌ (9) + عَشَرَ (10) = 19.',
    focus: ['تِسْعَةَ عَشَرَ', 'تِسْعَةٌ'],
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 25 ───────────────────────────

const lesson48 = Lesson(
  n: 48,
  ar: 'يَكُونُ وَمَا زَالَ',
  az: 'كَانَ-ın zamanları, مَا زَالَ və أَصْبَحَ',
  objectives: [
    'كَانَ-ın muzarisi يَكُونُ ("olur, olacaq") və əmri كُنْ ("ol"): ismi mərfu, xəbəri mənsub',
    'كَانَ + muzari — keçmişdə təkrarlanan hərəkət: كُنْتُ أَقْرَأُ ("oxuyardım")',
    'مَا زَالَ ("hələ də") və أَصْبَحَ ("oldu") eyni qaydadadır; أَبٌ və أَخٌ izafədə xüsusi hallanır',
  ],
  diagram: ('مَا زَالَ الْبَيْتُ', 'كَبِيرًا', 'Ev hələ də böyükdür.'),
  diagramLabels: ('مَا زَالَ + ismi (ـُ)', 'xəbəri (ـًا)'),
  structure:
      'Kitab 2 · Dərs 7-də كَانَ-ın qaydasını öyrəndin: ismi mərfu, xəbəri mənsub. İndi onun digər formaları: '
      'muzari يَكُونُ ("olur, olacaq") və əmr كُنْ ("ol"). كَانَ-dan sonra muzari fel gələndə '
      'hərəkətin keçmişdə təkrar-təkrar olduğunu bildirir: كُنْتُ أَقْرَأُ — oxuyardım. Şəxslərdə '
      'keçmiş zaman sonluqlarını qəbul edir: كُنْتُ، كُنْتَ، كُنْتِ، كُنَّا، كُنْتُمْ، كَانُوا. '
      'مَا زَالَ ("hələ də", mənfi formada لَا يَزَالُ) və أَصْبَحَ ("oldu") كَانَ kimi işləyir: '
      'ismi mərfu, xəbəri mənsub. Altı isimdən أَبٌ və أَخٌ izafədə xüsusi hallanır: mərfu أَبُو، أَخُو; '
      'mənsub أَبَا، أَخَا; məcrur أَبِي، أَخِي (جَاءَ أَبُوكَ، رَأَيْتُ أَبَاكَ، ذَهَبْتُ إِلَى أَبِيكَ).',
  keyTitle: 'كَانَ və bacıları',
  keyWords: [
    ('يَكُونُ', 'olur, olacaq', 'كَانَ-ın muzarisi'),
    ('كُنْ', 'ol', 'əmr'),
    ('كُنْتُ أَقْرَأُ', 'oxuyardım', 'كَانَ + muzari: təkrar'),
    ('مَا زَالَ', 'hələ də', 'ismi ـُ, xəbəri ـًا'),
    ('أَصْبَحَ', 'oldu', 'ismi ـُ, xəbəri ـًا'),
  ],
  examples: [
    Example(
      'ex48_01',
      'يَكُونُ الْمُؤْمِنُ صَادِقًا.',
      'Mömin doğru danışan olur.',
      'm',
    ),
    Example(
      'ex48_02',
      'كُنْ صَادِقًا فِي كُلِّ حَالٍ.',
      'Hər halda doğru danışan ol.',
      'f',
    ),
    Example(
      'ex48_03',
      'كُنْتُ أَقْرَأُ الْكِتَابَ فِي الْمَسْجِدِ.',
      'Kitabı məsciddə oxuyardım.',
      'm',
    ),
    Example(
      'ex48_04',
      'كَانَ أَخِي يَذْهَبُ إِلَى السُّوقِ.',
      'Qardaşım bazara gedərdi.',
      'f',
    ),
    Example(
      'ex48_05',
      'كُنَّا نَسْكُنُ فِي قَرْيَةٍ قَرِيبَةٍ.',
      'Yaxın bir kənddə yaşayardıq.',
      'm',
    ),
    Example(
      'ex48_06',
      'مَا زَالَ الْبَيْتُ كَبِيرًا.',
      'Ev hələ də böyükdür.',
      'f',
    ),
    Example(
      'ex48_07',
      'مَا زَالَ أَخِي مَرِيضًا.',
      'Qardaşım hələ də xəstədir.',
      'm',
    ),
    Example(
      'ex48_08',
      'لَا يَزَالُ الْوَلَدُ صَغِيرًا.',
      'Oğlan hələ də balacadır.',
      'f',
    ),
    Example('ex48_09', 'أَصْبَحَ الرَّجُلُ غَنِيًّا.', 'Kişi varlı oldu.', 'm'),
    Example(
      'ex48_10',
      'رَأَيْتُ أَبَاكَ وَأَخَاكَ فِي الْمَسْجِدِ.',
      'Atanı və qardaşını məsciddə gördüm.',
      'f',
    ),
  ],
  quranWord: 'يَكُونُ',
  quranNote:
      '101:4-də يَكُونُ-dan sonra ism mərfudur (ـُ), xəbər isə كَـ ilə başlayan ifadədir. '
      '26:75-də كُنتُمْ تَعْبُدُونَ — كَانَ + muzari: keçmişdə davamlı, təkrarlanan əməl '
      '("ibadət edirdiniz").',
  quranRefs: [QuranRef(101, 4, 'Qariə', 1), QuranRef(26, 75, 'Şüəra', 3)],
  vocab: [
    Vocab('lex:yakunu', 'يَكُونُ', 'olur, olacaq', 'ك و ن', 150),
    Vocab('lex:kun', 'كُنْ', 'ol', 'ك و ن', 25),
    Vocab('lex:kuntum', 'كُنْتُمْ', 'idiniz', 'ك و ن', 100),
    Vocab('lex:ma_zala', 'مَا زَالَ', 'hələ də', 'ز و ل', 8),
    Vocab('lex:asbaha', 'أَصْبَحَ', 'oldu, sabaha çıxdı', 'ص ب ح', 25),
    Vocab('lex:yamur', 'يَأْمُرُ', 'əmr edir', 'أ م ر', 40),
    Vocab('lex:turab', 'تُرَابٌ', 'torpaq, toz', 'ت ر ب', 17),
    Vocab('lex:said', 'سَعِيدٌ', 'xoşbəxt', 'س ع د', 2),
  ],
  exercises: lesson48Exercises,
  level2: lesson48Level2,
  level3: lesson48Level3,
);

const lesson48Exercises = <Ex>[
  Ex(
    'q48_01',
    ExKind.choice,
    label: 'يَكُونُ-in xəbəri',
    promptAr: 'يَكُونُ الْمُؤْمِنُ ___.',
    options: ['صَادِقًا', 'صَادِقٌ'],
    answer: 0,
    hint: 'كَانَ kimi يَكُونُ-in da xəbəri mənsubdur — صَادِقًا.',
    focus: ['يَكُونُ', 'مُؤْمِنٌ', 'ـًا'],
  ),
  Ex(
    'q48_02',
    ExKind.ending,
    promptAr: 'مَا زَالَ الْبَيْتُ ___',
    options: ['كَبِيرًا', 'كَبِيرٌ', 'كَبِيرٍ'],
    answer: 0,
    hint: 'مَا زَالَ-ın xəbəri mənsubdur — كَبِيرًا.',
    focus: ['مَا زَالَ', 'بَيْتٌ', 'كَبِيرٌ'],
  ),
  Ex(
    'q48_03',
    ExKind.listen,
    promptAr: 'مَا زَالَ أَخِي مَرِيضًا.',
    options: [
      'Qardaşım hələ də xəstədir.',
      'Qardaşım xəstə idi.',
      'Qardaşım sağaldı.',
    ],
    answer: 0,
    focus: ['مَا زَالَ', 'أَخٌ', 'مَرِيضٌ'],
  ),
  Ex(
    'q48_04',
    ExKind.order,
    promptAz: 'Doğru danışan ol.',
    options: ['كُنْ', 'صَادِقًا', 'صَادِقٌ'],
    orderAnswer: 'كُنْ صَادِقًا',
    hint: 'كُنْ — əmr; xəbər mənsubdur.',
    focus: ['كُنْ', 'صَادِقٌ', 'ـًا'],
  ),
  Ex(
    'q48_05',
    ExKind.match,
    pairs: {
      'يَكُونُ': 'olur, olacaq',
      'كُنْ': 'ol',
      'مَا زَالَ': 'hələ də',
      'أَصْبَحَ': 'oldu, sabaha çıxdı',
    },
  ),
  Ex(
    'q48_06',
    ExKind.choice,
    label: '"Ol" mənasında əmr',
    promptAr: '___ صَادِقًا.',
    options: ['كُنْ', 'يَكُونُ'],
    answer: 0,
    hint: 'كُنْ — "ol" (əmr); يَكُونُ — "olur" (xəbər).',
    focus: ['كُنْ', 'صَادِقٌ'],
  ),
  Ex(
    'q48_07',
    ExKind.ending,
    promptAr: 'أَصْبَحَ الرَّجُلُ ___',
    options: ['غَنِيًّا', 'غَنِيٌّ', 'غَنِيٍّ'],
    answer: 0,
    hint: 'أَصْبَحَ-ın xəbəri mənsubdur — غَنِيًّا.',
    focus: ['أَصْبَحَ', 'رَجُلٌ', 'غَنِيٌّ'],
  ),
  Ex(
    'q48_08',
    ExKind.listen,
    promptAr: 'كُنْتُ أَقْرَأُ الْكِتَابَ فِي الْمَسْجِدِ.',
    options: [
      'Kitabı məsciddə oxuyardım.',
      'Kitabı məsciddə oxudum.',
      'Kitab məsciddədir.',
    ],
    answer: 0,
    focus: ['يَكُونُ', 'كِتَابٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q48_09',
    ExKind.choice,
    label: '"Gedərdi" mənasında',
    promptAr: 'كَانَ أَخِي ___ إِلَى السُّوقِ.',
    options: ['يَذْهَبُ', 'اذْهَبْ'],
    answer: 0,
    hint: 'كَانَ + muzari — keçmişdə təkrarlanan hərəkət: يَذْهَبُ.',
    focus: ['يَكُونُ', 'أَخٌ', 'سُوقٌ'],
  ),
  Ex(
    'q48_10',
    ExKind.order,
    promptAz: 'Kitabı oxuyardım.',
    options: ['كُنْتُ', 'أَقْرَأُ', 'الْكِتَابَ', 'قَرَأْتُ', 'الْكِتَابُ'],
    orderAnswer: 'كُنْتُ أَقْرَأُ الْكِتَابَ',
    hint: 'كُنْتُ + muzari = oxuyardım.',
    focus: ['يَكُونُ', 'كِتَابٌ', 'ـَ'],
  ),
  Ex(
    'q48_11',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'hələ də',
    options: ['مَا زَالَ', 'أَصْبَحَ', 'يَكُونُ'],
    answer: 0,
    hint: 'مَا زَالَ — xəbərin davam etdiyini bildirir.',
    focus: ['مَا زَالَ', 'أَصْبَحَ', 'يَكُونُ'],
  ),
  Ex(
    'q48_12',
    ExKind.choice,
    label: 'مَا زَالَ-ın ismi',
    promptAr: 'مَا زَالَ ___ كَبِيرًا.',
    options: ['الْبَيْتُ', 'الْبَيْتَ'],
    answer: 0,
    hint: 'كَانَ-ın bacılarında ism mərfu qalır — الْبَيْتُ.',
    focus: ['مَا زَالَ', 'بَيْتٌ', 'ـُ'],
  ),
  Ex(
    'q48_13',
    ExKind.ending,
    promptAr: 'لَا يَزَالُ الْوَلَدُ ___',
    options: ['صَغِيرًا', 'صَغِيرٌ', 'صَغِيرٍ'],
    answer: 0,
    hint: 'لَا يَزَالُ — مَا زَالَ-ın muzari mənfi forması; xəbər mənsubdur.',
    focus: ['مَا زَالَ', 'وَلَدٌ', 'صَغِيرٌ'],
  ),
  Ex(
    'q48_14',
    ExKind.listen,
    promptAr: 'أَصْبَحَ الرَّجُلُ غَنِيًّا.',
    options: ['Kişi varlı oldu.', 'Kişi kasıb oldu.', 'Kişi varlıdır.'],
    answer: 0,
    focus: ['أَصْبَحَ', 'رَجُلٌ', 'غَنِيٌّ'],
  ),
  Ex(
    'q48_15',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: 'oldu, sabaha çıxdı',
    options: ['أَصْبَحَ', 'مَا زَالَ', 'كُنْ'],
    answer: 0,
    hint: 'أَصْبَحَ — keçid bildirir: أَصْبَحَ الرَّجُلُ غَنِيًّا.',
    focus: ['أَصْبَحَ'],
  ),
];

// ─────────────────────────── Kitab 2 · Dərs 26 ───────────────────────────

const lesson49 = Lesson(
  n: 49,
  ar: 'الْفِعْلُ الْمَهْمُوزُ وَالْمِثَالُ',
  az: 'Fel növləri: məhmuz və misal',
  objectives: [
    'Səlim fel (ذَهَبَ — يَذْهَبُ) kök hərflərini dəyişmir; kökündə həmzə, zəif hərf və ya qoşa hərf olan fel qeyri-səlimdir',
    'Məhmuz fel (kökündə həmzə): أَخَذَ — يَأْخُذُ، سَأَلَ — يَسْأَلُ، قَرَأَ — يَقْرَأُ',
    'Misal fel (1-ci kök hərfi و): وَجَدَ — يَجِدُ، وَعَدَ — يَعِدُ; muzaridə و düşür',
  ],
  diagram: ('يَجِدُ الرَّجُلُ', 'الْمِفْتَاحَ', 'Kişi açarı tapır.'),
  diagramLabels: ('misal fel: muzaridə و düşüb', 'tamamlıq (ـَ)'),
  structure:
      'Fellər kök hərflərinə görə iki yerə bölünür. Səlim fel — kökündə həmzə, zəif hərf (و، ي، ا) '
      'və ya qoşa eyni hərf olmayan fel: ذَهَبَ — يَذْهَبُ, kök hərfləri heç vaxt dəyişmir. '
      'Qeyri-səlim fellər hallananda dəyişir; bu dərsdə iki növü var. Məhmuz — kökündə həmzə olan '
      'fel: أَخَذَ، سَأَلَ، قَرَأَ، بَدَأَ. Muzarisi adi qaydadadır: يَأْخُذُ، يَسْأَلُ، يَقْرَأُ، يَبْدَأُ. '
      'Misal — birinci kök hərfi و olan fel: وَجَدَ، وَعَدَ، وَصَلَ، وَضَعَ. Keçmişdə dəyişmir, amma '
      'muzaridə و düşür: وَجَدَ — يَجِدُ (يَوْجِدُ yox), وَعَدَ — يَعِدُ, وَصَلَ — يَصِلُ. Qayda belədir: '
      'و, ي ilə kəsrə arasında düşür; əmrdə də düşür: صِلْ. وَضَعَ — يَضَعُ-də ع boğaz hərfi olduğu '
      'üçün fəthə gəlir, amma و yenə düşür. Orta və son kökdə zəif hərfli fellər sonrakı dərslərdədir.',
  keyTitle: 'Məhmuz və misal fellər',
  keyWords: [
    ('يَأْخُذُ', 'alır, götürür', 'məhmuz: أَخَذَ'),
    ('يَسْأَلُ', 'soruşur', 'məhmuz: سَأَلَ'),
    ('يَجِدُ', 'tapır', 'misal: وَجَدَ, و düşüb'),
    ('يَعِدُ', 'vəd edir', 'misal: وَعَدَ, و düşüb'),
    ('يَضَعُ', 'qoyur', 'وَضَعَ: fəthə, amma و düşüb'),
  ],
  examples: [
    Example(
      'ex49_01',
      'أَخَذَ الرَّجُلُ الْكِتَابَ.',
      'Kişi kitabı götürdü.',
      'm',
    ),
    Example(
      'ex49_02',
      'يَأْخُذُ الْوَلَدُ الْقَلَمَ.',
      'Oğlan qələmi götürür.',
      'f',
    ),
    Example(
      'ex49_03',
      'سَأَلَ الْوَلَدُ أَبَاهُ.',
      'Oğlan atasından soruşdu.',
      'm',
    ),
    Example(
      'ex49_04',
      'يَسْأَلُ الرَّجُلُ عَنِ الطَّرِيقِ.',
      'Kişi yol haqqında soruşur.',
      'f',
    ),
    Example(
      'ex49_05',
      'يَقْرَأُ الْوَلَدُ الْكِتَابَ فِي الْبَيْتِ.',
      'Oğlan kitabı evdə oxuyur.',
      'm',
    ),
    Example(
      'ex49_06',
      'وَجَدَ الرَّجُلُ الْمِفْتَاحَ.',
      'Kişi açarı tapdı.',
      'f',
    ),
    Example(
      'ex49_07',
      'لَا يَجِدُ الْوَلَدُ الْمِفْتَاحَ.',
      'Oğlan açarı tapmır.',
      'm',
    ),
    Example(
      'ex49_08',
      'يَعِدُ الرَّجُلُ ابْنَهُ بِكِتَابٍ جَدِيدٍ.',
      'Kişi oğluna yeni kitab vəd edir.',
      'f',
    ),
    Example('ex49_09', 'بَدَأَتِ الصَّلَاةُ.', 'Namaz başladı.', 'm'),
    Example(
      'ex49_10',
      'وَصَلَ الرَّجُلُ إِلَى الْمَدِينَةِ.',
      'Kişi şəhərə çatdı.',
      'f',
    ),
  ],
  quranWord: 'يَسْأَلُ / وَرِثَ',
  quranNote:
      '70:10-da يَسْـَٔلُ məhmuz feldir (kök: س أ ل), muzarisi adi qaydadadır. 27:16-da وَوَرِثَ '
      'misal feldir (kök: و ر ث): keçmiş zamanda و yerində qalır, muzaridə isə düşür — يَرِثُ.',
  quranRefs: [QuranRef(70, 10, 'Məaric', 1), QuranRef(27, 16, 'Nəml', 0)],
  vocab: [
    Vocab('lex:amara', 'أَمَرَ', 'əmr etdi', 'أ م ر', 100),
    Vocab('lex:adhina', 'أَذِنَ', 'icazə verdi', 'أ ذ ن', 15),
    Vocab('lex:bada_a', 'بَدَأَ', 'başladı', 'ب د أ', 15),
    Vocab('lex:waada', 'وَعَدَ', 'vəd etdi', 'و ع د', 110),
    Vocab('lex:wasala', 'وَصَلَ', 'çatdı, bağladı', 'و ص ل', 8),
    Vocab('lex:wadaa', 'وَضَعَ', 'qoydu', 'و ض ع', 25),
    Vocab('lex:waritha', 'وَرِثَ', 'miras aldı', 'و ر ث', 25),
    Vocab('lex:wahaba', 'وَهَبَ', 'bağışladı', 'و ه ب', 20),
  ],
  exercises: lesson49Exercises,
  level2: lesson49Level2,
  level3: lesson49Level3,
);

const lesson49Exercises = <Ex>[
  Ex(
    'q49_01',
    ExKind.pick,
    label: 'Muzarisini seç',
    promptAr: 'أَخَذَ',
    options: ['يَأْخُذُ', 'يَخُذُ', 'يَأْخَذُ'],
    answer: 0,
    hint: 'Məhmuz fel adi qaydada hallanır: أَخَذَ — يَأْخُذُ.',
    focus: ['أَخَذَ'],
  ),
  Ex(
    'q49_02',
    ExKind.choice,
    promptAr: 'قَرَأَ الْوَلَدُ ___.',
    options: ['الْكِتَابَ', 'الْكِتَابُ'],
    answer: 0,
    hint: 'Tamamlıq mənsubdur — الْكِتَابَ.',
    focus: ['قَرَأَ', 'كِتَابٌ', 'ـَ'],
  ),
  Ex(
    'q49_03',
    ExKind.ending,
    promptAr: 'سَأَلَ الْوَلَدُ ___',
    options: ['أَبَاهُ', 'أَبُوهُ', 'أَبِيهِ'],
    answer: 0,
    hint: 'Tamamlıq mənsubdur; أَبٌ nasbda أَبَا olur.',
    focus: ['سَأَلَ', 'أَبٌ', 'وَلَدٌ'],
  ),
  Ex(
    'q49_04',
    ExKind.listen,
    promptAr: 'أَخَذَ الرَّجُلُ الْكِتَابَ.',
    options: [
      'Kişi kitabı götürdü.',
      'Kişi kitabı oxudu.',
      'Kişi kitabı tapdı.',
    ],
    answer: 0,
    focus: ['أَخَذَ', 'رَجُلٌ', 'كِتَابٌ'],
  ),
  Ex(
    'q49_05',
    ExKind.order,
    promptAz: 'Mən açarı tapdım.',
    options: ['وَجَدْتُ', 'الْمِفْتَاحَ', 'الْمِفْتَاحُ', 'وَجَدَ'],
    orderAnswer: 'وَجَدْتُ الْمِفْتَاحَ',
    hint: 'وَجَدَ + تُ = وَجَدْتُ (mən tapdım).',
    focus: ['وَجَدَ', 'مِفْتَاحٌ'],
  ),
  Ex(
    'q49_06',
    ExKind.match,
    pairs: {
      'أَخَذَ': 'aldı, götürdü',
      'سَأَلَ': 'soruşdu',
      'وَجَدَ': 'tapdı',
      'وَعَدَ': 'vəd etdi',
    },
  ),
  Ex(
    'q49_07',
    ExKind.choice,
    label: 'Misal fel: muzari',
    promptAr: 'لَا ___ الْوَلَدُ الْمِفْتَاحَ.',
    options: ['يَجِدُ', 'يَوْجِدُ'],
    answer: 0,
    hint: 'Misal fel muzaridə و-nu itirir: وَجَدَ — يَجِدُ.',
    focus: ['وَجَدَ', 'مِفْتَاحٌ', 'لَا'],
  ),
  Ex(
    'q49_08',
    ExKind.ending,
    promptAr: 'وَجَدَ الرَّجُلُ ___',
    options: ['الْمِفْتَاحَ', 'الْمِفْتَاحُ', 'الْمِفْتَاحِ'],
    answer: 0,
    hint: 'Tamamlıq mənsubdur — الْمِفْتَاحَ.',
    focus: ['وَجَدَ', 'مِفْتَاحٌ', 'ـَ'],
  ),
  Ex(
    'q49_09',
    ExKind.listen,
    promptAr: 'يَسْأَلُ الرَّجُلُ عَنِ الطَّرِيقِ.',
    options: [
      'Kişi yol haqqında soruşur.',
      'Kişi yolu tapır.',
      'Kişi yola çıxdı.',
    ],
    answer: 0,
    focus: ['سَأَلَ', 'رَجُلٌ', 'طَرِيقٌ'],
  ),
  Ex(
    'q49_10',
    ExKind.pick,
    label: 'Muzarisini seç',
    promptAr: 'وَعَدَ',
    options: ['يَعِدُ', 'يَوْعِدُ', 'يَوْعَدُ'],
    answer: 0,
    hint: 'وَعَدَ — يَعِدُ: و ي ilə kəsrə arasında düşür.',
    focus: ['وَعَدَ'],
  ),
  Ex(
    'q49_11',
    ExKind.pick,
    label: 'Məhmuz feli seç',
    promptAz: 'Kökündə həmzə olan fel',
    options: ['سَأَلَ', 'وَجَدَ', 'ذَهَبَ'],
    answer: 0,
    hint: 'سَأَلَ — kök: س أ ل (həmzə var). وَجَدَ misal, ذَهَبَ səlimdir.',
    focus: ['سَأَلَ', 'وَجَدَ', 'ذَهَبَ'],
  ),
  Ex(
    'q49_12',
    ExKind.ending,
    promptAr: 'وَصَلَ الرَّجُلُ إِلَى ___',
    options: ['الْمَدِينَةِ', 'الْمَدِينَةُ', 'الْمَدِينَةَ'],
    answer: 0,
    hint: 'إِلَى-dən sonra isim məcrurdur — الْمَدِينَةِ.',
    focus: ['وَصَلَ', 'مَدِينَةٌ', 'إِلَى'],
  ),
  Ex(
    'q49_13',
    ExKind.listen,
    promptAr: 'بَدَأَتِ الصَّلَاةُ.',
    options: ['Namaz başladı.', 'Namaz bitdi.', 'Namaza getdi.'],
    answer: 0,
    focus: ['بَدَأَ', 'صَلَاةٌ', 'ة'],
  ),
  Ex(
    'q49_14',
    ExKind.order,
    promptAz: 'Qardaşımdan soruşdum.',
    options: ['سَأَلْتُ', 'أَخِي', 'أَخُو'],
    orderAnswer: 'سَأَلْتُ أَخِي',
    hint: 'سَأَلَ + تُ = سَأَلْتُ.',
    focus: ['سَأَلَ', 'أَخٌ'],
  ),
  Ex(
    'q49_15',
    ExKind.choice,
    label: 'Qadın fail',
    promptAr: '___ الصَّلَاةُ.',
    options: ['بَدَأَتِ', 'بَدَأَ'],
    answer: 0,
    hint: 'Fail qadındır (الصَّلَاةُ) — felə ت əlavə olunur.',
    focus: ['بَدَأَ', 'صَلَاةٌ', 'ة'],
  ),
];
