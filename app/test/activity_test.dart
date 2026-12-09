import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/progress_sync.dart';
import 'package:lisany/data/activity.dart';
import 'package:lisany/data/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('cavablar, dərs, təkrar, düzəltmə gün üzrə sayılır', () async {
    var now = DateTime(2026, 12, 8, 10);
    final s = AppState(clock: () => now);
    await s.load();
    s.recordAnswer(
      right: true,
      review: false,
      took: const Duration(seconds: 7),
    );
    s.recordAnswer(
      right: false,
      review: false,
      took: const Duration(minutes: 9),
    );
    s.completeLesson(1, 50, earnedXp: 10);
    s.addMistake(1, 'q1_01', ['بَيْتٌ']);
    s.recordAnswer(right: true, review: true, took: const Duration(seconds: 3));
    s.fixMistake(1, 'q1_01');
    s.completeReviewPart('b1', 4, 5);
    final d = s.todayActivity;
    expect(
      (d.answered, d.correct, d.reviewAnswered, d.reviewCorrect),
      (2, 1, 1, 1),
    );
    expect((d.lessons, d.reviews, d.fixed), (1, 1, 1));
    expect(d.seconds, 7 + 120 + 3); // bir sual ən çoxu 2 dəqiqə
    expect(d.accuracy, 67);

    now = DateTime(2026, 12, 9, 9);
    s.recordAnswer(right: true, review: false);
    expect(s.todayActivity.answered, 1);
    expect(s.dailyActivity.keys, ['2026-12-08', '2026-12-09']);

    // yenidən yükləmədə qalır, cihaz id-si sabitdir
    final t = AppState(clock: () => now);
    await t.load();
    expect(t.deviceId, s.deviceId);
    expect(t.dailyActivity['2026-12-08']!.tasks, 3);

    await t.reset();
    expect(t.activity, isEmpty);
    s.dispose();
    t.dispose();
  });

  test(
    'iki cihaz: eyni gün toplanır, eyni cihazın iki nüsxəsi ikiqat sayılmır',
    () {
      final a = {
        'activity': {
          'dev1': {
            '2026-12-08': {'a': 10, 'c': 8},
          },
        },
      };
      final b = {
        'activity': {
          'dev1': {
            '2026-12-08': {'a': 6, 'c': 6, 's': 30},
          },
          'dev2': {
            '2026-12-08': {'a': 5, 'c': 4},
          },
        },
      };
      final m = mergeProgress(a, b);
      final days = sumByDay(parseActivity(m['activity']));
      expect(days['2026-12-08']!.answered, 15); // max(10,6) + 5
      expect(days['2026-12-08']!.correct, 12);
      expect(days['2026-12-08']!.seconds, 30);
      // birləşmə idempotentdir
      expect(progressKey(mergeProgress(m, b)), progressKey(m));
      expect(isEmptyProgress({'activity': {}}), isTrue);
      expect(isEmptyProgress(a), isFalse);
    },
  );

  test('köhnə günlər və artıq cihazlar atılır, zibil oxunmur', () {
    final log = parseActivity({
      'old': {
        '2026-01-01': {'a': 1},
      },
      'new': {
        '2026-12-08': {'a': 2},
        '2026-10-01': {'a': 3}, // 68 gün əvvəl
        'zibil': {'a': 9},
      },
      'pis': 'dəyər',
    });
    final p = pruneActivity(log);
    expect(p.keys, ['new']);
    expect(p['new']!.keys, ['2026-12-08']);

    final many = <String, Map<String, DayActivity>>{
      for (var i = 0; i < 9; i++)
        'd$i': {'2026-12-0${i + 1}': const DayActivity(answered: 1)},
    };
    final kept = pruneActivity(many);
    expect(kept.length, activityMaxDevices);
    expect(kept.containsKey('d8'), isTrue); // ən yeni qalır
    expect(kept.containsKey('d0'), isFalse);
  });

  test('son N günün cəmi və açarları', () {
    final days = {
      '2026-11-30': const DayActivity(answered: 4),
      '2026-12-01': const DayActivity(reviewAnswered: 2, reviews: 1),
      '2026-11-20': const DayActivity(answered: 100),
    };
    final end = DateTime(2026, 12, 1, 23);
    expect(lastDays(end, 3), ['2026-11-29', '2026-11-30', '2026-12-01']);
    final t = totalOf(days, end, 7);
    expect((t.tasks, t.reviews), (6, 1));
  });
}
