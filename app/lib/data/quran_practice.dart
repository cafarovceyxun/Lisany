import 'dart:math';

import 'course.dart';
import 'demo_data.dart';
import 'quran_repo.dart';

/// Quran məşqinin sual növləri. Hamısı yalnız real məlumatdandır:
/// Tanzil mətni və tərcüməsi, söz-söz məna, qarinin ayə/söz səsi.
/// Quran mətni dəyişdirilmir, TTS işlənmir.
enum QuranKind {
  /// Ərəbcə yazılışı göstərilən (keçilmiş) sözü ayədə tap — ən yüngülü.
  spotWord,

  /// Qarinin söz səsini dinlə, sözü ayədə tap.
  listenWord,

  /// Mənası verilən sözü ayədə tap.
  findWord,

  /// Ayədə işarələnmiş sözün mənasını seç.
  wordMeaning,

  /// Qarinin ayə səsini dinlə, hansı ayə olduğunu seç.
  listenAyah,

  /// Ayənin tərcüməsini seç.
  ayahMeaning,
}

class QuranQ {
  final QuranKind kind;
  final QuranRef ref;
  final Ayah ayah;

  /// Seçim suallarında variantlar (ayə növlərində — ayə açarı `surə:ayə`).
  final List<String> options;
  final int answer;

  /// Variant ayələri (listenAyah: açar → ayə).
  final Map<String, Ayah> ayahs;

  const QuranQ(
    this.kind,
    this.ref,
    this.ayah, {
    this.options = const [],
    this.answer = 0,
    this.ayahs = const {},
  });

  /// Sözü ayədə tapmaq sualı (variant yox, ayənin sözünə toxunulur).
  bool get tapsWord =>
      kind == QuranKind.spotWord ||
      kind == QuranKind.listenWord ||
      kind == QuranKind.findWord;

  /// Hədəf sözün söz-söz mənası.
  String get meaning => ayah.wbw![ref.highlight].$1;

  /// Toxunulan söz düzgündürmü? Eyni söz ayədə iki dəfə gəlirsə hər biri sayılır.
  bool isTarget(int i) =>
      quranNorm(ayah.words[i]) == quranNorm(ayah.words[ref.highlight]);
}

/// Müqayisə üçün: hərəkə, Quran işarələri, təthil və boşluq/durğu silinmiş surət.
/// Göstərilən mətn heç vaxt dəyişmir.
String quranNorm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ٰٟۖ-ۭـ]'), '')
    .replaceAll('ٱ', 'ا') // ٱ → ا
    .replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');

/// Yeni başlayan üçün yüngül növlər: yalnız dərsdə keçilmiş sözü ayədə
/// tanımaq. Qarinin səsindən söz/ayə tapmaq və ayənin tərcüməsi Kitab 1
/// bitəndən sonra (Kitab 2-nin Quran məşqlərində) qoşulur.
const easyQuranKinds = {
  QuranKind.spotWord,
  QuranKind.findWord,
  QuranKind.wordMeaning,
};

/// [lessons]-in Quran ayələrindən ən çox [size] sual. Səhv variantlar bütün
/// kursun ayələrindən götürülür. Eyni növ və eyni ayə ardıcıl az təkrarlanır.
/// [easy] — yalnız [easyQuranKinds], asandan çətinə sıra ilə.
List<QuranQ> buildQuranPractice(
  QuranRepo repo,
  List<Lesson> lessons,
  Random r, {
  int size = 10,
  bool easy = false,
}) {
  // Tam məşqdə yazılışı göstərilən sözü tapmaq artıq çox asandır.
  final kinds = easy
      ? easyQuranKinds
      : (QuranKind.values.toSet()..remove(QuranKind.spotWord));
  final all = <(QuranRef, Ayah)>[
    for (final l in course)
      for (final q in l.quranRefs)
        if (repo.ayah(q.surah, q.ayah) case final a?) (q, a),
  ];
  final mine = <(QuranRef, Ayah)>[
    for (final l in lessons)
      for (final q in l.quranRefs)
        if (repo.ayah(q.surah, q.ayah) case final a?) (q, a),
  ];
  final seen = <String>{};
  mine.retainWhere((e) => seen.add(e.$1.ref));

  final cands = <QuranQ>[
    for (final (q, a) in mine)
      for (final c in _questionsFor(q, a, all, r))
        if (kinds.contains(c.kind)) c,
  ]..shuffle(r);

  // Bərabər paylanma: hər ayəyə və hər növə kvota.
  final perRef = max(2, (size / max(mine.length, 1)).ceil());
  final perKind = (size / kinds.length).ceil() + 1;
  final byRef = <String, int>{}, byKind = <QuranKind, int>{};
  final out = <QuranQ>[];
  for (final c in cands) {
    if (out.length >= size) break;
    if ((byRef[c.ref.ref] ?? 0) >= perRef) continue;
    if ((byKind[c.kind] ?? 0) >= perKind) continue;
    byRef[c.ref.ref] = (byRef[c.ref.ref] ?? 0) + 1;
    byKind[c.kind] = (byKind[c.kind] ?? 0) + 1;
    out.add(c);
  }
  // Kvotalar çox sıxdırsa, qalan yeri istənilən namizədlə doldur.
  for (final c in cands) {
    if (out.length >= size) break;
    if (!out.contains(c)) out.add(c);
  }
  // Yüngül məşq asandan başlayır: əvvəl yazılışı göstərilən sözü tapmaq.
  // Kvotalar təsadüfən heç bir belə sual seçməyibsə, birini sonuncunun yerinə qoy.
  if (easy && out.isNotEmpty && !out.any((c) => c.kind == QuranKind.spotWord)) {
    final spot = cands.where((c) => c.kind == QuranKind.spotWord).firstOrNull;
    if (spot != null) out[out.length - 1] = spot;
  }
  if (easy) out.sort((a, b) => a.kind.index.compareTo(b.kind.index));
  return _spread(out);
}

/// Eyni ayə ard-arda gəlməsin (mümkün olduqca).
List<QuranQ> _spread(List<QuranQ> qs) {
  final rest = List.of(qs);
  final out = <QuranQ>[];
  while (rest.isNotEmpty) {
    final last = out.isEmpty ? null : out.last.ref.ref;
    final i = rest.indexWhere((q) => q.ref.ref != last);
    out.add(rest.removeAt(i < 0 ? 0 : i));
  }
  return out;
}

List<QuranQ> _questionsFor(
  QuranRef q,
  Ayah a,
  List<(QuranRef, Ayah)> all,
  Random r,
) {
  final hasWbw = a.wbw != null && q.highlight < a.words.length;
  final others = [
    for (final e in all)
      if (e.$1.ref != q.ref) e,
  ]..shuffle(r);
  final out = <QuranQ>[];

  if (hasWbw) {
    out.add(QuranQ(QuranKind.spotWord, q, a));
    out.add(QuranQ(QuranKind.listenWord, q, a));
    out.add(QuranQ(QuranKind.findWord, q, a));
    final right = a.wbw![q.highlight].$1;
    final wrong = <String>[];
    final taken = {_meaningKey(right)};
    for (final (oq, oa) in others) {
      if (wrong.length == 3) break;
      if (oa.wbw == null || oq.highlight >= oa.words.length) continue;
      // Eyni Quran sözü (başqa ayədə) səhv variant ola bilməz.
      if (quranNorm(oa.words[oq.highlight]) ==
          quranNorm(a.words[q.highlight])) {
        continue;
      }
      final m = oa.wbw![oq.highlight].$1;
      if (taken.add(_meaningKey(m))) wrong.add(m);
    }
    if (wrong.length >= 2) {
      out.add(_choice(QuranKind.wordMeaning, q, a, right, wrong, r));
    }
  }

  // Ayə növləri: qısa ayələr variant kimi üstündür (ekrana sığsın).
  final short = [
    for (final e in others)
      if (e.$2.words.length <= 8) e,
  ];
  final ayahWrong = <(QuranRef, Ayah)>[];
  for (final e in [...short, ...others]) {
    if (ayahWrong.length == 2) break;
    if (!ayahWrong.contains(e) && e.$2.az != a.az) ayahWrong.add(e);
  }
  if (ayahWrong.length == 2) {
    final keys = [q.ref, for (final e in ayahWrong) e.$1.ref];
    final map = {q.ref: a, for (final e in ayahWrong) e.$1.ref: e.$2};
    final idx = [0, 1, 2]..shuffle(r);
    out.add(
      QuranQ(
        QuranKind.listenAyah,
        q,
        a,
        options: [for (final i in idx) keys[i]],
        answer: idx.indexOf(0),
        ayahs: map,
      ),
    );
    out.add(
      _choice(QuranKind.ayahMeaning, q, a, a.az, [
        for (final e in ayahWrong) e.$2.az,
      ], r),
    );
  }
  return out;
}

/// Mənaların müqayisəsi: kiçik hərf, durğusuz; ilk 4 hərf eynidirsə
/// ("Rəbbinə" / "Rəbbinin") eyni söz sayılır — çaşdırıcı variant olmasın.
String _meaningKey(String m) {
  final k = m.toLowerCase().replaceAll(
    RegExp(r'[^\p{L}\p{N}]', unicode: true),
    '',
  );
  return k.length > 4 ? k.substring(0, 4) : k;
}

QuranQ _choice(
  QuranKind kind,
  QuranRef q,
  Ayah a,
  String right,
  List<String> wrong,
  Random r,
) {
  final opts = [right, ...wrong];
  final idx = List.generate(opts.length, (i) => i)..shuffle(r);
  return QuranQ(
    kind,
    q,
    a,
    options: [for (final i in idx) opts[i]],
    answer: idx.indexOf(0),
  );
}
