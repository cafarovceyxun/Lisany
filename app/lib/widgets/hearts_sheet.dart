import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../screens/exercise_screen.dart';
import '../theme.dart';
import 'common.dart';
import 'mistake_words.dart';

/// İstifadəçinin pəncərədə seçimi.
sealed class HeartsChoice {
  const HeartsChoice();
}

class HeartsNone extends HeartsChoice {
  const HeartsNone();
}

class HeartsReview extends HeartsChoice {
  const HeartsReview();
}

class HeartsPractice extends HeartsChoice {
  final int lesson;
  const HeartsPractice(this.lesson);
}

/// Ürəklər pəncərəsi. Ürək bitəndə və ya üst paneldə ❤️-ə toxunanda açılır.
/// [lesson] — istifadəçinin olduğu dərs; onun səhvləri birinci təklif olunur.
Future<HeartsChoice> showHeartsSheet(
  BuildContext context, {
  int? lesson,
}) async {
  final r = await showModalBottomSheet<HeartsChoice>(
    context: context,
    backgroundColor: C.surface,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _HeartsSheet(lesson: lesson),
  );
  return r ?? const HeartsNone();
}

/// Seçimə görə yönləndirir. [closeLesson] — dərsin içindəyiksə, onu bağla.
void routeHeartsChoice(
  NavigatorState nav,
  HeartsChoice c, {
  bool closeLesson = false,
}) {
  if (closeLesson || c is! HeartsNone) nav.popUntil((r) => r.isFirst);
  switch (c) {
    case HeartsPractice(:final lesson):
      nav.push(
        MaterialPageRoute(
          builder: (_) => ExerciseScreen(lesson: lesson, practice: true),
        ),
      );
    case HeartsReview():
      shellTab.value = 1;
    case HeartsNone():
  }
}

Future<void> openHeartsSheetAndRoute(
  BuildContext context, {
  int? lesson,
}) async {
  final nav = Navigator.of(context);
  routeHeartsChoice(nav, await showHeartsSheet(context, lesson: lesson));
}

class _HeartsSheet extends StatefulWidget {
  final int? lesson;
  const _HeartsSheet({this.lesson});
  @override
  State<_HeartsSheet> createState() => _HeartsSheetState();
}

class _HeartsSheetState extends State<_HeartsSheet> {
  late final Timer _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _t.cancel();
    super.dispose();
  }

  static String _fmt(Duration d) =>
      '${d.inMinutes.toString().padLeft(2, '0')}:'
      '${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = appState;
    final next = s.nextHeartIn;
    final empty = s.hearts <= 0;
    final full = s.hearts >= AppState.maxHearts;
    final hasCards = s.learned.isNotEmpty;
    // Olduğun dərsin səhvləri; yoxdursa, səhvi olan ilk dərs.
    final withMistakes = s.lessonsWithMistakes;
    final practiceLesson = withMistakes.contains(widget.lesson)
        ? widget.lesson
        : (withMistakes.isEmpty ? null : withMistakes.first);
    final fixable = practiceLesson == null
        ? 0
        : s.mistakesFor(practiceLesson).length;
    final gain = (AppState.maxHearts - s.hearts).clamp(0, fixable);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              empty ? Icons.heart_broken_rounded : Icons.favorite_rounded,
              size: 56,
              color: P.red,
            ),
            const SizedBox(height: 10),
            Text(
              empty
                  ? 'Ürəklərin bitdi'
                  : full
                  ? 'Ürəklərin doludur'
                  : 'Ürəklər',
              style: ui(22, weight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              practiceLesson != null
                  ? 'Hər səhv 1 ürək aparır. Səhv etdiyin sözləri öyrən — hər düzəltdiyin səhv ürəyini geri qaytarır.'
                  : empty
                  ? 'Hər səhv cavab 1 ürək aparır. Təkrar edərək ürək qazan və ya bərpanı gözlə.'
                  : 'Hər səhv cavab 1 ürək aparır. Hər 30 dəqiqədən bir 1 ürək bərpa olunur.',
              textAlign: TextAlign.center,
              style: ui(14, color: C.muted, height: 1.4),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < AppState.maxHearts; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 34,
                      color: i < s.hearts ? P.red : C.surface2,
                    ),
                  ),
              ],
            ),
            if (next != null) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.schedule_rounded, size: 16, color: C.muted),
                  const SizedBox(width: 6),
                  Text('Növbəti ürək: ', style: ui(14, color: C.muted)),
                  Text(
                    _fmt(next),
                    style: ui(14, weight: FontWeight.w800).copyWith(
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
            if (practiceLesson != null) ...[
              const SizedBox(height: 18),
              Text(
                'Dərs $practiceLesson · səhv etdiyin sözlər',
                style: ui(13, color: C.muted),
              ),
              const SizedBox(height: 8),
              WordGlossList(s.mistakeWords(practiceLesson), compact: true),
            ],
            const SizedBox(height: 22),
            if (practiceLesson != null)
              PrimaryButton(
                gain > 0 ? 'Səhvləri düzəlt · +$gain ❤️' : 'Səhvləri düzəlt',
                color: P.red,
                onPressed: () =>
                    Navigator.pop(context, HeartsPractice(practiceLesson)),
              )
            else if (!full)
              PrimaryButton(
                hasCards ? 'Təkrar testi · +1 ürək' : 'Təkrar hələ açılmayıb',
                onPressed: hasCards
                    ? () => Navigator.pop(context, const HeartsReview())
                    : null,
              ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: () => Navigator.pop(context, const HeartsNone()),
              child: Text(
                empty ? 'GÖZLƏYƏCƏYƏM' : 'BAĞLA',
                style: ui(
                  14,
                  color: P.blue,
                  weight: FontWeight.w800,
                ).copyWith(letterSpacing: 0.8),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
