import 'dart:math';

import 'course.dart';

/// word: ərəbcə söz → mənası (avtomatik yaranır).
/// pick: ərəbcə variantlardan seçmək (məna → ərəbcə, cəm, kök) — [Ex.label] başlıqdır.
/// type: mənası verilən sözü app-ın ərəb klaviaturası ilə yazmaq
/// (düzgün cavab `options[0]`; hərəkəsiz müqayisə — [typedNorm]).
enum ExKind { choice, listen, order, ending, match, word, pick, type }

class Ex {
  final String id;
  final ExKind kind;
  final String? promptAr, promptAz, hint;

  /// Düzgün doldurulmuş cümlənin Azərbaycanca tərcüməsi — «Yoxla»dan sonra
  /// göstərilir (boşluq doldurma / sonluq sualları).
  final String? tr;

  /// Başlıq (verilməyibsə növə görə).
  final String? label;
  final List<String> options;
  final int answer;
  final String? orderAnswer;

  /// Cümlə qurmada [orderAnswer]-dən başqa qəbul olunan düzülüşlər — eyni
  /// sözlər, başqa düzgün sıra (məs. ön qoşmalı ifadə feldən əvvəl də gələ
  /// bilər). Yoxlama dəqiq sətir müqayisəsidir, alternativ burada olmasa
  /// səhv sayılır.
  final List<String> orderAlts;
  final Map<String, String>? pairs; // ar → az

  /// Bu təmrinin yoxladığı söz/qaydalar (səhv olanda yadda saxlanır və
  /// "Səhvləri düzəlt" məşqində öyrədilir). Match üçün boş saxlanır —
  /// orada konkret səhv cütlər qeyd olunur.
  final List<String> focus;

  const Ex(
    this.id,
    this.kind, {
    this.promptAr,
    this.promptAz,
    this.hint,
    this.tr,
    this.label,
    this.options = const [],
    this.answer = 0,
    this.orderAnswer,
    this.orderAlts = const [],
    this.pairs,
    this.focus = const [],
  });

  /// Seçilmiş sözlərdən qurulan cümlə düzgündürmü (cümlə qurma).
  bool acceptsOrder(String built) =>
      built == orderAnswer || orderAlts.contains(built);

  String get title =>
      label ??
      switch (kind) {
        ExKind.choice => 'Boşluğu doldur',
        ExKind.listen => 'Dinlə və mənasını seç',
        ExKind.order => 'Cümləni qur',
        ExKind.ending => 'Düzgün sonluğu seç',
        ExKind.match => 'Cütləri uyğunlaşdır',
        ExKind.word => 'Sözün mənasını seç',
        ExKind.pick => 'Düzgününü seç',
        ExKind.type => 'Ərəbcə yaz',
      };

  /// Variantları qarışdırılmış surət (düzgün cavab indeksi uyğunlaşdırılır).
  /// Hər dəfə eyni yerdə durmasın deyə hər sessiyada çağırılır.
  Ex shuffled(Random r) {
    if (kind == ExKind.match || options.length < 2) return this;
    final idx = List.generate(options.length, (i) => i)..shuffle(r);
    return Ex(
      id,
      kind,
      promptAr: promptAr,
      promptAz: promptAz,
      hint: hint,
      tr: tr,
      label: label,
      options: [for (final i in idx) options[i]],
      answer: idx.indexOf(answer),
      orderAnswer: orderAnswer,
      orderAlts: orderAlts,
      pairs: pairs,
      focus: focus,
    );
  }
}

/// Avtomatik yaranan suallarda variant sayı (1 düz + 3 səhv).
const optionCount = 4;

/// Müqayisə üçün: hərəkə, durğu işarəsi və boşluqsuz, kiçik hərfli surət.
/// (Göstərilən mətn dəyişmir — yalnız eyni məna/cümlə yoxlaması üçün.)
String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// Dərslərin dinləmə cümlələri: (ərəbcə, məna). [upTo] verilibsə — o dərsə qədər.
List<(String, String)> listenPool({int? upTo, Iterable<Lesson>? lessons}) => [
  for (final l in lessons ?? course)
    if (upTo == null || l.n <= upTo) ...[
      for (final e in l.examples) (e.ar, e.az),
      for (final e in l.allExercises)
        if (e.kind == ExKind.listen && e.promptAr != null)
          (e.promptAr!, e.options[e.answer]),
    ],
];

/// Dinləmə təmrinində variant [optionCount]-dan azdırsa, keçilmiş dərslərin
/// başqa cümlələrinin mənasını əlavə səhv variant kimi qoşur. Eyni ərəbcə
/// cümlənin (hərəkəsiz müqayisə) və ya eyni mənanın (durğusuz müqayisə)
/// tərcüməsi seçilmir — əlavə variant ikinci "düzgün" cavab olmasın.
Ex withMoreOptions(Ex e, List<(String, String)> pool, Random r) {
  if (e.kind != ExKind.listen ||
      e.promptAr == null ||
      e.options.length >= optionCount) {
    return e;
  }
  final prompt = _norm(e.promptAr!);
  final taken = {for (final o in e.options) _norm(o)};
  final extra = <String>[];
  for (final (ar, az) in List.of(pool)..shuffle(r)) {
    if (extra.length + e.options.length >= optionCount) break;
    if (_norm(ar) == prompt) continue;
    if (taken.add(_norm(az))) extra.add(az);
  }
  if (extra.isEmpty) return e;
  return Ex(
    e.id,
    e.kind,
    promptAr: e.promptAr,
    promptAz: e.promptAz,
    hint: e.hint,
    tr: e.tr,
    label: e.label,
    options: [...e.options, ...extra],
    answer: e.answer,
    orderAnswer: e.orderAnswer,
    orderAlts: e.orderAlts,
    pairs: e.pairs,
    focus: e.focus,
  );
}

/// Yazma təmrinində müqayisə: hərəkə və təthil yazılmır (klaviaturada yoxdur),
/// boşluq/durğu nəzərə alınmır, ٱ → ا. Həmzənin oturacağı (أ/ا), ة/ه, ى/ي
/// isə fərqlənir — bunlar yazılışın özüdür.
String typedNorm(String s) => s
    .replaceAll(RegExp(r'[\u064B-\u0652\u0670\u0640]'), '')
    .replaceAll('ٱ', 'ا')
    .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// Yazmaq üçün uyğun sözdür? Tək söz (boşluqsuz), qayda işarəsi deyil,
/// mənası məlumdur.
bool typeable(String w) =>
    !w.contains(' ') &&
    !w.contains('ـ') &&
    typedNorm(w).length >= 2 &&
    gloss(w) != null;

/// "Ərəbcə yaz" sualı: məna verilir, söz klaviatura ilə yazılır.
Ex typeQuestion(String w) =>
    Ex('t:$w', ExKind.type, promptAz: gloss(w)!.$1, options: [w], focus: [w]);

/// Dərsin hər sözü 2–5-ci səviyyələr boyu neçə dəfə yazılır.
const typingRepeats = 3;

/// Dərsin [level] səviyyəsinə qoşulan yazma sualları (dərsin öz lüğətindən).
/// Deterministikdir: `i`-ci sözün `k`-cı nüsxəsi `2 + (i + k) % 4`-cü
/// səviyyəyə düşür — hər söz 2–5-ci səviyyələrdə cəmi [typingRepeats] dəfə,
/// bir səviyyədə ən çox bir dəfə yazılır, səviyyələr bərabər uzunluqda qalır.
List<Ex> typingFor(Lesson l, int level) {
  if (level < 2 || level > 5) return const [];
  final words = <String>{
    for (final v in l.vocab)
      if (typeable(v.ar)) v.ar,
  }.toList();
  return [
    for (var i = 0; i < words.length; i++)
      for (var k = 0; k < typingRepeats; k++)
        if (2 + (i + k) % 4 == level) typeQuestion(words[i]),
  ];
}

/// Səhv edilən sözlər üçün "mənasını seç" sualları (təkrar testi).
/// Qayda işarələri (ـٌ kimi) söz deyil — onlar yalnız təmrinlərdə yoxlanır.
List<Ex> wordQuiz(Iterable<String> words, Random r) {
  final pool = <String>{
    for (final e in _grammarGloss.entries)
      if (!e.key.startsWith('ـ')) e.value.$1,
    for (final v in allVocab) v.az,
  };
  final out = <Ex>[];
  for (final w in words) {
    if (w.startsWith('ـ')) continue;
    final right = gloss(w)?.$1;
    if (right == null) continue;
    final wrong =
        (pool.toList()
              ..remove(right)
              ..shuffle(r))
            .take(optionCount - 1);
    out.add(
      Ex(
        'w:$w',
        ExKind.word,
        promptAr: w,
        options: [right, ...wrong],
        answer: 0,
        focus: [w],
      ).shuffled(r),
    );
  }
  return out;
}

/// Qrammatik elementlərin qısa izahı (söz lüğətindən başqa).
const _grammarGloss = <String, (String, String)>{
  'مَنْ': ('kim?', 'İnsan haqqında soruşur: مَنْ هَذَا؟ — Bu kimdir?'),
  'مَا': ('nə?', 'Əşya haqqında soruşur: مَا هَذَا؟ — Bu nədir?'),
  'أَ': (
    '…mı? / …mi?',
    'Cümlənin əvvəlinə bitişir və onu bəli/xeyr sualına çevirir: أَهَذَا…؟',
  ),
  'نَعَمْ': ('bəli', 'Təsdiq cavabı: نَعَمْ، هَذَا…'),
  'لَا': ('xeyr', 'İnkar cavabı: لَا، هَذَا…'),
  'وَ': (
    'və',
    'İki sözü və ya cümləni bağlayır: هَذَا مَسْجِدٌ وَذَلِكَ بَيْتٌ.',
  ),
  'الـ': (
    'müəyyənlik artikli',
    'İsmin əvvəlinə artırılır və tənvini aparır: بَيْتٌ → الْبَيْتُ.',
  ),
  'يَا': ('ey!', 'Nida ədatı — tək ada gələndə tənvin düşür: يَا وَلَدُ!'),
  'لِـ': (
    'üçün, -ın/-in',
    'Mülkiyyət ön qoşması — sonrakı ismi kəsrəli edir: لِلْوَلَدِ.',
  ),
  'بِـ': (
    'ilə; لَيْسَ-dən sonra — "heç"',
    'لَيْسَ-in xəbərinə qoşula bilər və onu məcrur edir: لَيْسَ بِكَاذِبٍ.',
  ),
  'لِمَنْ': (
    'kimindir?',
    'Mülkiyyət sualı: لِمَنْ هَذَا الْكِتَابُ؟ — Bu kitab kimindir?',
  ),
  'ة': (
    'təi-mərbutə',
    'Qadın cinsinin əsas əlaməti: جَنَّةٌ، مَدِينَةٌ، كَبِيرَةٌ.',
  ),
  'هُوَ': ('o (kişi)', '3-cü şəxs tək kişi əvəzliyi: هُوَ فِي الْمَسْجِدِ.'),
  'هِيَ': (
    'o (qadın / cansız cəm)',
    '3-cü şəxs tək qadın əvəzliyi; cansız cəm üçün də işlənir.',
  ),
  'أَنَا': ('mən', '1-ci şəxs tək əvəzliyi: أَنَا أُحِبُّ أَبِي.'),
  'أَنْتَ': ('sən (kişi)', '2-ci şəxs tək kişi əvəzliyi: أَنْتَ صَالِحٌ.'),
  'ـٌ': (
    'tənvinli damma',
    'Qeyri-müəyyən mərfu isim ـٌ ilə bitir: هَذَا نَجْمٌ.',
  ),
  'ـُ': (
    'tək damma',
    'الـ alan, müzaf olan və ya qeyri-münsərif isim tənvin almır — tək ـُ ilə bitir.',
  ),
  'ـِ': (
    'kəsrə (məcrur)',
    'Ön qoşma, zərf və ya müzafdan sonra gələn müəyyən isim ـِ alır.',
  ),
  'ـٍ': (
    'tənvinli kəsrə',
    'Ön qoşma və ya müzafdan sonra gələn qeyri-müəyyən isim ـٍ alır.',
  ),
  'ـَ': (
    'fəthə (mənsub / qeyri-münsərif)',
    'Felin obyekti və qeyri-münsərifin cərr halı ـَ alır: فِي مَكَّةَ.',
  ),
  'ـًا': (
    'tənvinli fəthə',
    'كَمْ-dən sonra gələn tək isim mənsub olur və ـًا ilə bitir: كَمْ كِتَابًا؟',
  ),
  'ـِي': (
    'mənim',
    '1-ci şəxs mənsubiyyət şəkilçisi: كِتَابِي — mənim kitabım.',
  ),
  'ـكَ': ('sənin (kişi)', '2-ci şəxs kişi mənsubiyyət şəkilçisi: بَيْتُكَ.'),
  'ـكِ': ('sənin (qadın)', '2-ci şəxs qadın mənsubiyyət şəkilçisi: بَيْتُكِ.'),
  'ـهُ': ('onun (kişi)', '3-cü şəxs kişi mənsubiyyət şəkilçisi: أَخُوهُ.'),
  'ـهَا': ('onun (qadın)', '3-cü şəxs qadın mənsubiyyət şəkilçisi: اسْمُهَا.'),
  'ـنَا': ('bizim', '1-ci şəxs cəm mənsubiyyət şəkilçisi: رَبُّنَا.'),
  'ـكُمْ': (
    'sizin (kişi)',
    '2-ci şəxs cəm kişi mənsubiyyət şəkilçisi: بَيْتُكُمْ.',
  ),
  'ـكُنَّ': (
    'sizin (qadın)',
    '2-ci şəxs cəm qadın mənsubiyyət şəkilçisi: بَيْتُكُنَّ.',
  ),
  'ـَانِ': (
    'ikili sonluq',
    'Müsənna (ikili) mərfu sonluğu: كِتَابَانِ — iki kitab.',
  ),
  'ـُونَ': ('kişi cəmi', 'Düzgün kişi cəmi (mərfu): مُؤْمِنُونَ.'),
  'ـَاتٌ': ('qadın cəmi', 'Düzgün qadın cəmi (mərfu): صَالِحَاتٌ.'),
  'ـَيْنِ': (
    'ikili sonluq (mənsub / məcrur)',
    'Müsənna mənsub və məcrur halda ـَانِ yox, ـَيْنِ alır: رَأَيْتُ رَجُلَيْنِ، فِي الْبَيْتَيْنِ.',
  ),
  'ـِينَ': (
    'kişi cəmi (mənsub / məcrur)',
    'Düzgün kişi cəmi mənsub və məcrur halda ـُونَ yox, ـِينَ alır: إِنَّ الْمُسْلِمِينَ، مِنَ الْمُسْلِمِينَ. '
        'عِشْرُونَ–تِسْعُونَ də belə hallanır: عِشْرِينَ.',
  ),
  'ـْ': (
    'sükun (cəzm)',
    'Əmr və cəzm olunan muzari (لَمْ، لَا النَّاهِيَة، şərt) sonda ـُ yox, sükun alır: '
        'اُكْتُبْ، لَمْ يَذْهَبْ، لَا تَذْهَبْ.',
  ),
  'ـنِي': (
    'məni',
    'Felə «mən» obyekti qoşulanda araya nun əl-viqayə girir: عَلَّمَنِي — məni öyrətdi (عَلَّمِي yox).',
  ),
  'ـْتُ': (
    'mən (keçmiş zaman)',
    'Keçmiş zaman, 1-ci şəxs tək: ذَهَبْتُ — getdim.',
  ),
  'ـْتَ': (
    'sən, kişi (keçmiş zaman)',
    'Keçmiş zaman, 2-ci şəxs tək kişi: ذَهَبْتَ — (sən) getdin.',
  ),
  'ـْتِ': (
    'sən, qadın (keçmiş zaman)',
    'Keçmiş zaman, 2-ci şəxs tək qadın: ذَهَبْتِ — (sən) getdin.',
  ),
  'ـَتْ': (
    'o, qadın (keçmiş zaman)',
    'Keçmiş zaman, 3-cü şəxs tək qadın: ذَهَبَتْ — (o) getdi. '
        'Vəsl həmzəsindən əvvəl kəsrə alır: ذَهَبَتِ الْبِنْتُ.',
  ),
  'ـْنَا': (
    'biz (keçmiş zaman)',
    'Keçmiş zaman, 1-ci şəxs cəm: ذَهَبْنَا — getdik.',
  ),
  'ـْتُمْ': (
    'siz, kişi (keçmiş zaman)',
    'Keçmiş zaman, 2-ci şəxs cəm kişi: ذَهَبْتُمْ — (siz) getdiniz.',
  ),
  'ـْتُنَّ': (
    'siz, qadın (keçmiş zaman)',
    'Keçmiş zaman, 2-ci şəxs cəm qadın: ذَهَبْتُنَّ — (siz) getdiniz.',
  ),
  'ـْتُمَا': (
    'siz ikiniz (keçmiş zaman)',
    'Keçmiş zaman, 2-ci şəxs ikili: ذَهَبْتُمَا — (siz ikiniz) getdiniz.',
  ),
  'ـُوا': (
    'onlar / siz (kişi cəmi feli)',
    'Kişi cəmi fel sonluğu: ذَهَبُوا (keçmiş), اِذْهَبُوا (əmr), لَمْ يَذْهَبُوا / لَنْ يَذْهَبُوا. Sondakı əlif oxunmur.',
  ),
  'ـْنَ': (
    'onlar / siz (qadın cəmi feli)',
    'Qadın cəmi fel sonluğu — bütün zamanlarda eyni qalır: ذَهَبْنَ، يَذْهَبْنَ، لَمْ يَذْهَبْنَ، اِذْهَبْنَ.',
  ),
  'ـَا': (
    'o ikisi / siz ikiniz (ikili feli)',
    'İkili fel sonluğu: ذَهَبَا (keçmiş), اِذْهَبَا (əmr), لَمْ يَذْهَبَا. Qadında keçmiş zaman ذَهَبَتَا.',
  ),
};

/// Səhv cavabdan sonra göstərilən izah. Müəllif izahı ([Ex.hint]) varsa o;
/// yoxdursa sualın yoxladığı sözlərin mənası və qayda qeydi ([gloss]).
/// Cütləşdirmədə [confused] — qarışdırılan ərəb sözləri.
String? explainOf(Ex ex, {Iterable<String> confused = const []}) {
  if (ex.hint != null) return ex.hint;
  final words = ex.kind == ExKind.match ? confused : ex.focus;
  final lines = <String>[
    for (final w in words.toSet())
      if (ex.pairs?[w] ?? gloss(w)?.$1 case final meaning?)
        _grammarGloss[w] != null
            ? '$w — $meaning: ${_grammarGloss[w]!.$2}'
            : '$w — $meaning',
  ];
  if (lines.isEmpty) return null;
  return ex.kind == ExKind.match
      ? 'Qarışdırdığın sözlər:\n${lines.join('\n')}'
      : lines.join('\n');
}

/// «Yoxla»dan sonra göstərilən tərcümə: boşluq/sonluq sualında cümlənin
/// tərcüməsi ([Ex.tr]), cəm/kök sualında düzgün sözün mənası.
String? translationOf(Ex ex) => switch (ex.kind) {
  ExKind.choice || ExKind.ending => ex.tr,
  ExKind.pick when ex.promptAr != null => switch (gloss(
    ex.options[ex.answer],
  )) {
    final g? => '${ex.options[ex.answer]} — ${g.$1}',
    _ => null,
  },
  _ => null,
};

/// Söz/qayda üçün (məna, izah). Lüğətdə yoxdursa null.
(String, String)? gloss(String ar) {
  final g = _grammarGloss[ar];
  if (g != null) return g;
  for (final v in allVocab) {
    if (v.ar == ar) {
      final root = v.root == '—' ? '' : 'Kök: ${v.root} · ';
      return (v.az, '${root}Quranda ${v.quranCount} dəfə');
    }
  }
  return null;
}

const lesson1Exercises = <Ex>[
  Ex(
    'q01',
    ExKind.choice,
    promptAr: '___ هَذَا؟ هَذَا رَجُلٌ.',
    tr: 'Bu kimdir? Bu kişidir.',
    options: ['مَنْ', 'مَا'],
    answer: 0,
    hint: 'İnsan haqqında soruşulur — مَنْ.',
    focus: ['مَنْ', 'رَجُلٌ'],
  ),
  Ex(
    'q02',
    ExKind.choice,
    promptAr: '___ هَذَا؟ هَذَا جَبَلٌ.',
    tr: 'Bu nədir? Bu dağdır.',
    options: ['مَنْ', 'مَا'],
    answer: 1,
    hint: 'Əşya haqqında soruşulur — مَا.',
    focus: ['مَا', 'جَبَلٌ'],
  ),
  Ex(
    'q03',
    ExKind.listen,
    promptAr: 'أَهَذَا كِتَابٌ؟',
    options: ['Bu kitabdır?', 'Bu qələmdir.', 'Bu kimdir?'],
    answer: 0,
    focus: ['أَ', 'كِتَابٌ'],
  ),
  Ex(
    'q07',
    ExKind.choice,
    promptAr: '___ هَذَا؟ هَذَا وَلَدٌ.',
    tr: 'Bu kimdir? Bu oğlandır.',
    options: ['مَا', 'مَنْ'],
    answer: 1,
    hint: 'Oğlan insandır — مَنْ.',
    focus: ['مَنْ', 'وَلَدٌ'],
  ),
  Ex(
    'q04',
    ExKind.order,
    promptAz: 'Bu qələmdir.',
    options: ['قَلَمٌ', 'مَا', 'هَذَا'],
    orderAnswer: 'هَذَا قَلَمٌ',
    focus: ['هَذَا', 'قَلَمٌ'],
  ),
  Ex(
    'q08',
    ExKind.choice,
    promptAr: 'أَهَذَا قَلَمٌ؟ ___، هَذَا قَلَمٌ.',
    tr: 'Bu qələmdir? Bəli, bu qələmdir.',
    options: ['نَعَمْ', 'لَا'],
    answer: 0,
    hint: 'Cavab sualı təsdiqləyir — نَعَمْ (bəli).',
    focus: ['نَعَمْ', 'قَلَمٌ'],
  ),
  Ex(
    'q15',
    ExKind.match,
    pairs: {'رَجُلٌ': 'kişi', 'وَلَدٌ': 'oğlan', 'مَنْ': 'kim?', 'مَا': 'nə?'},
  ),
  Ex(
    'q10',
    ExKind.listen,
    promptAr: 'مَنْ هَذَا؟',
    options: ['Bu nədir?', 'Bu kimdir?', 'Bu kişidir.'],
    answer: 1,
    focus: ['مَنْ', 'هَذَا'],
  ),
  Ex(
    'q05',
    ExKind.ending,
    promptAr: 'هَذَا ___',
    tr: 'Bu ulduzdur.',
    options: ['نَجْمٌ', 'نَجْمًا', 'نَجْمٍ'],
    answer: 0,
    hint: 'Xəbər mərfu olur — sonluq ـٌ.',
    focus: ['ـٌ', 'نَجْمٌ'],
  ),
  Ex(
    'q09',
    ExKind.choice,
    promptAr: 'أَهَذَا بَحْرٌ؟ ___، هَذَا جَبَلٌ.',
    tr: 'Bu dənizdir? Xeyr, bu dağdır.',
    options: ['نَعَمْ', 'لَا'],
    answer: 1,
    hint: 'Dəniz soruşulur, amma bu dağdır — لَا (xeyr).',
    focus: ['لَا', 'بَحْرٌ', 'جَبَلٌ'],
  ),
  Ex(
    'q12',
    ExKind.order,
    promptAz: 'Bu nədir?',
    options: ['هَذَا؟', 'مَنْ', 'مَا'],
    orderAnswer: 'مَا هَذَا؟',
    focus: ['مَا', 'هَذَا'],
  ),
  Ex(
    'q11',
    ExKind.listen,
    promptAr: 'لَا، هَذَا نَجْمٌ.',
    options: ['Bəli, bu ulduzdur.', 'Bu ulduzdur?', 'Xeyr, bu ulduzdur.'],
    answer: 2,
    focus: ['لَا', 'نَجْمٌ'],
  ),
  Ex(
    'q14',
    ExKind.ending,
    promptAr: 'أَهَذَا ___؟',
    tr: 'Bu kitabdır?',
    options: ['كِتَابًا', 'كِتَابٌ', 'كِتَابٍ'],
    answer: 1,
    hint: 'هَذَا-dan sonra gələn isim mərfu olur — sonluq ـٌ.',
    focus: ['ـٌ', 'كِتَابٌ'],
  ),
  Ex(
    'q13',
    ExKind.order,
    promptAz: 'Bu oğlandır?',
    options: ['وَلَدٌ؟', 'هَذَا', 'أَهَذَا'],
    orderAnswer: 'أَهَذَا وَلَدٌ؟',
    focus: ['أَ', 'وَلَدٌ'],
  ),
  Ex(
    'q06',
    ExKind.match,
    pairs: {
      'جَبَلٌ': 'dağ',
      'بَحْرٌ': 'dəniz',
      'نَجْمٌ': 'ulduz',
      'قَلَمٌ': 'qələm',
    },
  ),
];

const lesson2Exercises = <Ex>[
  Ex(
    'q2_01',
    ExKind.choice,
    label: 'Uzaqdakını göstər',
    promptAr: '___ جَمَلٌ.',
    tr: 'O dəvədir.',
    options: ['هَذَا', 'ذَلِكَ'],
    answer: 1,
    hint: 'Dəvə uzaqdadır — ذَلِكَ.',
    focus: ['ذَلِكَ', 'جَمَلٌ'],
  ),
  Ex(
    'q2_02',
    ExKind.choice,
    label: 'Yaxındakını göstər',
    promptAr: '___ حَجَرٌ.',
    tr: 'Bu daşdır.',
    options: ['ذَلِكَ', 'هَذَا'],
    answer: 1,
    hint: 'Daş yaxındadır — هَذَا.',
    focus: ['هَذَا', 'حَجَرٌ'],
  ),
  Ex(
    'q2_03',
    ExKind.listen,
    promptAr: 'مَا ذَلِكَ؟',
    options: ['O nədir?', 'Bu nədir?', 'O kimdir?'],
    answer: 0,
    focus: ['مَا', 'ذَلِكَ'],
  ),
  Ex(
    'q2_04',
    ExKind.order,
    promptAz: 'O evdir.',
    options: ['بَيْتٌ', 'ذَلِكَ', 'هَذَا'],
    orderAnswer: 'ذَلِكَ بَيْتٌ',
    focus: ['ذَلِكَ', 'بَيْتٌ'],
  ),
  Ex(
    'q2_05',
    ExKind.choice,
    promptAr: 'أَذَلِكَ نَهَرٌ؟ ___، ذَلِكَ نَهَرٌ.',
    tr: 'O çaydır? Bəli, o çaydır.',
    options: ['نَعَمْ', 'لَا'],
    answer: 0,
    hint: 'Cavab sualı təsdiqləyir — نَعَمْ.',
    focus: ['نَعَمْ', 'نَهَرٌ'],
  ),
  Ex(
    'q2_06',
    ExKind.match,
    pairs: {
      'بَيْتٌ': 'ev',
      'مَسْجِدٌ': 'məscid',
      'بَابٌ': 'qapı',
      'نَهَرٌ': 'çay',
    },
  ),
  Ex(
    'q2_07',
    ExKind.listen,
    promptAr: 'لَا، ذَلِكَ حِمَارٌ.',
    options: ['Bəli, o eşşəkdir.', 'Xeyr, o eşşəkdir.', 'Bu eşşəkdir?'],
    answer: 1,
    focus: ['لَا', 'حِمَارٌ'],
  ),
  Ex(
    'q2_08',
    ExKind.choice,
    promptAr: '___ ذَلِكَ؟ ذَلِكَ رَجُلٌ.',
    tr: 'O kimdir? O kişidir.',
    options: ['مَا', 'مَنْ'],
    answer: 1,
    hint: 'İnsan haqqında soruşulur — مَنْ.',
    focus: ['مَنْ', 'ذَلِكَ'],
  ),
  Ex(
    'q2_09',
    ExKind.ending,
    promptAr: 'ذَلِكَ ___',
    tr: 'O məsciddir.',
    options: ['مَسْجِدًا', 'مَسْجِدٌ', 'مَسْجِدٍ'],
    answer: 1,
    hint: 'Xəbər mərfu olur — sonluq ـٌ.',
    focus: ['ـٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q2_10',
    ExKind.order,
    promptAz: 'Bu daşdır, o isə qapıdır.',
    options: ['وَذَلِكَ', 'بَابٌ', 'هَذَا', 'حَجَرٌ'],
    orderAnswer: 'هَذَا حَجَرٌ وَذَلِكَ بَابٌ',
    focus: ['وَ', 'حَجَرٌ', 'بَابٌ'],
  ),
  Ex(
    'q2_11',
    ExKind.listen,
    promptAr: 'أَذَلِكَ جَمَلٌ؟',
    options: ['Bu dəvədir.', 'O nədir?', 'O dəvədir?'],
    answer: 2,
    focus: ['ذَلِكَ', 'جَمَلٌ'],
  ),
  Ex(
    'q2_12',
    ExKind.choice,
    promptAr: 'أَذَلِكَ بَيْتٌ؟ ___، ذَلِكَ مَسْجِدٌ.',
    tr: 'O evdir? Xeyr, o məsciddir.',
    options: ['نَعَمْ', 'لَا'],
    answer: 1,
    hint: 'Ev soruşulur, amma o məsciddir — لَا.',
    focus: ['لَا', 'بَيْتٌ', 'مَسْجِدٌ'],
  ),
  Ex(
    'q2_13',
    ExKind.ending,
    promptAr: 'أَذَلِكَ ___؟',
    tr: 'O daşdır?',
    options: ['حَجَرٍ', 'حَجَرًا', 'حَجَرٌ'],
    answer: 2,
    hint: 'ذَلِكَ-dən sonra gələn isim mərfu olur — sonluq ـٌ.',
    focus: ['ـٌ', 'حَجَرٌ'],
  ),
  Ex(
    'q2_14',
    ExKind.order,
    promptAz: 'O nədir?',
    options: ['ذَلِكَ؟', 'مَنْ', 'مَا'],
    orderAnswer: 'مَا ذَلِكَ؟',
    focus: ['مَا', 'ذَلِكَ'],
  ),
  Ex(
    'q2_15',
    ExKind.match,
    pairs: {
      'جَمَلٌ': 'dəvə',
      'حِمَارٌ': 'eşşək',
      'حَجَرٌ': 'daş',
      'ذَلِكَ': 'o (uzaq)',
    },
  ),
];

/// Dərs nömrəsi + səviyyə (1..5) → təmrinlər.
List<Ex> exercisesOf(int lesson, {int level = 1}) =>
    lessonByN(lesson)?.levelExercises(level) ?? const [];

/// Dərsin istənilən səviyyəsindəki təmrin (səhvlər id ilə saxlanır).
Ex? findExercise(int lesson, String id) {
  for (final e in lessonByN(lesson)?.allExercises ?? const <Ex>[]) {
    if (e.id == id) return e;
  }
  return null;
}
