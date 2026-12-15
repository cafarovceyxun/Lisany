import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/screens/exercise_screen.dart';
import 'package:lisany/widgets/level_sheet.dart';
import 'package:material_ui/material_ui.dart';

/// Növbəti dərs əvvəlkinin 3-cü səviyyəsi keçiləndə açılır (2026-12-14); 3-dən
/// çox səhvli səviyyə səhvlər düzəldiləndə tamamlanır (2026-12-15).
void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  setUp(() {
    // Qlobal appState: load() çağırılmır (ürək sayğacı qoyur) — sahələr birbaşa.
    appState.lessonScores.clear();
    appState.lessonLevels.clear();
    appState.mistakes.clear();
    appState.pendingLevels.clear();
    appState.hearts = AppState.maxHearts;
    appState.teacherMode = false;
  });

  test('bağlı dərsin izahı hansı səviyyənin qaldığını deyir', () {
    appState.lessonScores[1] = 100;
    appState.lessonLevels[1] = 1;
    expect(
      lockedReason(2),
      'Dərs 2 bağlıdır: əvvəlki dərsdə (Dərs 1) 3-cü səviyyəni keç.',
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

  void mistakes(int n) {
    for (final e in lessonByN(1)!.exercises.take(n)) {
      appState.addMistake(1, e.id, e.focus);
    }
  }

  testWidgets('4 səhv: əsas düymə səhvləri düzəltməkdir', (t) async {
    mistakes(4);
    await show(
      t,
      const ResultScreen(
        correct: 11,
        total: 15,
        coverageBefore: 0,
        lesson: 1,
        passed: false,
      ),
    );
    expect(
      find.text('4 səhv. Səhvləri düzəlt — 1-ci səviyyə tamamlansın.'),
      findsOneWidget,
    );
    expect(find.text('SƏHVLƏRİ DÜZƏLT'), findsOneWidget);
    expect(find.text('SƏVİYYƏNİ YENİDƏN KEÇ'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });

  testWidgets('1 səhv: səviyyə keçilir, növbəti səviyyə düyməsi var', (
    t,
  ) async {
    appState.lessonScores[1] = 93;
    appState.lessonLevels[1] = 1;
    mistakes(1);
    await show(
      t,
      const ResultScreen(
        correct: 14,
        total: 15,
        coverageBefore: 0,
        lesson: 1,
        levelUp: true,
        passed: true,
      ),
    );
    expect(find.text('2-Cİ SƏVİYYƏ: MƏŞQ'), findsOneWidget);
    expect(find.text('SƏHVLƏRİ DÜZƏLT'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });

  testWidgets('nəticə ekranı kiçik telefonda daşmır', (t) async {
    appState.lessonScores[1] = 80;
    appState.lessonLevels[1] = 1;
    mistakes(3);
    t.view.physicalSize = const Size(750, 1334);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      const MaterialApp(
        home: ResultScreen(
          correct: 12,
          total: 15,
          coverageBefore: 0,
          lesson: 1,
          levelUp: true,
          passed: true,
        ),
      ),
    );
    await t.pump(const Duration(seconds: 3));
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });

  testWidgets('səhvləri düzəltmək gözləyən səviyyəni tamamlayır', (t) async {
    final e = lessonByN(1)!.exercises
        .firstWhere((e) => e.kind == ExKind.choice);
    // Söz siyahısı boş: növbədə yalnız səhv edilən sual qalır.
    appState.addMistake(1, e.id, const []);
    appState.recordLevelAttempt(1, 70, level: 1);
    expect(appState.isDone(1), isFalse);
    await show(t, const ExerciseScreen(practice: true, test: true));
    await t.tap(find.text(e.options[e.answer]).last);
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(appState.levelsDone(1), 1);
    await t.tap(find.text('DAVAM ET'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump();
    expect(find.text('1-ci səviyyə tamamlandı!'), findsOneWidget);
    expect(find.text('2-Cİ SƏVİYYƏ: MƏŞQ'), findsOneWidget);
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
    await t.pumpWidget(const SizedBox());
    await t.pump();
  });
}
