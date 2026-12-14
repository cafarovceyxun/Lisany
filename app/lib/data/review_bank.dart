import 'dart:math';

import 'course.dart';
import 'demo_data.dart';
import 'exercises.dart';

/// "Təkrar" bölməsinin sual bankı. Dərsdə öyrənilən materialdan avtomatik
/// sual yaranır (yalnız bitmiş dərslərdən); hər hissə [reviewSize] sualdan ibarətdir və hər dəfə
/// başqa suallar / başqa sıra seçilir.
///
/// Sual id-ləri sabitdir (səhvlər onlarla yadda saxlanır):
/// `w:söz` ərəbcə → məna, `r:söz` məna → ərəbcə, `l:id` cümləni dinlə,
/// `p:id` cəmini seç, `k:id` kökünü seç, `t:söz` ərəbcə yaz,
/// `q..` dərs təmrini (exercises.dart).
const reviewSize = 10;

class ReviewPart {
  final String id, title, about;
  final List<Ex> Function(Random r, List<Lesson> ls) _pool;
  const ReviewPart(this.id, this.title, this.about, this._pool);

  /// [ls] dərslərindən [reviewSize] sual: hovuz qarışdırılır, təkrarsız seçilir.
  List<Ex> build(Random r, List<Lesson> ls) {
    final seen = <String>{};
    final pool = _pool(r, ls)..shuffle(r);
    final listen = listenPool(lessons: ls);
    return [
      for (final e in pool)
        if (seen.add(e.id)) withMoreOptions(e, listen, r).shuffled(r),
    ].take(reviewSize).toList();
  }
}

Iterable<Ex> _exercises(List<Lesson> ls, bool Function(Ex) test) => [
  for (final l in ls) ...l.allExercises.where(test),
];

/// Təkrar hissələri — bütün bitmiş dərslərin materialı qarışıq gəlir.
final List<ReviewPart> reviewParts = [
  ReviewPart(
    'words',
    'Sözlər',
    'Ərəbcə ↔ Azərbaycanca',
    (r, ls) => [
      for (final w in _quizWords(ls)) ...[_meaning(w, r), _arabic(w, ls, r)],
    ],
  ),
  ReviewPart(
    'listen',
    'Dinləmə',
    'Cümləni dinlə, mənasını seç',
    (r, ls) => [
      for (final l in ls)
        for (final e in l.examples) _listen(e, ls, r),
      ..._exercises(ls, (e) => e.kind == ExKind.listen),
    ],
  ),
  ReviewPart(
    'grammar',
    'Qrammatika',
    'Boşluq, sonluq, cümlə qurma',
    (r, ls) => [
      ..._exercises(
        ls,
        (e) => switch (e.kind) {
          ExKind.choice || ExKind.ending || ExKind.order => true,
          _ => false,
        },
      ),
    ],
  ),
  ReviewPart(
    'forms',
    'Cəm və kök',
    'Sözün cəmini və kökünü tap',
    (r, ls) => [
      for (final l in ls)
        for (final v in l.vocab) ...[
          if (v.plural != null) _plural(v, ls, r),
          if (v.root != '—') _root(v, ls, r),
        ],
    ],
  ),
  ReviewPart(
    'write',
    'Yazma',
    'Sözü ərəb klaviaturası ilə yaz',
    (r, ls) => [
      for (final w in _quizWords(ls))
        if (typeable(w)) typeQuestion(w),
    ],
  ),
  ReviewPart(
    'mix',
    'Qarışıq',
    'Hamısından bir az',
    (r, ls) => [
      for (final p in ['words', 'listen', 'grammar', 'forms', 'write'])
        ...reviewParts.firstWhere((x) => x.id == p)._pool(r, ls),
      ..._exercises(ls, (e) => e.kind == ExKind.match),
    ],
  ),
];

/// Yoldakı bölmə təkrarı: bölmənin bitmiş dərslərindən qarışıq suallar
/// ("Qarışıq" hissəsinin hovuzu, o cümlədən yazma).
List<Ex> unitReview(Random r, List<Lesson> ls) =>
    reviewParts.firstWhere((p) => p.id == 'mix').build(r, ls);

/// Sualın hansı dərsə aid olduğu (səhvlər dərs üzrə yadda saxlanır).
int lessonOfQuestion(String id) {
  for (final l in course) {
    if (l.allExercises.any((e) => e.id == id)) return l.n;
  }
  final i = id.indexOf(':');
  if (i < 0) return 1;
  final key = id.substring(i + 1);
  for (final l in course) {
    if (l.examples.any((e) => e.id == key) ||
        l.vocab.any((v) => v.id == key || v.ar == key)) {
      return l.n;
    }
  }
  return 1; // مَنْ، مَا، نَعَمْ، لَا — Dərs 1
}

/// Səhvlər testi üçün: yadda saxlanmış id-dən sualı yenidən qurur.
/// Yanlış variantlar [lesson]-a qədərki dərslərdən seçilir.
Ex? questionById(int lesson, String id, Random r) {
  final ex = findExercise(lesson, id);
  if (ex != null) return ex;
  final ls = [
    for (final l in course)
      if (l.n <= lesson) l,
  ];
  final i = id.indexOf(':');
  if (i < 0) return null;
  final key = id.substring(i + 1);
  final vocab = [for (final l in ls) ...l.vocab];
  Vocab? v() => vocab.where((x) => x.id == key).firstOrNull;
  return switch (id.substring(0, i)) {
    'w' when gloss(key) != null => _meaning(key, r),
    'r' when gloss(key) != null => _arabic(key, ls, r),
    't' when typeable(key) => typeQuestion(key),
    'l' => switch ([for (final l in ls) ...l.examples]
        .where((e) => e.id == key)
        .firstOrNull) {
      final e? => _listen(e, ls, r),
      null => null,
    },
    'p' => switch (v()) {
      final v? when v.plural != null => _plural(v, ls, r),
      _ => null,
    },
    'k' => switch (v()) {
      final v? when v.root != '—' => _root(v, ls, r),
      _ => null,
    },
    _ => null,
  };
}

// ------------------------------------------------------------ generatorlar

/// Testdə soruşulan sözlər: lüğət + sual/cavab sözləri.
List<String> _quizWords(List<Lesson> ls) => [
  for (final l in ls)
    for (final v in l.vocab) v.ar,
  'مَنْ',
  'مَا',
  'نَعَمْ',
  'لَا',
];

List<String> _others(List<String> pool, String right, Random r) =>
    (pool.toSet().toList()
          ..remove(right)
          ..shuffle(r))
        .take(optionCount - 1)
        .toList();

Ex _meaning(String w, Random r) => wordQuiz([w], r).single;

Ex _arabic(String w, List<Lesson> ls, Random r) {
  final meaning = gloss(w)!.$1;
  return Ex(
    'r:$w',
    ExKind.pick,
    label: 'Ərəbcəsini seç',
    promptAz: meaning,
    // Eyni mənalı söz (جَاءَ / أَتَى — «gəldi») ikinci düzgün cavab olardı.
    options: [
      w,
      ..._others(
        [
          for (final x in _quizWords(ls))
            if (_meaningOf(x) != meaning) x,
        ],
        w,
        r,
      ),
    ],
    focus: [w],
  );
}

/// [gloss] lüğəti xətti axtarır; «Sözlər» hissəsi hər söz üçün bütün lüğəti süzür — keşlə.
final _meanings = <String, String?>{};
String? _meaningOf(String ar) =>
    _meanings.containsKey(ar) ? _meanings[ar] : (_meanings[ar] = gloss(ar)?.$1);

/// [w] cümlədə söz kimi varmı: önündə yalnız bitişik ədat (أَ/وَ/فَ/لَ, سَ/بِ/لِ/كَ, الْ) ola bilər.
/// Sadə `contains` `مَا`-nı الْمَاءُ, حِمَارٌ içində, `لَا`-nı ثَلَاثُونَ içində, `لَسْتُ`-u جَلَسْتُ
/// içində tapırdı. Sonluq (دَخَلَتِ ← دَخَلَ, يَصْبِرُونَ ← يَصْبِرُ) yalnız 3+ hərfli sözə qoşula bilər —
/// iki hərfli ədat (مَا, لَا, أَنْ) başqa sözün başlanğıcı olur.
bool hasWord(String sentence, String w) =>
    sentence.contains(w) && (_wordRe[w] ??= _wordPattern(w)).hasMatch(sentence);

final _wordRe = <String, RegExp>{};

RegExp _wordPattern(String w) {
  final letters = w.replaceAll(RegExp('[\u064B-\u0652\u0670\u0640]'), '');
  final end = letters.length >= 3 ? '' : '(?=$_sep|\$)';
  return RegExp(
    '(?:^|$_sep)(?:[أوفل]َ)?(?:سَ|[بلك]ِ|كَ)?(?:الْ?)?${RegExp.escape(w)}$end',
  );
}

const _sep = r'[\s،؛؟.!:«»"()\-]';

Ex _listen(Example e, List<Lesson> ls, Random r) => Ex(
  'l:${e.id}',
  ExKind.listen,
  promptAr: e.ar,
  options: [
    e.az,
    ..._others(
      [
        for (final l in ls)
          for (final x in l.examples) x.az,
      ],
      e.az,
      r,
    ),
  ],
  focus: [
    for (final w in _quizWords(ls))
      if (hasWord(e.ar, w)) w,
  ],
);

Ex _plural(Vocab v, List<Lesson> ls, Random r) => Ex(
  'p:${v.id}',
  ExKind.pick,
  label: 'Cəmini seç',
  promptAr: v.ar,
  options: [
    v.plural!,
    ..._others(
      [
        for (final l in ls)
          for (final x in l.vocab) ?x.plural,
      ],
      v.plural!,
      r,
    ),
  ],
  focus: [v.ar],
);

Ex _root(Vocab v, List<Lesson> ls, Random r) => Ex(
  'k:${v.id}',
  ExKind.pick,
  label: 'Kökünü seç',
  promptAr: v.ar,
  options: [
    v.root,
    ..._others(
      [
        for (final l in ls)
          for (final x in l.vocab)
            if (x.root != '—') x.root,
      ],
      v.root,
      r,
    ),
  ],
  focus: [v.ar],
);
