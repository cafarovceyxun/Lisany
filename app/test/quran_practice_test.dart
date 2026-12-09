import 'dart:math';

import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/audio.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/quran_practice.dart';
import 'package:lisany/data/quran_repo.dart';
import 'package:lisany/screens/quran_practice_screen.dart';
import 'package:lisany/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuranRepo repo;
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await appState.load();
    repo = await QuranRepo.load();
  });

  test('hər bölmə üçün düzgün qurulmuş, təkrarsız suallar', () {
    for (var seed = 0; seed < 20; seed++) {
      for (final ls in [
        [course[0]],
        [course[0], course[1]],
        course.sublist(8, 12),
      ]) {
        final qs = buildQuranPractice(repo, ls, Random(seed));
        expect(qs, isNotEmpty);
        expect(qs.length, lessThanOrEqualTo(10));
        final refs = {
          for (final l in ls)
            for (final q in l.quranRefs) q.ref,
        };
        for (final q in qs) {
          // Yalnız bu dərslərin ayələri soruşulur.
          expect(refs, contains(q.ref.ref));
          if (q.tapsWord) {
            expect(q.isTarget(q.ref.highlight), isTrue);
            continue;
          }
          expect(q.options.toSet().length, q.options.length, reason: '$q');
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          switch (q.kind) {
            case QuranKind.wordMeaning:
              expect(q.options[q.answer], q.meaning);
            case QuranKind.ayahMeaning:
              expect(q.options[q.answer], q.ayah.az);
            case QuranKind.listenAyah:
              expect(q.options[q.answer], q.ref.ref);
              expect(q.ayahs.keys.toSet(), q.options.toSet());
            default:
          }
        }
      }
    }
  });

  test('sual növləri qarışıq gəlir, eyni ayə ard-arda az olur', () {
    final qs = buildQuranPractice(repo, course.sublist(0, 4), Random(3));
    expect(qs.map((q) => q.kind).toSet().length, greaterThan(3));
    var repeats = 0;
    for (var i = 1; i < qs.length; i++) {
      if (qs[i].ref.ref == qs[i - 1].ref.ref) repeats++;
    }
    expect(repeats, lessThanOrEqualTo(1));
  });

  test('mənası səhv variant eyni Quran sözünün mənası ola bilməz', () {
    // 31:11 və 14:52-də ikisi də هَٰذَا ("bu") — biri digərinə variant olmamalı.
    for (var seed = 0; seed < 30; seed++) {
      for (final q in buildQuranPractice(
        repo,
        course,
        Random(seed),
        size: 60,
      )) {
        if (q.kind != QuranKind.wordMeaning) continue;
        final wrong = [
          for (final (i, o) in q.options.indexed)
            if (i != q.answer) o.toLowerCase(),
        ];
        expect(
          wrong,
          isNot(contains(q.meaning.toLowerCase())),
          reason: q.ref.ref,
        );
      }
    }
  });

  test(
    'yüngül məşq (Kitab 1): yalnız keçilmiş sözü tanımaq, asandan başlayır',
    () {
      for (var seed = 0; seed < 20; seed++) {
        for (final ls in [
          [course[0]],
          course.sublist(0, 4),
          course.sublist(0, 23),
        ]) {
          final qs = buildQuranPractice(
            repo,
            ls,
            Random(seed),
            size: 8,
            easy: true,
          );
          expect(qs, isNotEmpty);
          expect(qs.length, lessThanOrEqualTo(8));
          for (final q in qs) {
            expect(easyQuranKinds, contains(q.kind), reason: '${q.kind}');
          }
          expect(qs.first.kind, QuranKind.spotWord);
        }
      }
    },
  );

  test('tam məşqdə (Kitab 2) yazılışı göstərilən söz sualı yoxdur', () {
    for (var seed = 0; seed < 10; seed++) {
      final qs = buildQuranPractice(repo, course, Random(seed), size: 30);
      expect(qs.map((q) => q.kind), isNot(contains(QuranKind.spotWord)));
      expect(qs.map((q) => q.kind).toSet(), contains(QuranKind.listenAyah));
    }
  });

  test('normallaşdırma hərəkə və Quran işarələrini nəzərə almır', () {
    expect(quranNorm('هَٰذَا'), quranNorm('هذا'));
    expect(quranNorm('ٱلشَّمْسُ'), quranNorm('الشمس'));
    expect(quranNorm('هَٰذِهِۦ'), quranNorm('هذه'));
  });

  testWidgets('ayədə sözü tapmaq: düz söz → true, səhv söz → false səsi', (
    t,
  ) async {
    final events = <bool>[];
    AppAudio.instance.onFeedback = events.add;
    t.view.physicalSize = const Size(1290, 2796); // telefon ölçüsü
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    final ref = course[0].quranRefs.first; // 31:11, hədəf söz 0
    final ayah = repo.ayah(ref.surah, ref.ayah)!;
    final qs = [
      QuranQ(QuranKind.findWord, ref, ayah),
      QuranQ(QuranKind.findWord, ref, ayah),
    ];

    await t.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: QuranPracticeScreen(
          unit: 1,
          title: 'Bölmə 1',
          lessons: [course[0]],
          easy: true,
          questions: qs,
        ),
      ),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
    await t.pump(const Duration(seconds: 1));

    final target = ayah.words[ref.highlight];
    final other = ayah.words.firstWhere(
      (w) => quranNorm(w) != quranNorm(target),
    );

    await t.tap(find.text(target).first);
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true]);
    await t.pump(const Duration(milliseconds: 800));

    await t.tap(find.text('DAVAM ET'));
    // Keçid animasiyası növbəti kadrda başlayır; bitəndən sonra köhnə səhifə
    // bir kadr da ağacda qalır.
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.pump();

    await t.tap(find.text(other).first);
    await t.pump();
    await t.tap(find.text('YOXLA'));
    await t.pump();
    expect(events, [true, false]);

    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await t.pump(const Duration(seconds: 2));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
