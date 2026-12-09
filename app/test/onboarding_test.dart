import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/demo_data.dart';
import 'package:lisany/screens/onboarding_screen.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/class_demo.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('AppState: açılış və müəllim baxışı', () {
    test(
      'yeni quraşdırmada açılış göstərilir, köhnə istifadəçidə yox',
      () async {
        SharedPreferences.setMockInitialValues({});
        final fresh = AppState();
        await fresh.load();
        expect(fresh.onboarded, isFalse);
        fresh.dispose();

        SharedPreferences.setMockInitialValues({
          'lessonScores': ['1|90'],
        });
        final old = AppState();
        await old.load();
        expect(old.onboarded, isTrue);
        old.dispose();
      },
    );

    test('müəllim bayrağı: müəllim baxışı açılanda və ya bildirəndə', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppState();
      await s.load();
      expect(s.isTeacher, isFalse);
      s.markTeacher();
      expect(s.isTeacher, isTrue);
      s.dispose();

      // Köhnə quraşdırma: müəllim baxışı açıq idi → müəllim sayılır.
      SharedPreferences.setMockInitialValues({'teacherMode': true});
      final old = AppState();
      await old.load();
      expect(old.isTeacher, isTrue);
      old.dispose();
    });

    test('müəllim baxışı: bütün hazır dərslər açıq, ürək itmir', () async {
      SharedPreferences.setMockInitialValues({});
      final s = AppState();
      await s.load();
      expect(s.statusOf(1), LessonStatus.current);
      expect(s.statusOf(5), LessonStatus.locked);

      s.setTeacherMode(true);
      expect(s.statusOf(1), LessonStatus.current);
      expect(s.statusOf(5), LessonStatus.open);
      // Növbəti dərs hələ də ardıcıllıqla birincidir.
      expect(s.nextLesson?.n, 1);

      for (var i = 0; i < AppState.maxHearts + 2; i++) {
        s.loseHeart();
      }
      expect(s.hearts, AppState.maxHearts);
      expect(s.outOfHearts, isFalse);

      // Yaddaşda qalır.
      final again = AppState();
      await again.load();
      expect(again.teacherMode, isTrue);
      again.dispose();

      s.setTeacherMode(false);
      expect(s.statusOf(5), LessonStatus.locked);
      s.dispose();
    });
  });

  Future<void> pumpOnboarding(WidgetTester t) async {
    // Qlobal appState-i load() etmirik — o, 20 saniyəlik sayğac qoyur (test "Timer pending").
    appState
      ..onboarded = false
      ..teacherMode = false
      ..isTeacher = false;
    await t.pumpWidget(
      MaterialApp(theme: buildTheme(), home: const OnboardingScreen()),
    );
    // Şriftlər asset-dən asinxron yüklənir.
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump(const Duration(milliseconds: 600));
  }

  /// Yeni addımda yeni şrift çəkiləri asinxron yüklənir; onların kadrı bitsin, sonra ağacı sil.
  Future<void> done(WidgetTester t) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> settle(WidgetTester t) async {
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump();
  }

  testWidgets('üstünlüklər böyük hərflə, vurğu 2 saniyədən bir sürüşür', (
    t,
  ) async {
    await pumpOnboarding(t);
    for (final s in [
      'REKLAMSIZ VƏ PULSUZ',
      'AÇIQ MƏNBƏLİ',
      'VERİLƏRİN ŞİFRƏLİDİR',
      'HEÇ BİR MƏLUMAT TOPLANMIR',
    ]) {
      expect(find.text(s), findsOneWidget);
    }
    final hl = find.byKey(const Key('perk-highlight'));
    double top() => t.getTopLeft(hl).dy;
    final y0 = top();
    await t.pump(const Duration(seconds: 2));
    await t.pump(const Duration(seconds: 1));
    final y1 = top();
    expect(y1, greaterThan(y0));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(top(), greaterThan(y1));
    await done(t);
  });

  testWidgets('axın: bildiriş → müəllimsən? → müəllim modu aktivləşir', (
    t,
  ) async {
    await pumpOnboarding(t);
    await t.tap(find.text('BAŞLA'));
    await settle(t);
    expect(find.text('Hər gün xatırladaq?'), findsOneWidget);

    await t.tap(find.text('Sonra'));
    await settle(t);
    // Testdə hesab backend-i yoxdur — hesab addımı atlanır.
    expect(find.text('Müəllimsən?'), findsOneWidget);

    // Geri düyməsi əvvəlki addıma qaytarır.
    await t.tap(find.byKey(const Key('onboarding-back')));
    await settle(t);
    expect(find.text('Hər gün xatırladaq?'), findsOneWidget);
    await t.tap(find.text('Sonra'));
    await settle(t);

    await t.tap(find.byKey(const Key('onboarding-teacher-yes')));
    await settle(t);
    expect(appState.isTeacher, isTrue);
    expect(find.text('Bütün dərslər açıqdır'), findsOneWidget);
    expect(find.text('Bütün sualları və testləri incələ'), findsOneWidget);
    expect(appState.onboarded, isFalse);

    await t.tap(find.byKey(const Key('onboarding-teacher-activate')));
    await t.pump();
    expect(appState.teacherMode, isTrue);
    expect(appState.onboarded, isTrue);

    appState
      ..teacherMode = false
      ..isTeacher = false;
    await done(t);
  });

  testWidgets('sinif demosu: səhnələr keçir, fasilə dayandırır', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(body: SingleChildScrollView(child: ClassDemo())),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    expect(find.text('Sinif yarat'), findsOneWidget);
    expect(find.text('MÜƏLLİMİN TELEFONU'), findsOneWidget);

    await t.pump(ClassDemo.scene);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Kodu şagirdlərə ver'), findsOneWidget);
    expect(find.text('K7M2-QX9P'), findsOneWidget);

    await t.pump(ClassDemo.scene);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Şagird kodu yazır'), findsOneWidget);
    expect(find.text('ŞAGİRDİN TELEFONU'), findsOneWidget);

    // Fasilə: vaxt keçsə də səhnə dəyişmir.
    await t.tap(find.byKey(const Key('class-demo-play')));
    await t.pump();
    expect(find.text('FASİLƏ'), findsOneWidget);
    await t.pump(ClassDemo.scene * 2);
    expect(find.text('Şagird kodu yazır'), findsOneWidget);

    await done(t);
  });

  testWidgets('şagird demosu: «sənin telefonun», lövhə səhnəsi', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(
          body: SingleChildScrollView(child: ClassDemo.student()),
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pump();
    expect(find.text('Müəllimindən kod al'), findsOneWidget);
    expect(find.text('0:00 / 0:24'), findsOneWidget);

    await t.pump(ClassDemo.scene);
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('SƏNİN TELEFONUN'), findsOneWidget);

    await t.pump(ClassDemo.scene);
    await t.pump(const Duration(milliseconds: 2500));
    expect(find.text('Sinif yoldaşlarım da məni görsün'), findsOneWidget);

    // 12.9 s → 14.9 s: 4-cü səhnə (14.4–19.2 s).
    await t.pump(const Duration(milliseconds: 1500));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('Sinfinlə birlikdə oxu'), findsOneWidget);
    expect(find.textContaining('@aysel', findRichText: true), findsOneWidget);
    expect(find.textContaining('SƏN', findRichText: true), findsWidgets);

    await done(t);
  });

  // Hər kadr: toxunuş dalğası, sürüşən sətirlər və s. heç bir anda səhnəni daşırmasın
  // (overflow testi yıxır). Telefonda 15 px daşma yalnız toxunuş anında görünürdü.
  for (final student in [false, true]) {
    testWidgets('demo kadr-kadr daşmır (şagird: $student)', (t) async {
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: student ? const ClassDemo.student() : const ClassDemo(),
            ),
          ),
        ),
      );
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
      final n = student ? 5 : 7;
      final steps = ClassDemo.scene.inMilliseconds * n ~/ 100;
      for (var i = 0; i < steps; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await done(t);
    });
  }

  testWidgets('müəllim deyiləm → müəllim modu açılmadan bitir', (t) async {
    await pumpOnboarding(t);
    await t.tap(find.text('BAŞLA'));
    await settle(t);
    await t.tap(find.text('Sonra'));
    await settle(t);
    await t.tap(find.byKey(const Key('onboarding-teacher-no')));
    await t.pump();
    expect(appState.onboarded, isTrue);
    expect(appState.teacherMode, isFalse);
    expect(appState.isTeacher, isFalse);
    await done(t);
  });
}
