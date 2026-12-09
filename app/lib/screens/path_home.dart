import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/course.dart';
import '../data/demo_data.dart';
import '../data/review_bank.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/hearts_sheet.dart';
import '../widgets/level_sheet.dart';
import '../widgets/motion.dart';
import 'exercise_screen.dart';
import 'lesson_screen.dart';
import 'quran_practice_screen.dart';

enum _NodeKind { lesson, review, quran, chest }

class _Node {
  final _NodeKind kind;
  final int? lesson;
  const _Node(this.kind, [this.lesson]);
}

class _Unit {
  final int book, n;
  final String title;
  final Color color;
  final List<_Node> nodes;
  const _Unit(this.book, this.n, this.title, this.color, this.nodes);

  /// Kitablar arasında təkrarsız açar (Quran məşqinin günlük qeydi üçün):
  /// Kitab 1-də bölmə nömrəsi, Kitab 2-də 201, 202…
  int get id => book == 1 ? n : book * 100 + n;
}

const _units = [
  _Unit(1, 1, 'İşarə əvəzlikləri və suallar', P.green, [
    _Node(_NodeKind.lesson, 1),
    _Node(_NodeKind.lesson, 2),
    _Node(_NodeKind.review),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(1, 2, 'Müəyyənlik, ön qoşmalar və izafət', P.blue, [
    _Node(_NodeKind.lesson, 3),
    _Node(_NodeKind.lesson, 4),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 5),
    _Node(_NodeKind.quran),
  ]),
  _Unit(1, 3, 'Qadın cinsi, uzaq işarə və bədəl', P.purple, [
    _Node(_NodeKind.lesson, 6),
    _Node(_NodeKind.lesson, 7),
    _Node(_NodeKind.lesson, 8),
    _Node(_NodeKind.review),
    _Node(_NodeKind.chest),
  ]),
  _Unit(1, 4, 'Sifət, mənsubiyyət və ilk fellər', P.orange, [
    _Node(_NodeKind.lesson, 9),
    _Node(_NodeKind.lesson, 10),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 11),
    _Node(_NodeKind.lesson, 12),
    _Node(_NodeKind.quran),
  ]),
  _Unit(1, 5, 'Cəm əvəzlikləri və zaman zərfləri', P.gold, [
    _Node(_NodeKind.lesson, 13),
    _Node(_NodeKind.lesson, 14),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 15),
    _Node(_NodeKind.chest),
  ]),
  _Unit(1, 6, 'Cansız cəm və ikili say (müsənna)', P.green, [
    _Node(_NodeKind.lesson, 16),
    _Node(_NodeKind.lesson, 17),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 18),
    _Node(_NodeKind.quran),
  ]),
  _Unit(1, 7, 'Saylar (3–10) və qeyri-münsərif isimlər', P.blue, [
    _Node(_NodeKind.lesson, 19),
    _Node(_NodeKind.lesson, 20),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 21),
    _Node(_NodeKind.lesson, 22),
    _Node(_NodeKind.lesson, 23),
    _Node(_NodeKind.chest),
  ]),
  // Kitab 2 (dərs n = 24… — bax: book1Lessons).
  _Unit(2, 1, 'Nəvasix (inna, leysə) və müqayisə', P.purple, [
    _Node(_NodeKind.lesson, 24),
    _Node(_NodeKind.lesson, 25),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 26),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 2, 'Keçmiş zaman və feli cümlə', P.blue, [
    _Node(_NodeKind.lesson, 27),
    _Node(_NodeKind.lesson, 28),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 29),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 3, 'Kanə və fellərin hallanması', P.green, [
    _Node(_NodeKind.lesson, 30),
    _Node(_NodeKind.lesson, 31),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 32),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 4, 'Muzari və gələcək zaman', P.orange, [
    _Node(_NodeKind.lesson, 33),
    _Node(_NodeKind.lesson, 34),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 35),
    _Node(_NodeKind.lesson, 36),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 5, 'Əmr, qadağa və rənglər', P.gold, [
    _Node(_NodeKind.lesson, 37),
    _Node(_NodeKind.lesson, 38),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 39),
    _Node(_NodeKind.lesson, 40),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 6, 'Nasb, cəzm və təsniyə', P.red, [
    _Node(_NodeKind.lesson, 41),
    _Node(_NodeKind.lesson, 42),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 43),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 7, 'Cəzm və kişi cəmi', P.blue, [
    _Node(_NodeKind.lesson, 44),
    _Node(_NodeKind.lesson, 45),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 46),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 8, 'Saylar, kanə və fel növləri', P.purple, [
    _Node(_NodeKind.lesson, 47),
    _Node(_NodeKind.lesson, 48),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 49),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 9, 'Əcvəf, naqis və muzaaf fellər', P.orange, [
    _Node(_NodeKind.lesson, 50),
    _Node(_NodeKind.lesson, 51),
    _Node(_NodeKind.review),
    _Node(_NodeKind.lesson, 52),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
  _Unit(2, 10, 'Fellər təsniyədə və sifət', P.gold, [
    _Node(_NodeKind.lesson, 53),
    _Node(_NodeKind.lesson, 54),
    _Node(_NodeKind.review),
    _Node(_NodeKind.quran),
    _Node(_NodeKind.chest),
  ]),
];

/// Oyunvari ana səhifə: qıvrılan dərs yolu.
class PathHome extends StatelessWidget {
  const PathHome({super.key});

  static const _offsets = [0.0, -0.45, -0.7, -0.45, 0.0, 0.45, 0.7, 0.45];

  /// Yolun bir sırası: düyün [off] qədər sürüşür; ardınca təkrar gəlirsə,
  /// o, qarşı kənarda kiçik yan düyün kimi durur.
  Widget _row(BuildContext context, _Unit u, int i, double off, double half) {
    final node = u.nodes[i];
    final lesson = node.kind == _NodeKind.lesson ? node.lesson : null;
    final main = Transform.translate(
      offset: Offset(off * half, 0),
      child: Center(
        child: _PathNode(
          badge: lesson == null ? 0 : appState.mistakesFor(lesson).length,
          levels: lesson == null ? 0 : appState.levelsDone(lesson),
          node: node,
          status: _status(u, i),
          color: u.color,
          onTap: () => _tap(context, u, i),
        ),
      ),
    );
    final hasSide =
        i + 1 < u.nodes.length && u.nodes[i + 1].kind == _NodeKind.review;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: !hasSide
          ? main
          : Stack(
              alignment: Alignment.center,
              children: [
                main,
                Align(
                  // Düyün sağa əyilibsə təkrar solda, əks halda sağda.
                  alignment: Alignment(off > 0 ? -1 : 1, 0),
                  child: _SideReview(
                    left: off > 0,
                    status: _status(u, i + 1),
                    doneToday: appState.reviewDoneToday(_reviewId(u)),
                    onTap: () => _tap(context, u, i + 1),
                  ),
                ),
              ],
            ),
    );
  }

  /// Bölmə təkrarının günlük qeydi.
  static String _reviewId(_Unit u) => 'unit_u${u.id}';

  LessonStatus _status(_Unit u, int idx) {
    final node = u.nodes[idx];
    final s = appState;
    if (node.kind == _NodeKind.lesson) return s.statusOf(node.lesson!);
    // Təkrar və Quran düyünləri bölmənin bir dərsi bitəndən sonra açılır.
    if (node.kind != _NodeKind.chest &&
        u.nodes.any((n) => n.kind == _NodeKind.lesson && s.isDone(n.lesson!))) {
      return LessonStatus.done;
    }
    return LessonStatus.locked;
  }

  void _tap(BuildContext context, _Unit u, int idx) {
    final node = u.nodes[idx];
    final st = _status(u, idx);
    final m = ScaffoldMessenger.of(context);
    final lesson = node.kind == _NodeKind.lesson
        ? lessonByN(node.lesson!)
        : null;
    if (lesson != null && st != LessonStatus.locked) {
      // Bitmiş dərs: səviyyə seçimi (2–3-cü səviyyə, təkrar, izah).
      // Müəllim baxışında hər dərs belə açılır — istənilən səviyyəyə baxmaq olur.
      if (st == LessonStatus.done || appState.teacherMode) {
        openLevelSheet(context, lesson);
        return;
      }
      if (appState.outOfHearts) {
        openHeartsSheetAndRoute(context, lesson: lesson.n);
        return;
      }
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
    } else if (st == LessonStatus.locked) {
      m.showSnackBar(
        const SnackBar(
          content: Text('Əvvəlki addımları bitir — sonra açılacaq.'),
        ),
      );
    } else if (node.kind == _NodeKind.review) {
      // Bölmənin öz təkrarı: yalnız bu bölmənin bitmiş dərsləri, qarışıq
      // suallar (sözlər, dinləmə, qrammatika, yazma). Ürək itmir.
      final done = [
        for (final n in u.nodes)
          if (n.kind == _NodeKind.lesson && appState.isDone(n.lesson!))
            ?lessonByN(n.lesson!),
      ];
      final unit = u.book == 1
          ? 'Bölmə ${u.n}'
          : 'Kitab ${u.book} · Bölmə ${u.n}';
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExerciseScreen(
            review: unitReview(Random(), done),
            reviewPart: _reviewId(u),
            reviewTitle: '$unit təkrarı',
          ),
        ),
      );
    } else if (node.kind == _NodeKind.quran) {
      // Bölmənin bitmiş dərslərinin ayələri (düyün ən azı biri bitəndə açılır).
      final done = [
        for (final n in u.nodes)
          if (n.kind == _NodeKind.lesson && appState.isDone(n.lesson!))
            ?lessonByN(n.lesson!),
      ];
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => QuranPracticeScreen(
            unit: u.id,
            title: u.book == 1
                ? 'Bölmə ${u.n}'
                : 'Kitab ${u.book} · Bölmə ${u.n}',
            lessons: done,
            // Kitab 1 — yeni başlayan: yalnız keçilmiş sözü ayədə tanımaq.
            // Səsdən ayə tapmaq və ayə tərcüməsi Kitab 2-dən qoşulur.
            easy: u.book == 1,
          ),
        ),
      );
    } else {
      m.showSnackBar(
        SnackBar(
          content: Text('${lessonLabel(node.lesson ?? 0)} məzmunu hazırlanır.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        var globalIdx = 0;
        return SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _TopStats(),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, c) {
                    final half = c.maxWidth / 2 - 60;
                    return ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
                      children: [
                        for (final u in _units) ...[
                          if (u.n == 1 && u.book > 1) _BookHeader(u.book),
                          _UnitBanner(
                            unit: u,
                            done: u.nodes
                                .where(
                                  (n) =>
                                      n.kind == _NodeKind.lesson &&
                                      appState.isDone(n.lesson!),
                                )
                                .length,
                            total: u.nodes
                                .where((n) => n.kind == _NodeKind.lesson)
                                .length,
                          ),
                          const SizedBox(height: 28),
                          for (var i = 0; i < u.nodes.length; i++)
                            // Təkrar yolun üstündə deyil — əvvəlki düyünün
                            // yanında, kənarda yan budaq kimi çəkilir.
                            if (u.nodes[i].kind != _NodeKind.review)
                              _row(
                                context,
                                u,
                                i,
                                _offsets[globalIdx++ % _offsets.length],
                                half,
                              ),
                          const SizedBox(height: 20),
                        ],
                        Center(
                          child: Text(
                            '${course.length} dərs · Mədinə metodu · Kitab 1–2',
                            textAlign: TextAlign.center,
                            style: ui(13, color: C.faint),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TopStats extends StatelessWidget {
  const _TopStats();

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: appState,
    builder: (context, _) => _bar(context),
  );

  Widget _bar(BuildContext context) {
    final s = appState;
    Widget stat(IconData icon, String v, Color c, [VoidCallback? onTap]) =>
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 12),
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(color: c.withValues(alpha: 0.22)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Pop(
                  trigger: v,
                  scale: 1.3,
                  child: Icon(icon, color: c, size: 22),
                ),
                const SizedBox(width: 6),
                Text(
                  v,
                  style: ui(16, color: c, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      decoration: const BoxDecoration(
        color: C.bg,
        border: Border(bottom: BorderSide(color: C.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tint(P.green, 0.30), tint(P.green, 0.12)],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: P.green.withValues(alpha: 0.5),
                width: 1.5,
              ),
            ),
            child: ArabicText(
              'ع',
              style: ar(20, color: P.green).copyWith(height: 1.2),
              align: TextAlign.center,
            ),
          ),
          stat(
            Icons.local_fire_department_rounded,
            '${s.streak}',
            s.studiedToday ? P.orange : C.faint,
            () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  s.studiedToday
                      ? 'Bu gün oxudun — seriya: ${s.streak} gün 🔥'
                      : 'Seriyanı davam etdirmək üçün bu gün bir dərs və ya təkrar et.',
                ),
              ),
            ),
          ),
          stat(Icons.bolt_rounded, '${s.xp}', P.gold),
          stat(
            Icons.favorite_rounded,
            '${s.hearts}',
            s.hearts > 0 ? P.red : C.faint,
            () => openHeartsSheetAndRoute(context),
          ),
        ],
      ),
    );
  }
}

/// Yeni kitabın başlanğıcı: yolun ortasında ayırıcı başlıq.
class _BookHeader extends StatelessWidget {
  final int book;
  const _BookHeader(this.book);

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Container(height: 2, color: C.border));
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 28),
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Column(
              children: [
                Text(
                  'KİTAB $book',
                  style: ui(
                    22,
                    weight: FontWeight.w900,
                  ).copyWith(letterSpacing: 2),
                ),
                const SizedBox(height: 2),
                Text('Mədinə metodu', style: ui(12, color: C.muted)),
              ],
            ),
          ),
          line,
        ],
      ),
    );
  }
}

class _UnitBanner extends StatelessWidget {
  final _Unit unit;
  final int done, total;
  const _UnitBanner({
    required this.unit,
    required this.done,
    required this.total,
  });
  @override
  Widget build(BuildContext context) {
    final c = unit.color;
    final complete = total > 0 && done == total;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(R.card),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [darken(c, 0.04), darken(c, 0.18)],
        ),
        border: Border(bottom: BorderSide(color: darken(c, 0.28), width: 5)),
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Fonda iri, solğun bölmə nömrəsi — bəzək.
          Positioned(
            right: 10,
            top: -34,
            child: Text(
              '${unit.n}',
              style: ui(
                120,
                color: Colors.white.withValues(alpha: 0.08),
                weight: FontWeight.w900,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KİTAB ${unit.book} · BÖLMƏ ${unit.n}',
                  style: ui(
                    12,
                    color: Colors.white.withValues(alpha: 0.8),
                    weight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 48),
                  child: Text(
                    unit.title,
                    style: ui(
                      20,
                      color: Colors.white,
                      weight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(end: total == 0 ? 0 : done / total),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: Colors.black.withValues(
                              alpha: 0.22,
                            ),
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (complete)
                      const Icon(
                        Icons.verified_rounded,
                        color: Colors.white,
                        size: 20,
                      )
                    else
                      Text(
                        '$done/$total dərs',
                        style: ui(
                          13,
                          color: Colors.white,
                          weight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PathNode extends StatefulWidget {
  final _Node node;
  final LessonStatus status;
  final Color color;
  final VoidCallback onTap;

  /// Bu dərsdəki düzəldilməmiş səhv sayı (0 = nişan yoxdur).
  final int badge;

  /// Dərs düyünü: keçilmiş səviyyə sayı (0..3).
  final int levels;
  const _PathNode({
    this.badge = 0,
    this.levels = 0,
    required this.node,
    required this.status,
    required this.color,
    required this.onTap,
  });
  @override
  State<_PathNode> createState() => _PathNodeState();
}

class _PathNodeState extends State<_PathNode>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = widget.status;
    final kind = widget.node.kind;
    final locked = st == LessonStatus.locked;
    final current = st == LessonStatus.current;
    final done = st == LessonStatus.done;

    final base = switch (kind) {
      _NodeKind.quran => P.gold,
      _NodeKind.review => P.orange,
      _NodeKind.chest => P.purple,
      _NodeKind.lesson => widget.color,
    };
    final mastered =
        kind == _NodeKind.lesson && widget.levels >= Lesson.levelCount;
    final face = locked ? P.locked : (mastered ? P.gold : base);
    final icon = switch (kind) {
      _NodeKind.lesson =>
        mastered
            ? Icons.workspace_premium_rounded
            : done
            ? Icons.check_rounded
            : (locked ? Icons.lock_rounded : Icons.star_rounded),
      _NodeKind.review => Icons.fitness_center_rounded,
      _NodeKind.quran => Icons.auto_stories_rounded,
      _NodeKind.chest => Icons.redeem_rounded,
    };

    final chunky = Chunky(
      onTap: widget.onTap,
      color: face,
      shadow: locked ? const Color(0xFF1C1F23) : darken(face, 0.2),
      depth: 8,
      radius: const BorderRadius.all(Radius.elliptical(42, 38)),
      padding: EdgeInsets.zero,
      child: SizedBox(
        width: 80,
        height: 72,
        child: Icon(
          icon,
          size: 38,
          color: locked ? const Color(0xFF4A4F56) : Colors.white,
        ),
      ),
    );

    final badged = widget.badge <= 0
        ? chunky
        : Stack(
            clipBehavior: Clip.none,
            children: [
              chunky,
              Positioned(
                top: -6,
                right: -8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: P.red,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: C.bg, width: 2),
                  ),
                  child: Text(
                    '${widget.badge}',
                    style: ui(12, color: Colors.white, weight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          );

    // Bitmiş dərs: ətrafında 3 hissəli səviyyə halqası.
    final button = kind == _NodeKind.lesson && done
        ? LevelRing(widget.levels, color: P.gold, child: badged)
        : badged;

    if (!current) return button;

    // Cari dərs: halqa + üstündə yellənən "BAŞLA" etiketi.
    return SizedBox(
      width: 170,
      height: 162,
      child: Stack(
        alignment: Alignment.bottomCenter,
        clipBehavior: Clip.none,
        children: [
          Positioned(
            bottom: -8,
            child: Breathe(
              amount: 0.06,
              child: Container(
                width: 106,
                height: 102,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(
                    Radius.elliptical(53, 51),
                  ),
                  border: Border.all(color: tint(base, 0.4), width: 6),
                  boxShadow: [
                    BoxShadow(
                      color: base.withValues(alpha: 0.28),
                      blurRadius: 26,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(bottom: 8, child: button),
          AnimatedBuilder(
            animation: _bob,
            builder: (_, child) =>
                Positioned(top: 4 + sin(_bob.value * pi) * 6, child: child!),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: C.surface2,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: C.border, width: 2),
                  ),
                  child: Text(
                    !appState.anyDone ? 'BAŞLA' : 'NÖVBƏTİ',
                    style: ui(
                      14,
                      color: base,
                      weight: FontWeight.w800,
                    ).copyWith(letterSpacing: 1),
                  ),
                ),
                CustomPaint(
                  size: const Size(16, 8),
                  painter: _Tri(C.surface2, C.border),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bölmə təkrarı — yolun kənarında kiçik, dəyirmi, narıncı yan düyün;
/// qırıq xətt onu yola bağlayır. Dərs düyünündən formaca seçilir.
class _SideReview extends StatelessWidget {
  final bool left;
  final LessonStatus status;
  final bool doneToday;
  final VoidCallback onTap;
  const _SideReview({
    required this.left,
    required this.status,
    required this.doneToday,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = status == LessonStatus.locked;
    final face = locked ? P.locked : P.orange;
    final bubble = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Chunky(
              onTap: onTap,
              color: face,
              shadow: locked ? const Color(0xFF1C1F23) : darken(face, 0.2),
              depth: 5,
              radius: const BorderRadius.all(Radius.circular(30)),
              padding: EdgeInsets.zero,
              child: SizedBox(
                width: 58,
                height: 54,
                child: Icon(
                  Icons.replay_rounded,
                  size: 30,
                  color: locked ? const Color(0xFF4A4F56) : Colors.white,
                ),
              ),
            ),
            if (doneToday && !locked)
              Positioned(
                top: -5,
                right: -5,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: P.green,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.bg, width: 2),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'TƏKRAR',
          style: ui(
            10.5,
            color: locked ? C.faint : P.orange,
            weight: FontWeight.w900,
          ).copyWith(letterSpacing: 1),
        ),
      ],
    );
    final dash = Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: CustomPaint(
        size: const Size(26, 3),
        painter: _Dash(locked ? C.border : P.orange.withValues(alpha: 0.6)),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: left ? [bubble, dash] : [dash, bubble],
    );
  }
}

class _Dash extends CustomPainter {
  final Color color;
  _Dash(this.color);
  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..strokeWidth = s.height
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < s.width; x += 8) {
      canvas.drawLine(
        Offset(x, s.height / 2),
        Offset(min(x + 4, s.width), s.height / 2),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_Dash o) => o.color != color;
}

class _Tri extends CustomPainter {
  final Color fill, stroke;
  _Tri(this.fill, this.stroke);
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(0, -2)
      ..lineTo(s.width, -2)
      ..lineTo(s.width / 2, s.height)
      ..close();
    canvas.drawPath(path, Paint()..color = stroke);
    final inner = Path()
      ..moveTo(3, -3)
      ..lineTo(s.width - 3, -3)
      ..lineTo(s.width / 2, s.height - 3)
      ..close();
    canvas.drawPath(inner, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_Tri o) => false;
}
