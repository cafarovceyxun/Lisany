import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/widgets/level_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Növbəti dərs əvvəlkinin 3-cü səviyyəsi səhvsiz keçiləndə açılır
/// (2026-12-14): bağlı dərsin izahı və nəticə ekranının «keçilmədi» halı.
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() {
    // Qlobal appState: load() çağırılmır (ürək sayğacı qoyur) — sahələr birbaşa.
    appState.lessonScores.clear();
    appState.lessonLevels.clear();
    appState.mistakes.clear();
    appState.teacherMode = false;
  });

  test('bağlı dərsin izahı hansı səviyyənin qaldığını deyir', () {
    appState.lessonScores[1] = 100;
    appState.lessonLevels[1] = 1;
    expect(
      lockedReason(2),
      'Dərs 2 bağlıdır: əvvəlki dərsdə (Dərs 1) 3-cü səviyyəni səhvsiz keç.',
    );
    // Daha uzaq dərs: ardıcıl getmək.
    expect(lockedReason(4), 'Dərs 4 bağlıdır — yolda dərsləri ardıcıl keç.');
  });

  Future<void> show(WidgetTester t, Widget w) async {
    t.view.physicalSize = const Size(1200, 2600);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(home: w));
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(seconds: 3));
  }

  testWidgets('səhvli səviyyə: «keçilmədi», yenidən cəhd', (t) async {
    await show(
      t,
      const ResultScreen(
        correct: 13,
        total: 15,
        coverageBefore: 0,
        lesson: 1,
        passed: false,
      ),
    );
    expect(find.text('Səviyyə keçilmədi'), findsOneWidget);
    expect(find.textContaining('2 səhv'), findsOneWidget);
    expect(find.text('YENİDƏN CƏHD ET'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });

  testWidgets('3-cü səviyyə keçildi: növbəti dərs açıldı', (t) async {
    appState.lessonScores[1] = 100;
    appState.lessonLevels[1] = 3;
    await show(
      t,
      const ResultScreen(
        correct: 15,
        total: 15,
        coverageBefore: 0,
        lesson: 1,
        level: 3,
        levelUp: true,
        passed: true,
        openedNext: true,
      ),
    );
    expect(find.text('Dərs 2 açıldı!'), findsOneWidget);
    expect(find.text('Səviyyə keçilmədi'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
}
