import 'dart:io';

import 'package:lisany/data/course.dart';
import 'package:lisany/data/demo_data.dart';
import 'package:lisany/data/exercises.dart';
import 'package:lisany/data/quran_repo.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kitab 2 bölmə faylını `course`-a qoşmadan yoxlayır (məzmun yazan agentlər üçün).
/// İşlətmə: `test/tmp_<ad>_test.dart` faylında
/// `void main() => checkB2Lessons([lesson27, lesson28], firstN: 27);`
/// sonra `flutter test test/tmp_<ad>_test.dart`. Qoşulandan sonra əsas testlər
/// (app_state_test, quran_repo_test) eyni şeyi bütün kurs üçün yoxlayır.
/// [alsoKnown] — başqa (hələ qoşulmamış) bölmənin lüğətində olan sözlər: focus/match-də
/// işlənə bilər, amma bu bölmənin `vocab`-ına yazılmamalıdır.
void checkB2Lessons(
  List<Lesson> ls, {
  required int firstN,
  Set<String> alsoKnown = const {},
}) {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Artıq qoşulmuş dərslər (yoxlanan dərslər çıxılmaqla) — təkrar yoxlaması üçün.
  final ns = {for (final l in ls) l.n};
  final others = [
    for (final l in course)
      if (!ns.contains(l.n)) l,
  ];
  final ownVocab = {
    for (final l in ls) ...l.vocab.map((v) => v.ar),
    ...alsoKnown,
  };

  test('struktur, təkrarsız id-lər, lüğət', () {
    expect([
      for (final l in ls) l.n,
    ], List.generate(ls.length, (i) => firstN + i));
    final exIds = {for (final l in others) ...l.allExercises.map((e) => e.id)};
    final exampleIds = {for (final l in others) ...l.examples.map((e) => e.id)};
    final vocabIds = {for (final l in others) ...l.vocab.map((v) => v.id)};
    final vocabArs = {for (final l in others) ...l.vocab.map((v) => v.ar)};
    for (final l in ls) {
      final tag = 'Dərs ${l.n} (${lessonLabel(l.n)})';
      expect(l.examples.length, 10, reason: '$tag nümunələr');
      expect(l.vocab.length, 8, reason: '$tag sözlər');
      expect(l.quranRefs.length, 2, reason: '$tag Quran istinadları');
      for (var lv = 1; lv <= Lesson.levelCount; lv++) {
        expect(l.levelExercises(lv).length, 15, reason: '$tag səviyyə $lv');
      }
      for (final e in l.examples) {
        expect(exampleIds.add(e.id), isTrue, reason: 'təkrar nümunə ${e.id}');
        expect(e.id, startsWith('ex${l.n}_'), reason: e.id);
      }
      for (final v in l.vocab) {
        expect(vocabIds.add(v.id), isTrue, reason: 'təkrar söz id ${v.id}');
        expect(vocabArs.add(v.ar), isTrue, reason: 'təkrar söz ${v.ar}');
      }
      for (var lv = 1; lv <= Lesson.levelCount; lv++) {
        final exs = l.levelExercises(lv);
        for (var i = 0; i < exs.length; i++) {
          final e = exs[i];
          final want =
              'q${l.n}_${(i + 1 + (lv - 1) * 15).toString().padLeft(2, '0')}';
          expect(e.id, want, reason: '$tag səviyyə $lv, ${i + 1}-ci təmrin');
          expect(exIds.add(e.id), isTrue, reason: 'təkrar id ${e.id}');
          for (final w in [...e.focus, ...?e.pairs?.keys]) {
            expect(
              gloss(w) != null || ownVocab.contains(w),
              isTrue,
              reason: '${e.id}: "$w" nə lüğətdə, nə qrammatika izahında var',
            );
          }
          switch (e.kind) {
            case ExKind.match:
              expect(e.pairs?.length, 4, reason: e.id);
              expect(e.pairs!.values.toSet().length, 4, reason: e.id);
            case ExKind.order:
              expect(e.promptAz, isNotNull, reason: e.id);
              for (final w in e.orderAnswer!.split(' ')) {
                expect(e.options, contains(w), reason: '${e.id}: "$w"');
              }
              expect(e.focus, isNotEmpty, reason: e.id);
            default:
              expect(e.options.length, greaterThanOrEqualTo(2), reason: e.id);
              expect(
                e.options.toSet().length,
                e.options.length,
                reason: '${e.id}: təkrar variant',
              );
              expect(e.answer, lessThan(e.options.length), reason: e.id);
              expect(e.focus, isNotEmpty, reason: e.id);
              if (e.kind == ExKind.choice || e.kind == ExKind.ending) {
                expect(e.promptAr, contains('___'), reason: e.id);
              }
              if (e.kind == ExKind.listen) {
                expect(e.promptAr, isNotNull, reason: e.id);
                expect(e.options.length, 3, reason: e.id);
              }
              if (e.kind == ExKind.pick) {
                expect(e.promptAr ?? e.promptAz, isNotNull, reason: e.id);
              }
          }
        }
      }
    }
  });

  test('Quran istinadları: ayə, söz-söz məna, vurğu sözü, səs faylı', () async {
    final q = await QuranRepo.load();
    for (final l in ls) {
      for (final r in l.quranRefs) {
        final a = q.ayah(r.surah, r.ayah);
        expect(a, isNotNull, reason: r.ref);
        expect(
          r.ayah == 1 && r.surah != 1,
          isFalse,
          reason:
              '${r.ref}: surənin 1-ci ayəsini seçmə (Tanzil-də bəsmələ ilə gəlir)',
        );
        expect(a!.wbw, isNotNull, reason: '${r.ref} sözbəsöz yoxdur');
        expect(
          r.highlight,
          inInclusiveRange(0, a.words.length - 1),
          reason: r.ref,
        );
        final s = r.surah.toString().padLeft(3, '0');
        final ay = r.ayah.toString().padLeft(3, '0');
        expect(
          File('../content/audio/ayah/basfar/$s$ay.mp3').existsSync(),
          isTrue,
          reason: '${r.ref} qiraət səsi',
        );
        for (var w = 1; w <= a.words.length; w++) {
          final name = '${s}_${ay}_${w.toString().padLeft(3, '0')}.mp3';
          expect(
            File('../content/audio/wbw/$s/$name').existsSync(),
            isTrue,
            reason: '${r.ref} söz səsi $w',
          );
        }
        // ignore: avoid_print
        print(
          'QURAN ${r.ref} [${r.highlight}] = ${a.words[r.highlight]}'
          ' — ${a.wbw![r.highlight].$1}',
        );
      }
    }
  });
}
