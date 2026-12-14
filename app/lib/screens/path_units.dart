import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

/// Yolun düyün növləri. Təkrar əvvəlki düyünün yanında yan düyün kimi çəkilir
/// (bax: `_PathHomeState._row`, path_home.dart).
enum PathNodeKind { lesson, review, quran }

class PathNode {
  final PathNodeKind kind;
  final int? lesson;
  const PathNode(this.kind, [this.lesson]);
}

class PathUnit {
  final int book, n;
  final String title;
  final Color color;
  final List<PathNode> nodes;
  const PathUnit(this.book, this.n, this.title, this.color, this.nodes);

  /// Kitablar arasında təkrarsız açar (Quran məşqinin və bölmə təkrarının
  /// günlük qeydi üçün): Kitab 1-də bölmə nömrəsi, Kitab 2-də 201, 202…
  int get id => book == 1 ? n : book * 100 + n;

  /// Ekrandakı ad: "Bölmə 3" və ya "Kitab 2 · Bölmə 3".
  String get label => book == 1 ? 'Bölmə $n' : 'Kitab $book · Bölmə $n';

  List<int> get lessons => [
    for (final x in nodes)
      if (x.kind == PathNodeKind.lesson) x.lesson!,
  ];
}

/// [lesson]-u ehtiva edən bölmə.
PathUnit? unitOfLesson(int lesson) {
  for (final u in pathUnits) {
    if (u.lessons.contains(lesson)) return u;
  }
  return null;
}

/// [lesson] indi bitibsə və onunla bölmənin bütün dərsləri tamamlanırsa — o bölmə.
/// [wasDone] — dərs bundan əvvəl artıq bitmiş idisə, bayram təkrarlanmır.
PathUnit? unitFinishedBy(
  int lesson, {
  required bool wasDone,
  required bool Function(int n) isDone,
}) {
  if (wasDone) return null;
  final u = unitOfLesson(lesson);
  if (u == null || !u.lessons.every(isDone)) return null;
  return u;
}

/// Bölmənin təkrar və Quran düyünlərinə düşən dərslər: şagirddə yalnız
/// bitmişlər, müəllim baxışında ([teacher]) bölmənin bütün dərsləri —
/// müəllim şagirdin görəcəyi təkrarı/ayələri dərsləri keçmədən görə bilsin.
List<int> unitPracticeLessons(
  PathUnit u, {
  required bool teacher,
  required bool Function(int n) isDone,
}) => [
  for (final n in u.lessons)
    if (teacher || isDone(n)) n,
];

const _l = PathNodeKind.lesson;
const _r = PathNode(PathNodeKind.review);
const _q = PathNode(PathNodeKind.quran);

const pathUnits = [
  PathUnit(1, 1, 'İşarə əvəzlikləri və suallar', P.green, [
    PathNode(_l, 1),
    PathNode(_l, 2),
    _r,
    _q,
  ]),
  PathUnit(1, 2, 'Müəyyənlik, ön qoşmalar və izafət', P.blue, [
    PathNode(_l, 3),
    PathNode(_l, 4),
    _r,
    PathNode(_l, 5),
    _q,
  ]),
  PathUnit(1, 3, 'Qadın cinsi, uzaq işarə və bədəl', P.purple, [
    PathNode(_l, 6),
    PathNode(_l, 7),
    PathNode(_l, 8),
    _r,
  ]),
  PathUnit(1, 4, 'Sifət, mənsubiyyət və ilk fellər', P.orange, [
    PathNode(_l, 9),
    PathNode(_l, 10),
    _r,
    PathNode(_l, 11),
    PathNode(_l, 12),
    _q,
  ]),
  PathUnit(1, 5, 'Cəm əvəzlikləri və zaman zərfləri', P.gold, [
    PathNode(_l, 13),
    PathNode(_l, 14),
    _r,
    PathNode(_l, 15),
  ]),
  PathUnit(1, 6, 'Cansız cəm və ikili say (müsənna)', P.green, [
    PathNode(_l, 16),
    PathNode(_l, 17),
    _r,
    PathNode(_l, 18),
    _q,
  ]),
  PathUnit(1, 7, 'Saylar (3–10) və qeyri-münsərif isimlər', P.blue, [
    PathNode(_l, 19),
    PathNode(_l, 20),
    _r,
    PathNode(_l, 21),
    PathNode(_l, 22),
    PathNode(_l, 23),
  ]),
  // Kitab 2 (dərs n = 24… — bax: book1Lessons).
  PathUnit(2, 1, 'Nəvasix (inna, leysə) və müqayisə', P.purple, [
    PathNode(_l, 24),
    PathNode(_l, 25),
    _r,
    PathNode(_l, 26),
    _q,
  ]),
  PathUnit(2, 2, 'Keçmiş zaman və feli cümlə', P.blue, [
    PathNode(_l, 27),
    PathNode(_l, 28),
    _r,
    PathNode(_l, 29),
    _q,
  ]),
  PathUnit(2, 3, 'Kanə və fellərin hallanması', P.green, [
    PathNode(_l, 30),
    PathNode(_l, 31),
    _r,
    PathNode(_l, 32),
    _q,
  ]),
  PathUnit(2, 4, 'Muzari və gələcək zaman', P.orange, [
    PathNode(_l, 33),
    PathNode(_l, 34),
    _r,
    PathNode(_l, 35),
    PathNode(_l, 36),
    _q,
  ]),
  PathUnit(2, 5, 'Əmr, qadağa və rənglər', P.gold, [
    PathNode(_l, 37),
    PathNode(_l, 38),
    _r,
    PathNode(_l, 39),
    PathNode(_l, 40),
    _q,
  ]),
  PathUnit(2, 6, 'Nasb, cəzm və təsniyə', P.red, [
    PathNode(_l, 41),
    PathNode(_l, 42),
    _r,
    PathNode(_l, 43),
    _q,
  ]),
  PathUnit(2, 7, 'Cəzm və kişi cəmi', P.blue, [
    PathNode(_l, 44),
    PathNode(_l, 45),
    _r,
    PathNode(_l, 46),
    _q,
  ]),
  PathUnit(2, 8, 'Saylar, kanə və fel növləri', P.purple, [
    PathNode(_l, 47),
    PathNode(_l, 48),
    _r,
    PathNode(_l, 49),
    _q,
  ]),
  PathUnit(2, 9, 'Əcvəf, naqis və muzaaf fellər', P.orange, [
    PathNode(_l, 50),
    PathNode(_l, 51),
    _r,
    PathNode(_l, 52),
    _q,
  ]),
  PathUnit(2, 10, 'Fellər təsniyədə və sifət', P.gold, [
    PathNode(_l, 53),
    PathNode(_l, 54),
    _r,
    _q,
  ]),
  // Kitab 3 (n 55–71) və Kitab 4 (n 72–88): content/books_3_4.json →
  // content/tools/build_books_3_4.py.
  PathUnit(3, 1, "İ'rab, hal və məchul", P.green, [
    PathNode(_l, 55),
    PathNode(_l, 56),
    _r,
    PathNode(_l, 57),
    _q,
  ]),
  PathUnit(3, 2, 'Müştəq isimlər: fail, məful, zaman-məkan, alət', P.blue, [
    PathNode(_l, 58),
    PathNode(_l, 59),
    _r,
    PathNode(_l, 60),
    PathNode(_l, 61),
    _q,
  ]),
  PathUnit(3, 3, 'Məarifə, izafət və cümlə növləri', P.purple, [
    PathNode(_l, 62),
    PathNode(_l, 63),
    _r,
    PathNode(_l, 64),
    _q,
  ]),
  PathUnit(3, 4, 'Mübtəda-xəbər, zərf və cəzm', P.orange, [
    PathNode(_l, 65),
    PathNode(_l, 66),
    _r,
    PathNode(_l, 67),
    _q,
  ]),
  PathUnit(3, 5, 'Şərt cümlələri və II–IV bablar', P.gold, [
    PathNode(_l, 68),
    PathNode(_l, 69),
    _r,
    PathNode(_l, 70),
    PathNode(_l, 71),
    _q,
  ]),
  PathUnit(4, 1, 'Təsirli-təsirsiz fellər, III və V bablar', P.red, [
    PathNode(_l, 72),
    PathNode(_l, 73),
    _r,
    PathNode(_l, 74),
    _q,
  ]),
  PathUnit(4, 2, 'VI–VIII bablar, cinsin inkarı və mübaliğə', P.green, [
    PathNode(_l, 75),
    PathNode(_l, 76),
    _r,
    PathNode(_l, 77),
    _q,
  ]),
  PathUnit(4, 3, 'IX–X bablar, rubai fellər və nida', P.blue, [
    PathNode(_l, 78),
    PathNode(_l, 79),
    _r,
    PathNode(_l, 80),
    _q,
  ]),
  PathUnit(4, 4, 'Damirlər, məfullar, təmyiz və təəccüb', P.purple, [
    PathNode(_l, 81),
    PathNode(_l, 82),
    _r,
    PathNode(_l, 83),
    PathNode(_l, 84),
    _q,
  ]),
  PathUnit(4, 5, 'Hal, istisna, təkid nunu və qeyri-münsərif', P.orange, [
    PathNode(_l, 85),
    PathNode(_l, 86),
    _r,
    PathNode(_l, 87),
    PathNode(_l, 88),
    _q,
  ]),
];
