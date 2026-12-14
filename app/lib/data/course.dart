import 'demo_data.dart';
import 'exercises.dart';
import 'levels/levels_unit1.dart';
import 'lessons/unit2.dart';
import 'lessons/unit3.dart';
import 'lessons/unit4.dart';
import 'lessons/unit5.dart';
import 'lessons/unit6.dart';
import 'lessons/unit7.dart';
import 'lessons/b2_unit1.dart';
import 'lessons/b2_unit2.dart';
import 'lessons/b2_unit3.dart';
import 'lessons/b2_unit4.dart';
import 'lessons/b2_unit5.dart';
import 'lessons/b2_unit6.dart';
import 'lessons/b2_unit7.dart';
import 'lessons/b2_unit8.dart';
import 'lessons/b2_unit9.dart';
import 'lessons/b2_unit10.dart';
import 'lessons/b3_unit1.dart';
import 'lessons/b3_unit2.dart';
import 'lessons/b3_unit3.dart';
import 'lessons/b3_unit4.dart';
import 'lessons/b3_unit5.dart';
import 'lessons/b4_unit1.dart';
import 'lessons/b4_unit2.dart';
import 'lessons/b4_unit3.dart';
import 'lessons/b4_unit4.dart';
import 'lessons/b4_unit5.dart';
import 'vocab_images.dart';

export 'lessons/unit2.dart';
export 'lessons/unit3.dart';
export 'lessons/unit4.dart';
export 'lessons/unit5.dart';
export 'lessons/unit6.dart';
export 'lessons/unit7.dart';
export 'lessons/b2_unit1.dart';
export 'lessons/b2_unit2.dart';
export 'lessons/b2_unit3.dart';
export 'lessons/b2_unit4.dart';
export 'lessons/b2_unit5.dart';
export 'lessons/b2_unit6.dart';
export 'lessons/b2_unit7.dart';
export 'lessons/b2_unit8.dart';
export 'lessons/b2_unit9.dart';
export 'lessons/b2_unit10.dart';
export 'lessons/b3_unit1.dart';
export 'lessons/b3_unit2.dart';
export 'lessons/b3_unit3.dart';
export 'lessons/b3_unit4.dart';
export 'lessons/b3_unit5.dart';
export 'lessons/b4_unit1.dart';
export 'lessons/b4_unit2.dart';
export 'lessons/b4_unit3.dart';
export 'lessons/b4_unit4.dart';
export 'lessons/b4_unit5.dart';

/// Bir dərsin bütün məzmunu. Cümlələr orijinaldır (plan: Yol B), sözlər
/// Quranda işlənən sözlərdən seçilir. Quran mətni burada YAZILMIR — yalnız
/// surə:ayə istinadı (mətn Tanzil paketindən gəlir).
class Lesson {
  final int n;
  final String ar, az;
  final List<String> objectives;

  /// Quruluş sxemi: (1-ci hissə, 2-ci hissə, tərcümə).
  final (String, String, String) diagram;

  /// Quruluş sxeminin alt etiketləri (default: mübtəda / xəbər).
  final (String, String) diagramLabels;
  final String structure;

  /// İzah səhifəsindəki açar sözlər cədvəli: (ərəbcə, məna, qeyd).
  final String keyTitle;
  final List<(String, String, String)> keyWords;

  final List<Example> examples;

  /// "Quranda" səhifəsində vurğulanan söz.
  final String quranWord;

  /// "Quranda" səhifəsində ayələrdən əvvəl göstərilən dil qeydi (opsional).
  final String? quranNote;
  final List<QuranRef> quranRefs;
  final List<Vocab> vocab;

  /// 1-ci səviyyə (tanışlıq) — bitəndə dərs bitmiş sayılır.
  final List<Ex> exercises;

  /// 2-ci (məşq), 3-cü (çətin), 4-cü (möhkəmləndirmə) və 5-ci (ustalıq)
  /// səviyyə — istəyə bağlı möhkəmləndirmə.
  final List<Ex> level2, level3, level4, level5;

  const Lesson({
    required this.n,
    required this.ar,
    required this.az,
    required this.objectives,
    required this.diagram,
    this.diagramLabels = const ('mübtəda', 'xəbər'),
    required this.structure,
    required this.keyTitle,
    required this.keyWords,
    required this.examples,
    required this.quranWord,
    this.quranNote,
    required this.quranRefs,
    required this.vocab,
    required this.exercises,
    required this.level2,
    required this.level3,
    this.level4 = const [],
    this.level5 = const [],
  });

  /// Səviyyə sayı. Növbəti dərs `AppState.unlockLevel`-ci səviyyə
  /// səhvsiz keçiləndə açılır.
  static const levelCount = 5;

  /// [level] (1..5) səviyyəsinin təmrinləri.
  List<Ex> levelExercises(int level) => switch (level) {
    2 => level2,
    3 => level3,
    4 => level4,
    5 => level5,
    _ => exercises,
  };

  /// Səviyyənin məzmunu hazırdır? (4–5-ci səviyyə dərs-dərs doldurulur.)
  bool hasLevel(int level) => levelExercises(level).isNotEmpty;

  /// Ekrandakı ad: "Dərs 5" və ya "Kitab 2 · Dərs 1" (bax: [lessonLabel]).
  String get label => lessonLabel(n);

  /// Bütün səviyyələrin təmrinləri (təkrar bankı, səhvlər, səs siyahısı üçün).
  List<Ex> get allExercises => [
    ...exercises,
    ...level2,
    ...level3,
    ...level4,
    ...level5,
  ];
}

/// Hazır dərslər ardıcıllıqla: Kitab 1 — 23 dərs, Kitab 2 — n 24–54,
/// Kitab 3 — n 55–71, Kitab 4 — n 72–88 (bax: [bookFirstLesson]).
const course = <Lesson>[
  lesson1,
  lesson2,
  lesson3,
  lesson4,
  lesson5,
  lesson6,
  lesson7,
  lesson8,
  lesson9,
  lesson10,
  lesson11,
  lesson12,
  lesson13,
  lesson14,
  lesson15,
  lesson16,
  lesson17,
  lesson18,
  lesson19,
  lesson20,
  lesson21,
  lesson22,
  lesson23,
  // Kitab 2
  lesson24,
  lesson25,
  lesson26,
  lesson27,
  lesson28,
  lesson29,
  lesson30,
  lesson31,
  lesson32,
  lesson33,
  lesson34,
  lesson35,
  lesson36,
  lesson37,
  lesson38,
  lesson39,
  lesson40,
  lesson41,
  lesson42,
  lesson43,
  lesson44,
  lesson45,
  lesson46,
  lesson47,
  lesson48,
  lesson49,
  lesson50,
  lesson51,
  lesson52,
  lesson53,
  lesson54,
  // Kitab 3
  lesson55,
  lesson56,
  lesson57,
  lesson58,
  lesson59,
  lesson60,
  lesson61,
  lesson62,
  lesson63,
  lesson64,
  lesson65,
  lesson66,
  lesson67,
  lesson68,
  lesson69,
  lesson70,
  lesson71,
  // Kitab 4
  lesson72,
  lesson73,
  lesson74,
  lesson75,
  lesson76,
  lesson77,
  lesson78,
  lesson79,
  lesson80,
  lesson81,
  lesson82,
  lesson83,
  lesson84,
  lesson85,
  lesson86,
  lesson87,
  lesson88,
];

Lesson? lessonByN(int n) {
  for (final l in course) {
    if (l.n == n) return l;
  }
  return null;
}

/// Bütün dərslərin sözləri (təkrarsız, dərs ardıcıllığı ilə).
final List<Vocab> allVocab = [for (final l in course) ...l.vocab];

/// Sözün şəkli (content/tools/build_vocab_images.py) — lüğətdə yoxdursa və ya
/// şəkli hələ hazır deyilsə null.
String? vocabImageOf(String ar) {
  for (final v in allVocab) {
    if (v.ar == ar) return vocabImages[v.id];
  }
  return null;
}

/// Təmrində göstəriləcək şəkil: [focus] sözlərindən şəkli olan birincisi.
/// [checked] = false olanda yalnız cavabı vermiyən şəkil seçilir — söz ya
/// heç bir variantda yoxdur, ya da hamısında var (sonluq sualı kimi).
/// [options] ərəbcə variantlardırsa sözün özü, azərbaycancadırsa mənası axtarılır.
String? exerciseImage(
  List<String> focus,
  List<String> options, {
  required bool optionsArabic,
  required bool checked,
}) {
  for (final w in focus) {
    final v = allVocab.where((v) => v.ar == w).firstOrNull;
    final img = v == null ? null : vocabImages[v.id];
    if (img == null) continue;
    if (checked || options.isEmpty) return img;
    final key = optionsArabic
        ? _bare(v!.ar)
        : v!.az.split(',').first.trim().toLowerCase();
    final hits = options
        .where(
          (o) => optionsArabic
              ? _bare(o).contains(key)
              : o.toLowerCase().contains(key),
        )
        .length;
    if (hits == 0 || hits == options.length) return img;
  }
  return null;
}

/// Hərəkəsiz forma (yalnız müqayisə üçün — göstərilən mətn dəyişmir).
String _bare(String s) =>
    s.replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '');

// ───────────────────────────── Dərs 1 ─────────────────────────────

const lesson1 = Lesson(
  n: 1,
  ar: 'هَذَا',
  az: 'Bu — yaxın üçün işarə əvəzliyi',
  objectives: [
    'هَذَا ilə sadə ismi cümlə qurmaq',
    'مَا və مَنْ sualları arasındakı fərq',
    'أَ sual ədatı və نَعَمْ / لَا cavabları',
  ],
  diagram: ('هَذَا', 'جَبَلٌ', 'Bu dağdır.'),
  structure:
      'هَذَا (bu) yaxında olan, kişi cinsində tək əşya və ya şəxsi göstərir. '
      'هَذَا جَبَلٌ cümləsində هَذَا mübtəda, جَبَلٌ xəbərdir. '
      'Sonluqdakı tənvin (ـٌ) sözün qeyri-müəyyən olduğunu göstərir.',
  keyTitle: 'Sual sözləri',
  keyWords: [
    ('مَا', 'nə?', 'əşya haqqında'),
    ('مَنْ', 'kim?', 'insan haqqında'),
    ('أَ', '…mı?', 'cümləni sual edir'),
  ],
  examples: [
    Example('ex01', 'هَذَا جَبَلٌ.', 'Bu dağdır.', 'm'),
    Example('ex02', 'هَذَا بَحْرٌ.', 'Bu dənizdir.', 'f'),
    Example('ex03', 'مَا هَذَا؟', 'Bu nədir?', 'm'),
    Example('ex04', 'هَذَا نَجْمٌ.', 'Bu ulduzdur.', 'f'),
    Example('ex05', 'مَنْ هَذَا؟', 'Bu kimdir?', 'm'),
    Example('ex06', 'هَذَا رَجُلٌ.', 'Bu kişidir.', 'f'),
    Example('ex07', 'أَهَذَا وَلَدٌ؟', 'Bu oğlandır?', 'm'),
    Example('ex08', 'نَعَمْ، هَذَا وَلَدٌ.', 'Bəli, bu oğlandır.', 'f'),
    Example('ex09', 'أَهَذَا كِتَابٌ؟', 'Bu kitabdır?', 'm'),
    Example('ex10', 'لَا، هَذَا قَلَمٌ.', 'Xeyr, bu qələmdir.', 'f'),
  ],
  quranWord: 'هَذَا',
  quranRefs: [QuranRef(31, 11, 'Loğman', 0), QuranRef(14, 52, 'İbrahim', 0)],
  vocab: [
    Vocab('lex:hadha', 'هَذَا', 'bu', '—', 225),
    Vocab('lex:jabal', 'جَبَلٌ', 'dağ', 'ج ب ل', 39, plural: 'جِبَالٌ'),
    Vocab('lex:bahr', 'بَحْرٌ', 'dəniz', 'ب ح ر', 41, plural: 'بِحَارٌ'),
    Vocab('lex:najm', 'نَجْمٌ', 'ulduz', 'ن ج م', 13, plural: 'نُجُومٌ'),
    Vocab('lex:rajul', 'رَجُلٌ', 'kişi', 'ر ج ل', 57, plural: 'رِجَالٌ'),
    Vocab(
      'lex:walad',
      'وَلَدٌ',
      'oğlan, uşaq',
      'و ل د',
      56,
      plural: 'أَوْلَادٌ',
    ),
    Vocab('lex:kitab', 'كِتَابٌ', 'kitab', 'ك ت ب', 260, plural: 'كُتُبٌ'),
    Vocab('lex:qalam', 'قَلَمٌ', 'qələm', 'ق ل م', 4, plural: 'أَقْلَامٌ'),
  ],
  exercises: lesson1Exercises,
  level2: lesson1Level2,
  level3: lesson1Level3,
  level4: lesson1Level4,
  level5: lesson1Level5,
);

// ───────────────────────────── Dərs 2 ─────────────────────────────

const lesson2 = Lesson(
  n: 2,
  ar: 'ذَلِكَ',
  az: 'O — uzaq üçün işarə əvəzliyi',
  objectives: [
    'ذَلِكَ ilə uzaqdakını göstərmək',
    'هَذَا (yaxın) və ذَلِكَ (uzaq) fərqi',
    'وَ ilə iki cümləni bağlamaq',
  ],
  diagram: ('ذَلِكَ', 'بَيْتٌ', 'O evdir.'),
  structure:
      'ذَلِكَ (o) uzaqda olan, kişi cinsində tək əşya və ya şəxsi göstərir. '
      'ذَلِكَ بَيْتٌ cümləsində ذَلِكَ mübtəda, بَيْتٌ xəbərdir — '
      'quruluş هَذَا ilə eynidir, yalnız məsafə dəyişir. '
      'وَ (və) iki cümləni bağlayır: هَذَا مَسْجِدٌ وَذَلِكَ بَيْتٌ.',
  keyTitle: 'Yaxın və uzaq',
  keyWords: [
    ('هَذَا', 'bu', 'yaxındakı'),
    ('ذَلِكَ', 'o', 'uzaqdakı'),
    ('وَ', 'və', 'bağlayıcı'),
  ],
  examples: [
    Example('ex2_01', 'ذَلِكَ بَيْتٌ.', 'O evdir.', 'm'),
    Example('ex2_02', 'هَذَا حَجَرٌ.', 'Bu daşdır.', 'f'),
    Example('ex2_03', 'مَا ذَلِكَ؟', 'O nədir?', 'm'),
    Example('ex2_04', 'ذَلِكَ نَهَرٌ.', 'O çaydır.', 'f'),
    Example('ex2_05', 'أَذَلِكَ جَمَلٌ؟', 'O dəvədir?', 'm'),
    Example('ex2_06', 'لَا، ذَلِكَ حِمَارٌ.', 'Xeyr, o eşşəkdir.', 'f'),
    Example('ex2_07', 'أَهَذَا بَابٌ؟', 'Bu qapıdır?', 'm'),
    Example('ex2_08', 'نَعَمْ، هَذَا بَابٌ.', 'Bəli, bu qapıdır.', 'f'),
    Example('ex2_09', 'مَنْ ذَلِكَ؟', 'O kimdir?', 'm'),
    Example(
      'ex2_10',
      'ذَلِكَ رَجُلٌ، وَهَذَا مَسْجِدٌ.',
      'O kişidir, bu isə məsciddir.',
      'f',
    ),
  ],
  quranWord: 'ذَلِكَ',
  quranNote:
      'ذَلِكَ uzaqdakını göstərir — azərbaycanca "o" (türkcədə "şu / o"). '
      'Amma Quran tərcümələrində çox vaxt "bu" yazılır (sözbəsöz tərcümədə '
      '279 yerin 274-ündə). Ayədə "bu" görsən çaşma: ərəbcə söz yenə ذَلِكَ-dir.',
  // Sözbəsöz tərcümədə ذَٰلِكَ əsasən "bu" verilir (279 yerin 274-ü); burada "o"
  // kimi verilən ayələr seçilib ki, dərsdəki məna ilə ziddiyyət olmasın.
  quranRefs: [QuranRef(32, 6, 'Səcdə', 0), QuranRef(76, 11, 'İnsan', 3)],
  vocab: [
    Vocab('lex:dhalika', 'ذَلِكَ', 'o (uzaq)', '—', 430),
    Vocab('lex:bayt', 'بَيْتٌ', 'ev', 'ب ي ت', 65, plural: 'بُيُوتٌ'),
    Vocab('lex:masjid', 'مَسْجِدٌ', 'məscid', 'س ج د', 28, plural: 'مَسَاجِدُ'),
    Vocab('lex:bab', 'بَابٌ', 'qapı', 'ب و ب', 27, plural: 'أَبْوَابٌ'),
    Vocab('lex:nahar', 'نَهَرٌ', 'çay', 'ن ه ر', 54, plural: 'أَنْهَارٌ'),
    Vocab('lex:hajar', 'حَجَرٌ', 'daş', 'ح ج ر', 12, plural: 'حِجَارَةٌ'),
    Vocab('lex:jamal', 'جَمَلٌ', 'dəvə', 'ج م ل', 1, plural: 'جِمَالٌ'),
    Vocab('lex:himar', 'حِمَارٌ', 'eşşək', 'ح م ر', 5, plural: 'حَمِيرٌ'),
  ],
  exercises: lesson2Exercises,
  level2: lesson2Level2,
  level3: lesson2Level3,
  level4: lesson2Level4,
  level5: lesson2Level5,
);
