import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/audio.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Təmrin ekranının görünüş qaydaları: boşluq xətti, söz bankı, izah və
/// tərcümə (istifadəçi rəyi, 2026-12-10).
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  tearDown(() => appState.mistakes.clear());

  Future<void> open(WidgetTester t, List<Ex> qs) async {
    // Telefon ölçüsü — standart 800×600-də söz bankı düymənin altında qalır.
    t.view.physicalSize = const Size(430, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: ExerciseScreen(
          review: qs,
          reviewPart: 'test',
          reviewTitle: 'Test',
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 400));
  }

  Future<void> close(WidgetTester t) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
    await t.pumpWidget(const SizedBox());
    await t.pump();
  }

  testWidgets('cümlənin sonundakı boşluq da xətlə çəkilir', (t) async {
    const q = Ex(
      'b1',
      ExKind.ending,
      promptAr: 'هَذَا ___',
      options: ['نَجْمٌ', 'نَجْمًا'],
      tr: 'Bu ulduzdur.',
      hint: 'Xəbər mərfu olur — sonluq ـٌ.',
      focus: ['ـٌ', 'نَجْمٌ'],
    );
    await open(t, [q]);
    final blank = find.byKey(const ValueKey('blank'));
    expect(blank, findsOneWidget);
    expect(t.getSize(blank).width, greaterThanOrEqualTo(72));
    final box = t.widget<Container>(blank).decoration! as BoxDecoration;
    expect((box.border! as Border).bottom.width, greaterThan(0));
    await close(t);
  });

  testWidgets(
    'cümlə qurmada seçilən söz yerində boz qalır, qonşular tərpənmir',
    (t) async {
      const q = Ex(
        'o1',
        ExKind.order,
        promptAz: 'Bu daşdır, o isə qapıdır.',
        options: ['وَذَلِكَ', 'بَابٌ', 'هَذَا', 'حَجَرٌ'],
        orderAnswer: 'هَذَا حَجَرٌ وَذَلِكَ بَابٌ',
        focus: ['وَ', 'حَجَرٌ', 'بَابٌ'],
      );
      await open(t, [q]);
      await t.pump(const Duration(seconds: 2)); // giriş animasiyaları bitsin
      final before = {for (final w in q.options) w: t.getTopLeft(find.text(w))};
      await t.tap(find.text('هَذَا'));
      await t.pump(const Duration(seconds: 2));
      expect(find.byKey(const ValueKey('used-chip')), findsOneWidget);
      for (final w in ['وَذَلِكَ', 'بَابٌ', 'حَجَرٌ']) {
        expect(t.getTopLeft(find.text(w)), before[w], reason: w);
      }
      // Boz yer toxunuşa cavab vermir — söz ikinci dəfə əlavə olunmur.
      await t.tap(find.text('حَجَرٌ'));
      await t.pump(const Duration(seconds: 2));
      expect(find.byKey(const ValueKey('used-chip')), findsNWidgets(2));
      expect(t.getTopLeft(find.text('بَابٌ')), before['بَابٌ']);
      await close(t);
    },
  );

  testWidgets('cümlə qurmada alternativ düzgün sıra da qəbul olunur', (
    t,
  ) async {
    const q = Ex(
      'o2',
      ExKind.order,
      promptAz: 'Tələbələr məsciddə oturdular.',
      options: ['جَلَسَ', 'الطُّلَّابُ', 'فِي', 'الْمَسْجِدِ'],
      orderAnswer: 'جَلَسَ الطُّلَّابُ فِي الْمَسْجِدِ',
      orderAlts: ['جَلَسَ فِي الْمَسْجِدِ الطُّلَّابُ'],
      focus: ['جَلَسَ'],
    );
    expect(q.acceptsOrder('جَلَسَ الطُّلَّابُ فِي الْمَسْجِدِ'), isTrue);
    expect(q.acceptsOrder('فِي الْمَسْجِدِ جَلَسَ الطُّلَّابُ'), isFalse);
    final results = <bool>[];
    AppAudio.instance.onFeedback = results.add;
    addTearDown(() => AppAudio.instance.onFeedback = null);
    await open(t, [q]);
    await t.pump(const Duration(seconds: 2));
    for (final w in ['جَلَسَ', 'فِي', 'الْمَسْجِدِ', 'الطُّلَّابُ']) {
      await t.tap(find.text(w).last);
      await t.pump(const Duration(milliseconds: 300));
    }
    await t.tap(find.text('YOXLA'));
    await t.pump(const Duration(milliseconds: 400));
    expect(results, [true]);
    await close(t);
  });

  testWidgets('səhv cavabda izah və tərcümə görünür', (t) async {
    const q = Ex(
      'c1',
      ExKind.choice,
      promptAr: '___ هَذَا؟ هَذَا رَجُلٌ.',
      options: ['مَنْ', 'مَا'],
      tr: 'Bu kimdir? Bu kişidir.',
      hint: 'İnsan haqqında soruşulur — مَنْ.',
      focus: ['مَنْ', 'رَجُلٌ'],
    );
    AppAudio.instance.onFeedback = (_) {};
    addTearDown(() => AppAudio.instance.onFeedback = null);
    await open(t, [q]);
    await t.tap(find.text('مَا'));
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump(const Duration(milliseconds: 400));
    expect(
      find.textContaining('Bu kimdir? Bu kişidir.', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('İnsan haqqında soruşulur', findRichText: true),
      findsOneWidget,
    );
    await close(t);
  });

  test('müəllif izahı olmayan sualda izah sözlərin mənasından qurulur', () {
    const q = Ex(
      'l1',
      ExKind.listen,
      promptAr: 'مَنْ هَذَا؟',
      options: ['Bu kimdir?', 'Bu nədir?'],
      focus: ['مَنْ'],
    );
    expect(explainOf(q), contains('kim?'));
    const m = Ex(
      'm1',
      ExKind.match,
      pairs: {'رَجُلٌ': 'kişi', 'وَلَدٌ': 'oğlan'},
    );
    expect(explainOf(m), isNull);
    expect(explainOf(m, confused: ['وَلَدٌ']), contains('oğlan'));
  });
}
