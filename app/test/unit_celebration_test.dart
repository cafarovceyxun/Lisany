import 'package:lisany/data/course.dart';
import 'package:lisany/data/demo_data.dart';
import 'package:lisany/screens/path_units.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/common.dart';
import 'package:lisany/widgets/unit_celebration.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test(
    'yol bütün dərsləri ardıcıl, bir dəfə əhatə edir; kitab nömrəsi düzdür',
    () {
      final onPath = [for (final u in pathUnits) ...u.lessons];
      expect(onPath, [for (final l in course) l.n]);
      expect(lessons.map((l) => l.n), onPath);
      for (final u in pathUnits) {
        for (final n in u.lessons) {
          expect(bookOf(n), u.book, reason: 'dərs $n');
        }
      }
      expect({for (final u in pathUnits) u.id}.length, pathUnits.length);
    },
  );

  test('kitab daxilindəki nömrə', () {
    expect(lessonLabel(23), 'Dərs 23');
    expect(lessonLabel(24), 'Kitab 2 · Dərs 1');
    expect(lessonLabel(54), 'Kitab 2 · Dərs 31');
    expect(lessonLabel(55), 'Kitab 3 · Dərs 1');
    expect(lessonLabel(71), 'Kitab 3 · Dərs 17');
    expect(lessonLabel(72), 'Kitab 4 · Dərs 1');
    expect(lessonLabel(88), 'Kitab 4 · Dərs 17');
  });

  test('bölmə yalnız son dərsi ilk dəfə bitəndə bayram edir', () {
    // Kitab 1 · Bölmə 1 = dərs 1, 2.
    final done = <int>{1};
    bool isDone(int n) => done.contains(n);
    expect(unitFinishedBy(1, wasDone: false, isDone: isDone), isNull);
    done.add(2);
    expect(unitFinishedBy(2, wasDone: false, isDone: isDone)?.id, 1);
    // Dərsi təkrar keçmək (və ya 2–3-cü səviyyə) bayramı təkrarlamır.
    expect(unitFinishedBy(2, wasDone: true, isDone: isDone), isNull);
    // Kitab 3 · Bölmə 1 = dərs 55–57.
    done.addAll([55, 56, 57]);
    final u = unitFinishedBy(57, wasDone: false, isDone: isDone)!;
    expect(u.label, 'Kitab 3 · Bölmə 1');
  });

  test('təkrar/Quran düyünü: şagirdə bitmiş dərslər, müəllimə hamısı', () {
    final u = unitOfLesson(55)!; // Kitab 3 · Bölmə 1 = 55–57
    bool isDone(int n) => n == 56;
    expect(unitPracticeLessons(u, teacher: false, isDone: isDone), [56]);
    expect(unitPracticeLessons(u, teacher: true, isDone: isDone), u.lessons);
    expect(unitPracticeLessons(u, teacher: false, isDone: (_) => false), []);
    // Müəllimə heç bir dərs keçilməmiş də bütün dərslərin məzmunu düşür.
    for (final n in unitPracticeLessons(
      u,
      teacher: true,
      isDone: (_) => false,
    )) {
      expect(lessonByN(n), isNotNull, reason: 'dərs $n');
    }
  });

  testWidgets(
    'bayram ekranı: Maşallah, bölmə adı, «Davam» növbəti ekranı açır',
    (t) async {
      final unit = unitOfLesson(57)!;
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          home: UnitCelebrationScreen(
            unit: unit,
            then: (_) => const Scaffold(body: Text('NÖVBƏTİ')),
          ),
        ),
      );
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
      // Animasiya bir dəfə oynayır — pumpAndSettle bitməlidir.
      await t.pumpAndSettle();
      expect(find.text(UnitCelebrationScreen.mashallah), findsOneWidget);
      expect(find.text(UnitCelebrationScreen.laQuwwata), findsOneWidget);
      expect(find.text('Maşallah! Lə quvvətə illə billəh.'), findsOneWidget);
      expect(find.text(unit.title), findsOneWidget);
      expect(
        find.text(azUpper('Kitab 3 · Bölmə 1 tamamlandı')),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);

      await t.tap(find.byType(PrimaryButton));
      await t.pumpAndSettle();
      expect(find.text('NÖVBƏTİ'), findsOneWidget);
    },
  );
}
