import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/activity.dart';
import '../theme.dart';
import 'common.dart';

const _weekdays = ['B.e', 'Ç.a', 'Ç', 'C.a', 'C', 'Ş', 'B'];

/// Son [n] günün tapşırıqları sütunlarla: dərs (yaşıl) + təkrar (narıncı).
class ActivityBars extends StatelessWidget {
  final Map<String, DayActivity> days;
  final DateTime end;
  final int n;
  final double height;
  const ActivityBars({
    super.key,
    required this.days,
    required this.end,
    this.n = 7,
    this.height = 130,
  });

  @override
  Widget build(BuildContext context) {
    final keys = lastDays(end, n);
    final vals = [for (final k in keys) days[k] ?? DayActivity.zero];
    final top = max(10, vals.fold(0, (m, d) => max(m, d.tasks)));
    final barH = height - 44;
    final wide = n <= 7;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final (i, d) in vals.indexed)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (d.tasks > 0)
                    FittedBox(
                      child: Text('${d.tasks}', style: ui(10, color: C.muted)),
                    ),
                  const SizedBox(height: 4),
                  _Bar(
                    width: wide ? 22 : 12,
                    lesson: d.answered / top * barH,
                    review: d.reviewAnswered / top * barH,
                    today: i == vals.length - 1,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    wide || i % 2 == (n - 1) % 2
                        ? (wide
                              ? _weekdays[DateTime.parse(keys[i]).weekday - 1]
                              : '${DateTime.parse(keys[i]).day}')
                        : '',
                    style: ui(
                      wide ? 11 : 10,
                      color: i == vals.length - 1 ? C.text : C.muted,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  final double width, lesson, review;
  final bool today;
  const _Bar({
    required this.width,
    required this.lesson,
    required this.review,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    if (lesson + review <= 0) {
      return Container(
        width: width,
        height: 4,
        decoration: BoxDecoration(
          color: C.surface2,
          borderRadius: BorderRadius.circular(6),
        ),
      );
    }
    final a = today ? 1.0 : 0.55;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Column(
        children: [
          if (review > 0)
            Container(
              width: width,
              height: max(3, review),
              color: P.orange.withValues(alpha: a),
            ),
          if (lesson > 0)
            Container(
              width: width,
              height: max(3, lesson),
              color: C.accent.withValues(alpha: a),
            ),
        ],
      ),
    );
  }
}

/// Qrafikin altındakı açıqlama.
class ActivityLegend extends StatelessWidget {
  const ActivityLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color c, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(t, style: ui(11, color: C.muted)),
      ],
    );
    return Wrap(
      spacing: 14,
      children: [dot(C.accent, 'Dərs təmrini'), dot(P.orange, 'Təkrar')],
    );
  }
}

/// "12 tapşırıq · 83% düzgün · 9 dəq" kimi qısa sətir.
String activityLine(DayActivity d) {
  if (d.tasks == 0 && d.lessons == 0 && d.reviews == 0) {
    return 'Fəaliyyət yoxdur';
  }
  return [
    '${d.tasks} tapşırıq',
    if (d.accuracy != null) '${d.accuracy}% düzgün',
    if (d.minutes > 0) '${d.minutes} dəq',
  ].join(' · ');
}
