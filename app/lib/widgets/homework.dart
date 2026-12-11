import 'package:material_ui/material_ui.dart';

import '../data/account/account_service.dart';
import '../data/account/classroom.dart';
import '../data/app_state.dart';
import '../data/course.dart';
import '../theme.dart';
import 'common.dart';
import 'level_sheet.dart';

const _months = [
  'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', //
  'iyul', 'avqust', 'sentyabr', 'oktyabr', 'noyabr', 'dekabr',
];

/// "bu gün", "sabah", "18 dekabr".
String dueText(DateTime due, DateTime now) {
  final d = DateTime(
    due.year,
    due.month,
    due.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
  return switch (d) {
    0 => 'bu gün',
    1 => 'sabah',
    _ => '${due.day} ${_months[due.month - 1]}',
  };
}

/// "Dərsi bitir" / "3-cü səviyyəyə qədər".
String assignmentGoal(int level) =>
    level <= 1 ? 'Dərsi bitir' : '${levelOrdinal(level)}yə qədər';

/// "… · 18 dekabra qədər" / "… · vaxtı keçib (18 dekabr)".
String assignmentLine(ClassAssignment a, DateTime now) {
  final due = a.due;
  final goal = assignmentGoal(a.level);
  if (due == null) return goal;
  if (a.overdue(now)) return '$goal · vaxtı keçib (${dueText(due, now)})';
  final t = dueText(due, now);
  if (t == 'bu gün' || t == 'sabah') return '$goal · $t son gündür';
  // Yönlük hal: «dekabra», amma «aprelə».
  return '$goal · $t${due.month == 4 ? 'ə' : 'a'} qədər';
}

/// Yolun başında: müəllimin verdiyi, hələ bitməmiş ev tapşırıqları. Sinif yoxdursa
/// və ya tapşırıq verilməyibsə heç nə göstərmir.
class HomeworkPanel extends StatelessWidget {
  /// Dərsi açır (yoldakı düyünə toxunmaq kimi; bağlı dərsdə izah verir).
  final void Function(Lesson lesson) onOpen;
  const HomeworkPanel({super.key, required this.onOpen});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([accountService, appState]),
    builder: (context, _) {
      final now = DateTime.now();
      final all = [
        for (final c in accountService.joinedClasses)
          for (final a in c.assignments)
            if (lessonByN(a.lesson) != null) (c, a),
      ];
      if (all.isEmpty) return const SizedBox.shrink();
      final open =
          [
            for (final e in all)
              if (!e.$2.doneBy(appState.levelsDone)) e,
          ]..sort((x, y) {
            final a = x.$2.due, b = y.$2.due;
            if (a != b) {
              if (a == null) return 1;
              if (b == null) return -1;
              return a.compareTo(b);
            }
            return x.$2.lesson.compareTo(y.$2.lesson);
          });
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Panel(
          key: const Key('homework-panel'),
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 6),
          borderColor: C.gold.withValues(alpha: 0.45),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.assignment_rounded, color: C.gold, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Ev tapşırığı',
                      style: ui(15, weight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${all.length - open.length}/${all.length} hazırdır',
                    style: ui(12, color: C.muted),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (open.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Hamısını bitirmisən. Afərin!',
                    style: ui(13, color: C.accent),
                  ),
                ),
              for (final (c, a) in open.take(3))
                _Row(
                  lesson: lessonByN(a.lesson)!,
                  line: assignmentLine(a, now),
                  late: a.overdue(now),
                  from: accountService.joinedClasses.length > 1 ? c.name : null,
                  done: appState.levelsDone(a.lesson),
                  goal: a.level,
                  onTap: () => onOpen(lessonByN(a.lesson)!),
                ),
              if (open.length > 3)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'və daha ${open.length - 3} tapşırıq',
                    style: ui(12, color: C.muted),
                  ),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _Row extends StatelessWidget {
  final Lesson lesson;
  final String line;
  final bool late;
  final String? from;
  final int done, goal;
  final VoidCallback onTap;
  const _Row({
    required this.lesson,
    required this.line,
    required this.late,
    required this.from,
    required this.done,
    required this.goal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lesson.label} · ${lesson.az}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ui(14, weight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  from == null ? line : '$line · $from',
                  style: ui(12, color: late ? C.danger : C.muted),
                ),
              ],
            ),
          ),
          if (goal > 1) ...[
            const SizedBox(width: 8),
            Text(
              '${done.clamp(0, goal)}/$goal',
              style: ui(12, color: C.gold, weight: FontWeight.w700),
            ),
          ],
          const Icon(Icons.chevron_right_rounded, color: C.faint),
        ],
      ),
    ),
  );
}
