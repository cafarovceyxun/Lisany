import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/exercises.dart' show gloss;
import '../data/review_bank.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'exercise_screen.dart';

/// Təkrar — test şəklində, hər biri [reviewSize] sualdan ibarət hissələr.
/// Hər açılışda suallar bankdan yenidən seçilir və qarışdırılır.
class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  static const _colors = [P.green, P.blue, P.purple, P.orange, P.red, P.gold];
  static const _icons = [
    Icons.translate_rounded,
    Icons.headphones_rounded,
    Icons.rule_rounded,
    Icons.account_tree_rounded,
    Icons.keyboard_rounded,
    Icons.shuffle_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final open = appState.anyDone;
        final parts = reviewParts;
        final done = parts.where((p) => appState.reviewDoneToday(p.id)).length;
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text('Təkrar', style: ui(28, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                open
                    ? '${parts.length} hissə · hər biri $reviewSize sual · bu gün $done/${parts.length}'
                    : 'Hissələr Dərs 1-dən sonra açılır',
                style: ui(13, color: C.muted),
              ),
              if (open) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: done / parts.length,
                    minHeight: 6,
                    backgroundColor: C.surface2,
                    color: appState.playful ? P.green : C.accent,
                  ),
                ),
              ],
              for (final l in appState.lessonsWithMistakes) ...[
                const SizedBox(height: 14),
                _MistakeTest(lesson: l),
              ],
              const SizedBox(height: 18),
              if (!open)
                Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: _Empty(
                    icon: Icons.quiz_outlined,
                    title: 'Hələ təkrar yoxdur',
                    text:
                        'Dərs 1-i bitir — ${reviewParts.length} test hissəsi burada açılacaq.',
                  ),
                )
              else
                for (final (i, p) in parts.indexed) ...[
                  _PartTile(
                    n: i + 1,
                    part: p,
                    color: _colors[i % _colors.length],
                    icon: _icons[i % _icons.length],
                    doneToday: appState.reviewDoneToday(p.id),
                  ),
                  const SizedBox(height: 10),
                ],
              if (open) ...[
                const SizedBox(height: 6),
                Text(
                  'Səhv cavablar ürək aparmır — "Səhvlər testi"nə düşür. '
                  '${(reviewSize * 0.7).ceil()}+ düz cavab +1 ❤️ qaytarır.',
                  textAlign: TextAlign.center,
                  style: ui(12, color: C.faint, height: 1.4),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _PartTile extends StatelessWidget {
  final int n;
  final ReviewPart part;
  final Color color;
  final IconData icon;
  final bool doneToday;
  const _PartTile({
    required this.n,
    required this.part,
    required this.color,
    required this.icon,
    required this.doneToday,
  });

  void _open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ExerciseScreen(
        review: part.build(Random(), appState.doneLessons),
        reviewPart: part.id,
        reviewTitle: part.title,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Panel(
      onTap: () => _open(context),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
      borderColor: doneToday ? color.withValues(alpha: 0.45) : C.border,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: doneToday ? color : tint(color, 0.16),
            ),
            child: Icon(
              doneToday ? Icons.check_rounded : icon,
              color: doneToday ? Colors.white : color,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'HİSSƏ $n',
                  style: ui(
                    11,
                    color: color,
                    weight: FontWeight.w800,
                  ).copyWith(letterSpacing: 1.2),
                ),
                Text(part.title, style: ui(17, weight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(
                  '${part.about} · $reviewSize sual',
                  style: ui(12.5, color: C.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          doneToday
              ? Text(
                  'Yenə',
                  style: ui(13, color: color, weight: FontWeight.w700),
                )
              : Icon(Icons.chevron_right_rounded, color: color, size: 28),
        ],
      ),
    );
  }
}

/// Səhv edilən yerlər — "Təkrar"da test şəklində (sırf test, ipucu kartı yoxdur).
class _MistakeTest extends StatelessWidget {
  final int lesson;
  const _MistakeTest({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final words = appState.mistakeWords(lesson);
    final n = appState.mistakesFor(lesson).length;
    final preview = [
      for (final w in words)
        if (gloss(w) != null && !w.startsWith('ـ')) w,
    ].take(4).join('  ');
    return Panel(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      borderColor: C.danger.withValues(alpha: 0.4),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              ExerciseScreen(lesson: lesson, practice: true, test: true),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.quiz_rounded, color: C.danger, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Səhvlər testi · Dərs $lesson',
                  style: ui(15, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '$n sual · ${words.length} söz${appState.playful ? ' · hər düzəliş +1 ❤️' : ''}',
                  style: ui(12, color: C.muted),
                ),
                if (preview.isNotEmpty)
                  Text(
                    preview,
                    textDirection: TextDirection.rtl,
                    style: ar(18, color: C.muted).copyWith(height: 1.6),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: C.danger,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              'Test et',
              style: ui(13, color: Colors.white, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final IconData icon;
  final String title, text;
  const _Empty({required this.icon, required this.title, required this.text});
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: C.faint),
        const SizedBox(height: 12),
        Text(title, style: ui(18, weight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text(
          text,
          textAlign: TextAlign.center,
          style: ui(14, color: C.muted),
        ),
      ],
    ),
  );
}
