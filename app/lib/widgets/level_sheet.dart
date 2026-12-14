import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/course.dart';
import '../data/demo_data.dart';
import '../screens/exercise_screen.dart';
import '../screens/lesson_screen.dart';
import '../theme.dart';
import 'common.dart';
import 'hearts_sheet.dart';

/// Səviyyə adları (1..5).
const levelNames = ['Tanışlıq', 'Məşq', 'Çətin', 'Möhkəmləndirmə', 'Ustalıq'];

String levelName(int level) =>
    levelNames[(level - 1).clamp(0, levelNames.length - 1)];

/// "1-ci səviyyə", "3-cü səviyyə", "4-cü səviyyə".
String levelOrdinal(int level) =>
    '$level-${level == 3 || level == 4 ? 'cü' : 'ci'} səviyyə';

/// Bağlı dərsə toxunanda izah: əvvəlki dərs cari/bitmişdirsə, onda hansı
/// səviyyəni səhvsiz keçmək lazımdır; daha uzaqdırsa — ardıcıl getmək.
String lockedReason(int n) {
  final prev = n - 1;
  if (prev >= 1 && appState.statusOf(prev) != LessonStatus.locked) {
    final need = appState.requiredLevels(prev);
    return '${lessonLabel(n)} bağlıdır: əvvəlki dərsdə (${lessonLabel(prev)}) '
        '${levelOrdinal(need)}ni səhvsiz keç.';
  }
  return '${lessonLabel(n)} bağlıdır — yolda dərsləri ardıcıl keç.';
}

/// Dərsin səviyyə göstəricisi: keçilən səviyyələr dolu nöqtə.
class LevelDots extends StatelessWidget {
  final int done;
  final double size;
  final Color color;
  const LevelDots(this.done, {super.key, this.size = 8, this.color = P.gold});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < Lesson.levelCount; i++)
          Container(
            width: size,
            height: size,
            margin: EdgeInsets.symmetric(horizontal: size * 0.25),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < done ? color : C.surface2,
              border: Border.all(
                color: i < done ? darken(color, 0.1) : C.border,
                width: 1.5,
              ),
            ),
          ),
      ],
    );
  }
}

/// Düyünün ətrafında 3 hissəyə bölünmüş halqa: hər keçilən səviyyə bir
/// hissəni doldurur (yuxarıdan, saat əqrəbi istiqamətində). Dolma animasiyalıdır.
class LevelRing extends StatelessWidget {
  final int done;
  final Widget child;
  final Color color;

  /// Halqa ilə [child] arasındakı boşluq və halqanın qalınlığı.
  final double gap, stroke;
  const LevelRing(
    this.done, {
    super.key,
    required this.child,
    this.color = P.gold,
    this.gap = 6,
    this.stroke = 6,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(end: done.clamp(0, Lesson.levelCount).toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) =>
          CustomPaint(painter: _RingPainter(v, color, stroke), child: child),
      child: Padding(padding: EdgeInsets.all(gap + stroke), child: child),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress; // 0..levelCount
  final Color color;
  final double stroke;
  _RingPainter(this.progress, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    const n = Lesson.levelCount;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    const gapAngle = 0.32; // hissələr arasındakı boşluq (radian)
    const seg = 2 * pi / n;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < n; i++) {
      final start = -pi / 2 + i * seg + gapAngle / 2;
      const sweep = seg - gapAngle;
      canvas.drawArc(rect, start, sweep, false, base..color = C.border);
      final f = (progress - i).clamp(0.0, 1.0);
      if (f > 0) {
        canvas.drawArc(rect, start, sweep * f, false, base..color = color);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.color != color || o.stroke != stroke;
}

/// Bitmiş dərsə toxunanda: səviyyə seç və ya izahı yenidən oxu.
/// Seçim bağlanandan sonra ekran route kimi açılır (vərəqin içində yox).
Future<void> openLevelSheet(BuildContext context, Lesson lesson) async {
  final nav = Navigator.of(context);
  final choice = await showModalBottomSheet<int>(
    context: context,
    backgroundColor: C.surface,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _LevelSheet(lesson: lesson),
  );
  if (choice == null || !context.mounted) return;
  if (appState.outOfHearts) {
    await openHeartsSheetAndRoute(context, lesson: lesson.n);
    return;
  }
  nav.push(
    MaterialPageRoute(
      builder: (_) => choice == 0
          ? LessonScreen(lesson: lesson)
          : ExerciseScreen(lesson: lesson.n, level: choice),
    ),
  );
}

class _LevelSheet extends StatelessWidget {
  final Lesson lesson;
  const _LevelSheet({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final done = appState.levelsDone(lesson.n);
    final next = appState.nextLevel(lesson.n);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${lesson.label} · ${lesson.az}',
              textAlign: TextAlign.center,
              style: ui(18, weight: FontWeight.w700),
            ),
            ArabicText(
              lesson.ar,
              style: ar(22, color: C.muted),
              align: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Center(child: LevelDots(done, size: 10)),
            const SizedBox(height: 6),
            Text(
              next != null
                  ? 'Növbəti: ${levelOrdinal(next)} · ${levelName(next)}'
                  : done >= Lesson.levelCount
                  ? 'Bütün səviyyələr keçilib — istədiyini təkrarla.'
                  : 'Növbəti səviyyə tezliklə əlavə olunacaq.',
              textAlign: TextAlign.center,
              style: ui(13, color: C.muted),
            ),
            if (appState.isDone(lesson.n) &&
                !appState.unlocksNext(lesson.n) &&
                lessonByN(lesson.n + 1) != null &&
                !appState.teacherMode) ...[
              const SizedBox(height: 4),
              Text(
                '${lessonLabel(lesson.n + 1)} üçün '
                '${levelOrdinal(appState.requiredLevels(lesson.n))}ni səhvsiz keç.',
                textAlign: TextAlign.center,
                style: ui(12, color: P.orange, weight: FontWeight.w600),
              ),
            ],
            if (appState.teacherMode) ...[
              const SizedBox(height: 4),
              Text(
                'Müəllim baxışı: bütün səviyyələr açıqdır',
                textAlign: TextAlign.center,
                style: ui(12, color: P.blue, weight: FontWeight.w600),
              ),
            ],
            const SizedBox(height: 16),
            for (var lv = 1; lv <= Lesson.levelCount; lv++) ...[
              _LevelTile(
                level: lv,
                count: lesson.levelExercises(lv).length,
                score: lv == 1 ? appState.lessonScores[lesson.n] : null,
                opensNext:
                    lv == appState.requiredLevels(lesson.n) &&
                    lessonByN(lesson.n + 1) != null,
                state: lv <= done
                    ? _TileState.done
                    : !lesson.hasLevel(lv)
                    ? _TileState.soon
                    : lv == next
                    ? _TileState.next
                    : appState.teacherMode
                    ? _TileState.open
                    : _TileState.locked,
                onTap: () => Navigator.pop(context, lv),
              ),
              const SizedBox(height: 10),
            ],
            TextButton.icon(
              onPressed: () => Navigator.pop(context, 0),
              icon: const Icon(Icons.menu_book_rounded, color: C.muted),
              label: Text(
                done == 0 ? 'İzahı oxu' : 'İzahı yenidən oxu',
                style: ui(14, color: C.muted, weight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// `open` — müəllim baxışında sırası çatmamış, amma açıq səviyyə;
/// `soon` — məzmunu hələ yazılmayıb.
enum _TileState { done, next, open, locked, soon }

class _LevelTile extends StatelessWidget {
  final int level, count;
  final int? score;
  final _TileState state;
  final VoidCallback onTap;

  /// Bu səviyyə səhvsiz keçiləndə növbəti dərs açılır.
  final bool opensNext;
  const _LevelTile({
    required this.level,
    required this.count,
    required this.score,
    required this.opensNext,
    required this.state,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final soon = state == _TileState.soon;
    final locked = state == _TileState.locked || soon;
    final color = switch (state) {
      _TileState.done => P.gold,
      _TileState.next => P.green,
      _TileState.open => P.blue,
      _TileState.locked || _TileState.soon => C.faint,
    };
    final action = switch (state) {
      _TileState.done => 'TƏKRARLA',
      _TileState.next => 'BAŞLA',
      _TileState.open => 'BAX',
      _TileState.soon => 'TEZLİKLƏ',
      _TileState.locked => '',
    };
    return Opacity(
      opacity: locked ? 0.55 : 1,
      child: Chunky(
        onTap: locked
            ? () => ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    soon
                        ? '${levelOrdinal(level)} hazırlanır — tezliklə əlavə olunacaq.'
                        : 'Əvvəlcə ${levelOrdinal(level - 1)}ni keç.',
                  ),
                ),
              )
            : onTap,
        color: state == _TileState.next ? tint(P.green, 0.18) : C.surface2,
        shadow: C.border,
        border: state == _TileState.next ? P.green : C.border,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: locked ? C.surface : color.withValues(alpha: 0.18),
              ),
              child: Center(
                child: switch (state) {
                  _TileState.done => Icon(
                    Icons.check_rounded,
                    color: color,
                    size: 24,
                  ),
                  _TileState.locked || _TileState.soon => const Icon(
                    Icons.lock_rounded,
                    color: C.faint,
                    size: 20,
                  ),
                  _TileState.next || _TileState.open => Text(
                    '$level',
                    style: ui(18, color: color, weight: FontWeight.w800),
                  ),
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${levelOrdinal(level)} · ${levelName(level)}',
                    style: ui(15, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      if (!soon) '$count təmrin',
                      if (opensNext) 'növbəti dərsi açır',
                      if (score != null) 'ən yaxşı: $score%',
                    ].join(' · '),
                    style: ui(12, color: C.muted),
                  ),
                ],
              ),
            ),
            if (action.isNotEmpty)
              Text(
                action,
                style: ui(
                  12,
                  color: color,
                  weight: FontWeight.w800,
                ).copyWith(letterSpacing: 0.6),
              ),
          ],
        ),
      ),
    );
  }
}
