import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/course.dart';
import '../data/review_bank.dart';
import '../data/demo_data.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/level_sheet.dart';
import 'lesson_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenReview;
  const HomeScreen({super.key, required this.onOpenReview});

  void _openLesson(BuildContext context, LessonInfo info) {
    final lesson = lessonByN(info.n);
    final m = ScaffoldMessenger.of(context);
    if (lesson == null) {
      m.showSnackBar(
        SnackBar(content: Text('${lessonLabel(info.n)} məzmunu hazırlanır.')),
      );
    } else if (appState.statusOf(info.n) == LessonStatus.locked) {
      m.showSnackBar(
        SnackBar(
          content: Text(
            '${lessonLabel(info.n)} əvvəlki dərsi bitirəndən sonra açılır.',
          ),
        ),
      );
    } else if (appState.isDone(info.n) || appState.teacherMode) {
      // Bitmiş dərs (və ya müəllim baxışı): səviyyə seçimi, təkrar və ya izah.
      openLevelSheet(context, lesson);
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final current = lessons.firstWhere(
          (l) => !appState.isDone(l.n),
          orElse: () => lessons.last,
        );
        return CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const LisanyMark(size: 20),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Lisany',
                                    style: ui(
                                      13,
                                      color: C.muted,
                                      weight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Kitab ${bookOf(current.n)}',
                                style: ui(28, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                        Pill(
                          '${appState.streak} gün',
                          icon: Icons.local_fire_department_rounded,
                          color: C.gold,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _ContinueCard(
                      lesson: current,
                      onTap: () => _openLesson(context, current),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _MiniStat(
                            icon: Icons.style_rounded,
                            label: 'Bugünkü təkrar',
                            value: appState.anyDone
                                ? '${reviewParts.where((p) => appState.reviewDoneToday(p.id)).length}/${reviewParts.length} hissə'
                                : '—',
                            color: C.accent,
                            onTap: onOpenReview,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MiniStat(
                            icon: Icons.auto_stories_rounded,
                            label: 'Quran əhatəsi',
                            value:
                                '${(appState.coverage * 100).toStringAsFixed(1)}%',
                            color: C.gold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        const Expanded(
                          child: SectionLabel('Dərslər · Mədinə metodu'),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            '${appState.lessonScores.length}/${lessons.length}',
                            style: ui(12, color: C.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: lessons.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final tile = _LessonTile(
                    lesson: lessons[i],
                    status: appState.statusOf(lessons[i].n),
                    onTap: () => _openLesson(context, lessons[i]),
                  );
                  // Yeni kitabın ilk dərsindən əvvəl başlıq.
                  final book = bookOf(lessons[i].n);
                  if (i == 0 || bookOf(lessons[i - 1].n) == book) return tile;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      SectionLabel('Kitab $book'),
                      tile,
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final LessonInfo lesson;
  final VoidCallback onTap;
  const _ContinueCard({required this.lesson, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final fresh = lesson.n == 1;
    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.all(20),
      color: C.surface,
      borderColor: C.accent.withValues(alpha: 0.35),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Pill(
                fresh ? 'Başla' : 'Növbəti',
                icon: Icons.play_arrow_rounded,
                color: C.accent,
              ),
              const Spacer(),
              Text(lessonLabel(lesson.n), style: ui(13, color: C.muted)),
            ],
          ),
          const SizedBox(height: 14),
          ArabicText(lesson.ar ?? '', style: ar(44, weight: FontWeight.w600)),
          Text(lesson.az ?? '', style: ui(16, weight: FontWeight.w500)),
          const SizedBox(height: 4),
          Builder(
            builder: (_) {
              final l = lessonByN(lesson.n);
              return Text(
                l == null
                    ? 'İzah · Nümunələr · Quranda · Sözlər · Təmrinlər'
                    : 'İzah · ${l.examples.length} nümunə · Quranda · ${l.vocab.length} söz · ${l.exercises.length} təmrin',
                style: ui(13, color: C.muted),
              );
            },
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: const LinearProgressIndicator(
              value: 0.0,
              minHeight: 4,
              backgroundColor: C.surface2,
              color: C.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  final VoidCallback? onTap;
  const _MiniStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) => Panel(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 14),
        Text(value, style: ui(20, weight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label, style: ui(12, color: C.muted)),
      ],
    ),
  );
}

class _LessonTile extends StatelessWidget {
  final LessonInfo lesson;
  final LessonStatus status;
  final VoidCallback onTap;
  const _LessonTile({
    required this.lesson,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final locked = status == LessonStatus.locked;
    final current = status == LessonStatus.current;
    final done = status == LessonStatus.done;
    final numColor = done ? C.accent : (locked ? C.faint : C.text);

    return Panel(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      color: current ? C.surface2 : C.surface,
      borderColor: current ? C.faint : C.border,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? C.accent.withValues(alpha: 0.14)
                  : Colors.transparent,
              border: Border.all(
                color: done
                    ? Colors.transparent
                    : (current ? C.muted : C.border),
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, size: 18, color: C.accent)
                : Text(
                    '${lessonInBook(lesson.n)}',
                    style: ui(13, color: numColor, weight: FontWeight.w600),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.az ?? lessonLabel(lesson.n),
                  style: ui(
                    15,
                    color: locked ? C.faint : C.text,
                    weight: current ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                if (done) ...[
                  const SizedBox(height: 4),
                  LevelDots(
                    appState.levelsDone(lesson.n),
                    size: 6,
                    color: C.accent,
                  ),
                ],
              ],
            ),
          ),
          if (lesson.ar != null)
            ArabicText(
              lesson.ar!,
              style: ar(20, color: locked ? C.faint : C.muted),
            ),
          if (locked) ...[
            const SizedBox(width: 10),
            const Icon(Icons.lock_outline_rounded, size: 16, color: C.faint),
          ],
        ],
      ),
    );
  }
}
