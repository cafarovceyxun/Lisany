import 'dart:math';

import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/audio.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/data/review_bank.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/arabic_keyboard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(() {
    AppAudio.instance.onFeedback = null;
    appState.mistakes.clear();
  });

  test('yazma müqayisəsi hərəkəsizdir, amma yazılışı fərqləndirir', () {
    expect(typedNorm('كِتَابٌ'), typedNorm('كتاب'));
    expect(typedNorm('مَا'), typedNorm('ما'));
    expect(typedNorm('أَخٌ'), isNot(typedNorm('اخ'))); // həmzə yazılmalıdır
    expect(typedNorm('مَدِينَةٌ'), isNot(typedNorm('مدينه'))); // ة ≠ ه
    expect(typedNorm('عَلَى'), isNot(typedNorm('علي'))); // ى ≠ ي
  });

  test('klaviaturada hər yazılan sözün hərfləri var', () {
    final keys = {
      ...ArabicKeyboard.rows.expand((r) => r),
      ...ArabicKeyboard.hamza,
    };
    final words = {
      for (final l in course)
        for (final v in l.vocab)
          if (typeable(v.ar)) v.ar,
    };
    expect(words, isNotEmpty);
    for (final w in words) {
      for (final ch in typedNorm(w).split('')) {
        expect(keys, contains(ch), reason: '$w → $ch');
      }
    }
  });

  test('2–5-ci səviyyəyə dərsin öz sözlərindən yazma sualları qoşulur', () {
    for (final l in course) {
      final mine = {for (final v in l.vocab) v.ar};
      final typeableWords = {
        for (final v in l.vocab)
          if (typeable(v.ar)) v.ar,
      };
      final times = <String, int>{};
      expect(typingFor(l, 1), isEmpty);
      for (var lv = 2; lv <= Lesson.levelCount; lv++) {
        final qs = typingFor(l, lv);
        final words = [for (final q in qs) q.options.single];
        // Bir səviyyədə eyni söz iki dəfə yazılmır.
        expect(words.toSet().length, words.length, reason: '${l.n}/$lv');
        for (final q in qs) {
          expect(q.kind, ExKind.type);
          expect(mine, contains(q.options.single), reason: q.id);
          // Səhv qeydindən yenidən qurulur.
          expect(questionById(l.n, q.id, Random(2))?.options, q.options);
          times.update(q.options.single, (n) => n + 1, ifAbsent: () => 1);
        }
      }
      // Hər söz 2–5-ci səviyyələr boyu düz 3 dəfə.
      expect(times.keys.toSet(), typeableWords, reason: '${l.n}');
      for (final e in times.entries) {
        expect(e.value, typingRepeats, reason: '${l.n} ${e.key}');
      }
      // Səviyyələr təxminən bərabər uzunluqdadır.
      final sizes = [for (var lv = 2; lv <= 5; lv++) typingFor(l, lv).length];
      expect(sizes.reduce(max) - sizes.reduce(min), lessThanOrEqualTo(1));
    }
  });

  test('bölmə təkrarı yalnız verilən dərslərdəndir', () {
    for (var seed = 0; seed < 10; seed++) {
      final qs = unitReview(Random(seed), [lesson1, lesson2]);
      expect(qs.length, reviewSize);
      for (final q in qs) {
        expect([1, 2], contains(lessonOfQuestion(q.id)), reason: q.id);
      }
    }
  });

  testWidgets('klaviatura ilə yazılan söz yoxlanır: düz → true, səhv → false', (
    t,
  ) async {
    final events = <bool>[];
    AppAudio.instance.onFeedback = events.add;
    t.view.physicalSize = const Size(1290, 2796);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: ExerciseScreen(
          review: [typeQuestion('بَيْتٌ'), typeQuestion('بَابٌ')],
          reviewPart: 'test',
          reviewTitle: 'Bölmə 1 təkrarı',
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(milliseconds: 300));

    // Təkrar öz zolağı ilə açılır.
    expect(find.text('TƏKRAR'), findsOneWidget);
    expect(find.text('Bölmə 1 təkrarı'), findsOneWidget);

    Future<void> type(String s) async {
      for (final ch in s.split('')) {
        await t.tap(
          find.descendant(
            of: find.byType(ArabicKeyboard),
            matching: find.text(ch),
          ),
        );
        await t.pump();
      }
    }

    // 1-ci sual: بيت (hərəkəsiz) → düz.
    await type('بيت');
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true]);
    expect(
      find.byType(ArabicKeyboard),
      findsNothing,
    ); // yoxlamadan sonra gizlənir
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('DAVAM ET'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump();

    // 2-ci sual: باث yazıb sonuncunu silib ب → باب düz olardı; burada بات → səhv.
    await type('باث');
    await t.tap(find.byIcon(Icons.backspace_outlined));
    await t.pump();
    await type('ت');
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true, false]);

    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(seconds: 2));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
