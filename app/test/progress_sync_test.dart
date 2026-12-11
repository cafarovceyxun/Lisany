import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/progress_sync.dart';
import 'package:lisany/data/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/progress_sync_v1_5.dart' as old;

Map<String, Object?> prog({
  int xp = 0,
  Map<String, int>? xpBy,
  String? resetAt,
  Map<String, String>? cleared,
  String? floor,
  List<Map<String, Object?>> mistakes = const [],
  Map<String, int> scores = const {'1': 50},
}) => {
  'v': 1,
  'resetAt': ?resetAt,
  'lessonScores': scores,
  'xp': xp,
  'xpBy': ?xpBy,
  'mistakes': mistakes,
  'mistakesCleared': ?cleared,
  'mistakesClearedFloor': ?floor,
};

Map<String, Object?> mk(String e, String t, [List<String> w = const []]) => {
  'l': 1,
  'e': e,
  'w': w,
  't': t,
};

void main() {
  group('XP: cihaz üzrə sayğac', () {
    test('oflayn iki cihazın qazancı toplanır (əvvəl kiçik tərəf itirdi)', () {
      final a = prog(xp: 100, xpBy: {'A': 10});
      final b = prog(xp: 100, xpBy: {'B': 25});
      final m = mergeProgress(a, b);
      expect(totalXp(m), 135);
      expect(progressKey(mergeProgress(b, a)), progressKey(m));
    });

    test('təkrar birləşmə idempotentdir, baza ikiqat sayılmır', () {
      final a = prog(xp: 100, xpBy: {'A': 10});
      final b = prog(xp: 100, xpBy: {'B': 25});
      var m = mergeProgress(a, b);
      for (var i = 0; i < 3; i++) {
        m = mergeProgress(m, a);
        m = mergeProgress(b, m);
      }
      expect(totalXp(m), 135);
      expect(m['xp'], 100);
      expect(progressKey(mergeProgress(m, m)), progressKey(m));
    });

    test('sayğac artdıqca cihaz üzrə maksimum götürülür', () {
      final m = mergeProgress(
        prog(xp: 5, xpBy: {'A': 10}),
        prog(xp: 5, xpBy: {'A': 14, 'B': 1}),
      );
      expect(m['xpBy'], {'A': 14, 'B': 1});
      expect(totalXp(m), 20);
    });

    test('köhnə tək xp baza kimi bir dəfə sayılır', () {
      final legacy = prog(xp: 300); // 1.5.0: xpBy yoxdur
      final fresh = prog(xp: 300, xpBy: {'A': 40});
      expect(totalXp(mergeProgress(legacy, fresh)), 340);
      expect(totalXp(mergeProgress(fresh, legacy)), 340);
      expect(totalXp(mergeProgress(legacy, legacy)), 300);
    });

    test('resetAt xpBy-ı da sıfırlayır', () {
      final oldSide = prog(xp: 300, xpBy: {'A': 40, 'B': 5});
      final reset = prog(xp: 0, xpBy: {'A': 3}, resetAt: '2026-12-08T10:00Z');
      for (final m in [
        mergeProgress(oldSide, reset),
        mergeProgress(reset, oldSide),
      ]) {
        expect(totalXp(m), 3);
        expect(m['xpBy'], {'A': 3});
      }
    });

    test('yalnız xpBy olan tərəf boş sayılmır; pis dəyərlər atılır', () {
      expect(
        isEmptyProgress({
          'xpBy': {'A': 5},
        }),
        isFalse,
      );
      final n = normalizeProgress({
        'xp': 1,
        'xpBy': {'A': -4, 'B': 'x', '': 9, 'C': 2},
      });
      expect(n['xpBy'], {'A': 0, 'B': 0, 'C': 2});
      expect(totalXp(n), 3);
    });

    test('açıq xülasədə XP tək ədəd, yeni açıq sahə yoxdur', () {
      final s = progressSummary(prog(xp: 100, xpBy: {'A': 10, 'B': 2}));
      expect(s['xp'], 112);
      expect(s.keys, containsAll(['xp', 'lessonsDone', 'crowns', 'streak']));
      expect(s.keys, isNot(contains('xpBy')));
      expect(s.keys.toSet(), {
        'lessonsDone',
        'crowns',
        'xp',
        'streak',
        'lessonLevels',
      });
    });
  });

  group('köhnə (1.5.0) app ilə uyğunluq', () {
    test('yeni app köhnə blob-u (xpBy-sız) oxuyur', () {
      final oldBlob = old.normalizeProgress({
        'v': 1,
        'lessonScores': {'1': 50},
        'xp': 120,
      });
      final m = mergeProgress(prog(xp: 100, xpBy: {'A': 10}), oldBlob);
      // köhnə app 120 yazıb (baza max) + A-nın 10-u
      expect(totalXp(m), 130);
    });

    test('köhnə app yeni blob-u pozmur: xp baza kimi qalır', () {
      final server = prog(xp: 100, xpBy: {'A': 10});
      final oldLocal = {
        'v': 1,
        'lessonScores': {'1': 50},
        'xp': 100,
      };
      final written = old.mergeProgress(oldLocal, server);
      expect(written['xp'], 100); // köhnə: max(100, 100) — heç nə itmir
      // Köhnə app xpBy-ı atır; A öz yerli sayğacı ilə geri qatır.
      final backOnA = mergeProgress(prog(xp: 100, xpBy: {'A': 10}), written);
      expect(totalXp(backOnA), 110);
      // Köhnə app XP qazanıb (120) → baza 120, A-nın 10-u üstünə gəlir, ikiqat yox.
      final written2 = old.mergeProgress({...oldLocal, 'xp': 120}, server);
      final backOnA2 = mergeProgress(prog(xp: 100, xpBy: {'A': 10}), written2);
      expect(totalXp(backOnA2), 130);
      expect(totalXp(mergeProgress(backOnA2, written2)), 130);
    });

    test(
      'köhnə app silinmə floor-unu atır, yeni app onu qaytarmır-itirmir',
      () {
        // floor yalnız silinmə qeydlərini təmizləyən yeni cihazdadır; köhnə app onu atsa
        // da, qeydlər onsuz da atılıb — səhv geri gəlməməsi floor-lu cihazda qalır.
        final written = old.mergeProgress({
          'v': 1,
          'lessonScores': {'1': 50},
        }, prog(floor: '2026-12-01T00:00:00.000Z'));
        expect(written.containsKey('mistakesClearedFloor'), isFalse);
      },
    );
  });

  group('silinmə qeydlərinin 90 günlük təmizlənməsi', () {
    final now = DateTime.utc(2026, 12, 10, 10);
    String ago(int days) =>
        now.subtract(Duration(days: days)).toIso8601String();

    test('köhnə qeyd düşür, floor ən yeni atılanın vaxtı olur', () {
      final n = normalizeProgress(
        prog(
          cleared: {'1|a': ago(200), '1|b': ago(100), '1|c': ago(5)},
          mistakes: [mk('x', ago(1))],
        ),
      );
      expect(n['mistakesCleared'], {'1|c': ago(5)});
      expect(n['mistakesClearedFloor'], ago(100));
      expect(progressKey(n), progressKey(normalizeProgress(n)));
    });

    test('90 gün daxilindəki qeyd qalır', () {
      final n = normalizeProgress(
        prog(cleared: {'1|a': ago(89), '1|c': ago(0)}),
      );
      expect(n['mistakesCleared'], hasLength(2));
      expect(n.containsKey('mistakesClearedFloor'), isFalse);
    });

    test('silinmədən əvvəlki köhnə səhv serverdən geri qayıtmır', () {
      // Telefon 100 gün əvvəl səhvi düzəldib; qeyd sonradan atılıb (floor qalıb).
      final phone = prog(
        cleared: {'1|new': ago(0)},
        floor: ago(100),
        mistakes: [],
      );
      // Server/başqa cihaz köhnə nüsxəni saxlayır (səhv 120 gün əvvəl edilib).
      final stale = prog(
        mistakes: [
          mk('q1', ago(120), ['a']),
        ],
      );
      for (final m in [
        mergeProgress(phone, stale),
        mergeProgress(stale, phone),
      ]) {
        expect(m['mistakes'], isEmpty);
      }
      // Təkrar birləşmə də (idempotent) onu qaytarmır.
      final m1 = mergeProgress(phone, stale);
      expect(
        progressKey(mergeProgress(mergeProgress(m1, stale), phone)),
        progressKey(m1),
      );
    });

    test('floor-dan sonra edilən yeni səhv qalır', () {
      final phone = prog(floor: ago(100), cleared: {'1|new': ago(0)});
      final fresh = prog(
        mistakes: [
          mk('q1', ago(10), ['a']),
        ],
      );
      final m = mergeProgress(phone, fresh);
      expect(m['mistakes'], [
        mk('q1', ago(10), ['a']),
      ]);
    });

    test('tərəfin öz səhvi öz floor-u ilə atılmır', () {
      final side = prog(floor: ago(50), mistakes: [mk('q1', ago(80))]);
      expect(mergeProgress(side, prog())['mistakes'], hasLength(1));
      expect(normalizeProgress(side)['mistakes'], hasLength(1));
    });

    test('hər iki tərəfdə olan köhnə səhv qalır', () {
      final a = prog(floor: ago(50), mistakes: [mk('q1', ago(80))]);
      final b = prog(mistakes: [mk('q1', ago(80))]);
      expect(mergeProgress(a, b)['mistakes'], hasLength(1));
    });
  });

  group('AppState', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('XP cihaz üzrə yığılır; köhnə prefs xp-si baza olur', () async {
      SharedPreferences.setMockInitialValues({'xp': 250, 'deviceId': 'dev1'});
      final s = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await s.load();
      expect(s.xp, 250);
      expect(s.xpBase, 250);
      s.completeLesson(1, 90, earnedXp: 20);
      expect(s.xp, 270);
      expect(s.xpBy, {'dev1': 20});
      final e = s.exportProgress();
      expect(e['xp'], 250);
      expect(e['xpBy'], {'dev1': 20});
      // başqa cihazdan gələn birləşmiş nüsxə: öz sayğacı qalır, digərininki əlavə olur
      s.importProgress(mergeProgress(e, prog(xp: 250, xpBy: {'dev2': 7})));
      expect(s.xp, 277);
      // yenidən yükləmə
      final p = await SharedPreferences.getInstance();
      final t = AppState(clock: () => DateTime(2026, 12, 8, 10));
      SharedPreferences.setMockInitialValues({
        for (final k in p.getKeys()) k: p.get(k)!,
      });
      await t.load();
      expect(t.xp, 277);
      await t.reset();
      expect(t.xp, 0);
      s.dispose();
      t.dispose();
    });

    test('Mistake: | və , olan mətn itmir, köhnə format oxunur', () {
      const m = Mistake(3, 'q|1,x', [
        'a,b',
        'c|d',
        'ه',
      ], at: '2026-12-08T10:00:00.000Z');
      final r = Mistake.decode(m.encode())!;
      expect((r.lesson, r.exId, r.at), (3, 'q|1,x', m.at));
      expect(r.words, ['a,b', 'c|d', 'ه']);
      // köhnə saxlanmış formatlar
      final a = Mistake.decode(
        '1|q1_01|بَيْتٌ,رَجُلٌ|2026-12-08T10:00:00.000Z',
      )!;
      expect(
        (a.lesson, a.exId, a.words.length, a.at.isEmpty),
        (1, 'q1_01', 2, false),
      );
      final b = Mistake.decode('2|q2_01|')!;
      expect(b.words, isEmpty);
      expect(b.at, '');
      expect(Mistake.decode('{pozuq'), isNull);
      expect(Mistake.decode('x|y|z'), isNull);
    });

    test(
      'köhnə formatda saxlanmış səhvlər yüklənir və yeni formatda yazılır',
      () async {
        SharedPreferences.setMockInitialValues({
          'mistakes': [
            '1|q1_01|بَيْتٌ,رَجُلٌ|2026-12-08T10:00:00.000Z',
            '2|q2_01|',
          ],
          'clearedMistakes': ['1|q1_02|2026-12-08T11:00:00.000Z'],
          'reviewDone': ['b1|2026-12-08'],
        });
        final s = AppState(clock: () => DateTime(2026, 12, 8, 12));
        await s.load();
        expect(s.mistakes.length, 2);
        expect(s.clearedMistakes, {'1|q1_02': '2026-12-08T11:00:00.000Z'});
        expect(s.reviewDone, {'b1': '2026-12-08'});
        s.addMistake(5, 'q|x', ['a,b']);
        final p = await SharedPreferences.getInstance();
        final saved = p.getStringList('mistakes')!;
        expect(saved.last, startsWith('{'));
        expect(jsonDecode(saved.last), containsPair('e', 'q|x'));
        final t = AppState(clock: () => DateTime(2026, 12, 8, 12));
        SharedPreferences.setMockInitialValues({
          for (final k in p.getKeys()) k: p.get(k)!,
        });
        await t.load();
        expect(t.mistakes.last.words, ['a,b']);
        expect(t.mistakes.last.exId, 'q|x');
        s.dispose();
        t.dispose();
      },
    );

    test('_save yalnız dəyişən açarı yazır', () async {
      final s = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await s.load();
      final p = await SharedPreferences.getInstance();
      // əlavə açarı kənardan pozuruq: dəyişməyən açar yenidən yazılsaydı bərpa olunardı
      await p.setInt('hearts', 1);
      await p.setString('activity', 'KƏNAR');
      s.completeReviewPart(
        'b1',
        3,
        5,
      ); // xp, streak, reviewDone, activity dəyişir
      expect(p.getInt('hearts'), 1, reason: 'ürək dəyişməyib — yazılmamalı');
      expect(p.getString('activity'), isNot('KƏNAR'));
      expect(p.getString('xpBy'), contains('8'));
      s.dispose();
    });

    test('ürək taymeri yalnız ürək əskik olanda işləyir', () async {
      var now = DateTime(2026, 12, 8, 10);
      final s = AppState(clock: () => now);
      await s.load();
      expect(s.tickerActive, isFalse);
      s.loseHeart();
      expect(s.tickerActive, isTrue);
      now = now.add(const Duration(hours: 3));
      expect(s.nextHeartIn, isNull); // _regen: ürəklər bərpa olunub
      expect(s.hearts, AppState.maxHearts);
      s.setPlayful(true); // hər dəyişiklik taymeri yenidən qiymətləndirir
      expect(s.tickerActive, isFalse);
      s.loseHeart();
      expect(s.tickerActive, isTrue);
      s.dispose();
      expect(s.tickerActive, isFalse);
    });

    test('yay vaxtına keçid: dünən təqvim günüdür', () async {
      SharedPreferences.setMockInitialValues({
        'lastStudyDay': '2026-03-28',
        'streak': 4,
      });
      // 29 mart 00:30 — 24 saat çıxmaq (UTC+ zonalarında keçid günü) səhv gün verə bilərdi
      final s = AppState(clock: () => DateTime(2026, 3, 29, 0, 30));
      await s.load();
      expect(s.streak, 4);
      s.completeReviewPart('b1', 1, 1);
      expect(s.streak, 5);
      s.dispose();
    });
  });
}
