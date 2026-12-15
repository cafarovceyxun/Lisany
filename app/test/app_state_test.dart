import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/course.dart';
import 'package:lisany/data/demo_data.dart';
import 'package:lisany/data/exercises.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime now;
  late AppState s;

  Future<AppState> fresh([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    final st = AppState(clock: () => now);
    await st.load();
    return st;
  }

  setUp(() async {
    now = DateTime(2026, 12, 7, 10);
    s = await fresh();
  });
  tearDown(() => s.dispose());

  test('ürək bərpası: hər 30 dəqiqədən bir +1', () {
    s.loseHeart();
    s.loseHeart();
    expect(s.hearts, 3);
    expect(s.nextHeartIn, const Duration(minutes: 30));
    now = now.add(const Duration(minutes: 29));
    expect(s.nextHeartIn, const Duration(minutes: 1));
    expect(s.hearts, 3);
    now = now.add(const Duration(minutes: 1));
    expect(s.nextHeartIn, const Duration(minutes: 30));
    expect(s.hearts, 4);
    now = now.add(const Duration(hours: 5));
    expect(s.nextHeartIn, isNull);
    expect(s.hearts, AppState.maxHearts);
  });

  test('ürəklər bitir və outOfHearts yalnız oyunvari rejimdə', () {
    for (var i = 0; i < 7; i++) {
      s.loseHeart();
    }
    expect(s.hearts, 0);
    expect(s.outOfHearts, isTrue);
    s.setPlayful(false);
    expect(s.outOfHearts, isFalse);
  });

  test('təkrar hissəsi: XP həmişə, ürək yalnız 70%+ olanda', () {
    s.loseHeart();
    s.loseHeart();
    final low = s.completeReviewPart('words', 6, 10);
    expect(low.heart, isFalse);
    expect(low.xp, 11);
    expect(s.hearts, 3);
    final ok = s.completeReviewPart('words', 7, 10);
    expect(ok.heart, isTrue);
    expect(s.hearts, 4);
    expect(s.reviewDoneToday('words'), isTrue);
    expect(s.reviewDoneToday('listen'), isFalse);
  });

  test(
    'təkrar hissəsinin tamamlanması yadda qalır, sabah sıfırlanır',
    () async {
      s.completeReviewPart('grammar', 10, 10);
      s = await fresh({
        'reviewDone': ['grammar|2026-12-07'],
      });
      expect(s.reviewDoneToday('grammar'), isTrue);
      now = now.add(const Duration(days: 1));
      expect(s.reviewDoneToday('grammar'), isFalse);
    },
  );

  test('seriya: gündə bir dəfə artır, gün buraxılsa sıfırlanır', () async {
    s.completeLesson(1, 100, earnedXp: 22);
    expect(s.streak, 1);
    s.completeReviewPart('words', 10, 10);
    expect(s.streak, 1); // eyni gün
    now = now.add(const Duration(days: 1));
    s.completeReviewPart('words', 10, 10);
    expect(s.streak, 2);
    // 2 gün sonra app açılır → seriya qırılıb
    now = now.add(const Duration(days: 2));
    final p = await SharedPreferences.getInstance();
    final s2 = AppState(clock: () => now);
    SharedPreferences.setMockInitialValues({
      for (final k in p.getKeys()) k: p.get(k)!,
    });
    await s2.load();
    expect(s2.streak, 0);
    expect(s2.xp, 22 + 15 + 15); // hissə: 5 + 10 düz cavab
    expect(s2.isDone(1), isTrue);
    s2.dispose();
  });

  test('bərpa sayğacı app yenidən açılanda davam edir', () async {
    s.loseHeart();
    final p = await SharedPreferences.getInstance();
    final saved = {for (final k in p.getKeys()) k: p.get(k)!};
    now = now.add(const Duration(minutes: 31));
    final s2 = await fresh(saved);
    expect(s2.hearts, 5);
    s2.dispose();
  });

  test('səhvlər dərs + söz ilə yadda qalır və birləşir', () {
    s.addMistake(1, 'q01', ['مَنْ', 'رَجُلٌ']);
    s.addMistake(1, 'q07', ['مَنْ', 'وَلَدٌ']);
    s.addMistake(1, 'q01', ['مَنْ']);
    expect(s.mistakesFor(1).length, 2);
    expect(s.mistakeWords(1), ['مَنْ', 'وَلَدٌ', 'رَجُلٌ']);
    expect(s.lessonsWithMistakes, [1]);
    s.clearMistake(1, 'q07');
    expect(s.mistakeWords(1), ['مَنْ', 'رَجُلٌ']);
  });

  test('səhvi düzəltmək itirilən ürəyi qaytarır', () {
    s.loseHeart();
    s.addMistake(1, 'q01', ['مَنْ']);
    expect(s.fixMistake(1, 'q01'), isTrue);
    expect(s.hearts, AppState.maxHearts);
    expect(s.mistakes, isEmpty);
    expect(s.xp, 2);
    expect(s.streak, 1);
  });

  test('səhvlər app yenidən açılanda qalır', () async {
    s.addMistake(1, 'q09', ['لَا', 'بَحْرٌ']);
    final p = await SharedPreferences.getInstance();
    final s2 = await fresh({for (final k in p.getKeys()) k: p.get(k)!});
    expect(s2.mistakesFor(1).single.words, ['لَا', 'بَحْرٌ']);
    s2.dispose();
  });

  /// Dərsi növbəti dərsi açacaq qədər keçir (1..[AppState.unlockLevel]).
  void unlock(AppState st, int n, [int score = 100]) {
    for (var lv = 1; lv <= AppState.unlockLevel; lv++) {
      st.completeLesson(n, score, level: lv);
    }
  }

  test('dərslər ardıcıl açılır, ən yaxşı nəticə saxlanır', () async {
    expect(s.statusOf(1), LessonStatus.current);
    expect(s.statusOf(2), LessonStatus.locked);
    expect(s.nextLesson?.n, 1);
    s.completeLesson(1, 80);
    // 1-ci səviyyə dərsi bitirir, amma növbəti dərsi hələ açmır.
    expect(s.isDone(1), isTrue);
    expect(s.statusOf(1), LessonStatus.current);
    expect(s.statusOf(2), LessonStatus.locked);
    unlock(s, 1);
    expect(s.statusOf(1), LessonStatus.done);
    expect(s.statusOf(2), LessonStatus.current);
    expect(s.statusOf(3), LessonStatus.locked); // Dərs 2 hələ bitməyib
    s.completeLesson(1, 60);
    expect(s.lessonScores[1], 100);
    expect(s.learned.length, lesson1.vocab.length);
    unlock(s, 2, 90);
    expect(s.learned.length, lesson1.vocab.length + lesson2.vocab.length);
    expect(s.nextLesson?.n, 3);
    expect(s.statusOf(3), LessonStatus.current);
    final p = await SharedPreferences.getInstance();
    final s2 = await fresh({for (final k in p.getKeys()) k: p.get(k)!});
    expect(s2.lessonScores, {1: 100, 2: 90});
    for (var n = 3; n <= book1Lessons; n++) {
      unlock(s2, n);
    }
    // Kitab 1 bitəndə Kitab 2-nin ilk dərsi açılır.
    expect(s2.nextLesson?.n, book1Lessons + 1);
    expect(s2.nextLesson?.label, 'Kitab 2 · Dərs 1');
    for (var n = book1Lessons + 1; n <= course.length; n++) {
      unlock(s2, n);
    }
    expect(s2.nextLesson, isNull);
    s2.dispose();
  });

  test('növbəti dərs əvvəlkinin 3-cü səviyyəsi keçiləndə açılır', () {
    expect(AppState.unlockLevel, 3);
    expect(s.requiredLevels(1), 3);
    s.completeLesson(1, 100, level: 1);
    s.completeLesson(1, 100, level: 2);
    expect(s.unlocksNext(1), isFalse);
    expect(s.statusOf(2), LessonStatus.locked);
    // Cari dərs hələ də birincidir: yolda «DAVAM ET».
    expect(s.nextLesson?.n, 1);
    s.completeLesson(1, 100, level: 3);
    expect(s.unlocksNext(1), isTrue);
    expect(s.statusOf(1), LessonStatus.done);
    expect(s.statusOf(2), LessonStatus.current);
    expect(s.nextLesson?.n, 2);
  });

  test('səviyyə 3 səhvə qədər keçilir', () {
    expect(AppState.maxLevelMistakes, 3);
    expect(AppState.levelPassed(15, 15), isTrue);
    expect(AppState.levelPassed(12, 15), isTrue);
    expect(AppState.levelPassed(11, 15), isFalse);
    expect(AppState.levelPassed(0, 0), isFalse);
  });

  test(
    '3-dən çox səhv: səviyyə bütün səhvlər düzəldiləndə tamamlanır',
    () async {
      for (final q in ['q1', 'q2', 'q3', 'q4']) {
        s.addMistake(1, q, ['بَيْتٌ']);
      }
      final xp = s.xp;
      s.recordLevelAttempt(1, 73, level: 1, earnedXp: 12);
      expect(s.xp, xp + 12, reason: 'cəhd də XP verir');
      expect(s.isDone(1), isFalse);
      expect(s.completeFixedLevel(1), isNull, reason: 'səhvlər hələ qalır');
      for (final q in ['q1', 'q2', 'q3']) {
        s.fixMistake(1, q);
      }
      expect(s.completeFixedLevel(1), isNull);
      expect(s.levelsDone(1), 0);

      // App bağlanıb açılsa da gözləyən səviyyə itmir.
      final p = await SharedPreferences.getInstance();
      final s2 = await fresh({for (final k in p.getKeys()) k: p.get(k)!});
      expect(s2.pendingLevels, {1: (1, 73)});
      s2.fixMistake(1, 'q4');
      expect(s2.completeFixedLevel(1), 1);
      expect(s2.isDone(1), isTrue);
      expect(s2.levelsDone(1), 1);
      expect(s2.lessonScores[1], 73);
      expect(s2.pendingLevels, isEmpty);
      expect(s2.completeFixedLevel(1), isNull, reason: 'ikinci dəfə yox');
      s2.dispose();
    },
  );

  test('gözləyən səviyyə: yenidən keçilsə, təkrar olsa, sıfırlansa', () async {
    s.recordLevelAttempt(1, 60, level: 1);
    s.completeLesson(1, 90, level: 1);
    expect(s.pendingLevels, isEmpty, reason: 'yenidən keçildi');
    s.recordLevelAttempt(1, 60, level: 1);
    expect(s.pendingLevels, isEmpty, reason: 'keçilmiş səviyyənin təkrarı');
    s.recordLevelAttempt(1, 60, level: 2);
    expect(s.pendingLevels, {1: (2, 60)});
    await s.reset();
    expect(s.pendingLevels, isEmpty);
  });

  test(
    'köhnə irəliləyiş: bitmiş dərslər açıq qalır, növbəti bağlanır',
    () async {
      // Yeni qaydadan əvvəl 1–3 yalnız 1-ci səviyyədə keçilib.
      final old = await fresh({
        'lessonScores': ['1|90', '2|80', '3|70'],
      });
      expect(old.statusOf(1), LessonStatus.done);
      expect(old.statusOf(2), LessonStatus.done);
      // Ən son bitmiş dərs cari olur — səviyyələrini keçmək lazımdır.
      expect(old.statusOf(3), LessonStatus.current);
      expect(old.statusOf(4), LessonStatus.locked);
      expect(old.nextLesson?.n, 3);
      old.completeLesson(3, 100, level: 2);
      old.completeLesson(3, 100, level: 3);
      expect(old.statusOf(4), LessonStatus.current);
      // Müəllim baxışında bağlı dərslər açıqdır.
      old.setTeacherMode(true);
      expect(old.statusOf(6), LessonStatus.open);
      old.dispose();
    },
  );

  test(
    'səviyyələr: 1-ci dərsi bitirir, 2–5 ardıcıl, ən yaxşı saxlanır',
    () async {
      expect(s.levelsDone(1), 0);
      expect(s.nextLevel(1), 1);
      s.completeLesson(1, 80, level: 1);
      expect(s.levelsDone(1), 1);
      expect(s.isDone(1), isTrue);
      expect(s.nextLevel(1), 2);
      s.completeLesson(1, 50, level: 2);
      expect(s.levelsDone(1), 2);
      expect(
        s.lessonScores[1],
        80,
        reason: '2-ci səviyyə dərs nəticəsini dəyişmir',
      );
      s.completeLesson(1, 90, level: 3);
      expect(s.isMastered(1), isFalse, reason: '5 səviyyə var');
      expect(s.nextLevel(1), 4);
      s.completeLesson(1, 90, level: 4);
      s.completeLesson(1, 90, level: 5);
      expect(s.isMastered(1), isTrue);
      expect(s.nextLevel(1), isNull);
      // 1-ci səviyyəni təkrarlamaq səviyyəni aşağı salmır
      s.completeLesson(1, 100, level: 1);
      expect(s.levelsDone(1), 5);
      expect(s.lessonScores[1], 100);
      final again = await fresh({
        'lessonScores': ['1|100'],
        'lessonLevels': ['1|5'],
      });
      expect(again.levelsDone(1), 5);
      again.dispose();
    },
  );

  test('səviyyələrdən əvvəlki yaddaş: bitmiş dərs = 1-ci səviyyə', () async {
    final old = await fresh({
      'lessonScores': ['1|90', '2|70'],
    });
    expect(old.levelsDone(1), 1);
    expect(old.levelsDone(2), 1);
    expect(old.levelsDone(3), 0);
    expect(old.nextLevel(2), 2);
    old.dispose();
  });

  test('köhnə yaddaş (lesson1Done) yeni formata keçir', () async {
    final s2 = await fresh({'lesson1Done': true, 'lesson1Score': 73});
    expect(s2.lessonScores, {1: 73});
    expect(s2.statusOf(1), LessonStatus.current);
    expect(s2.levelsDone(1), 1);
    s2.dispose();
  });

  test('bütün dərslər (Kitab 1 + Kitab 2) və təmrin məlumatı düzgündür', () {
    expect(course.length, greaterThanOrEqualTo(book1Lessons));
    expect([
      for (final l in course) l.n,
    ], List.generate(course.length, (i) => i + 1));
    // Siyahı (sadə rejim) hazır dərslərlə eynidir.
    expect([for (final l in lessons) l.n], [for (final l in course) l.n]);
    final exIds = <String>{};
    final exampleIds = <String>{};
    final vocabIds = <String>{};
    final vocabArs = <String>{};
    for (final l in course) {
      expect(l.examples.length, 10, reason: 'Dərs ${l.n} nümunələr');
      expect(l.vocab.length, 8, reason: 'Dərs ${l.n} sözlər');
      for (var lv = 1; lv <= Lesson.levelCount; lv++) {
        expect(
          l.levelExercises(lv).length,
          15,
          reason: 'Dərs ${l.n}, $lv-ci səviyyə təmrinləri',
        );
      }
      expect(l.quranRefs.length, 2, reason: 'Dərs ${l.n} Quran istinadları');
      for (final ex in l.examples) {
        expect(exampleIds.add(ex.id), isTrue, reason: 'təkrar nümunə ${ex.id}');
      }
      for (final v in l.vocab) {
        expect(vocabIds.add(v.id), isTrue, reason: 'təkrar söz id ${v.id}');
        expect(vocabArs.add(v.ar), isTrue, reason: 'təkrar söz ${v.ar}');
      }
      for (final e in l.allExercises) {
        expect(exIds.add(e.id), isTrue, reason: 'təkrar id ${e.id}');
        for (final w in [...e.focus, ...?e.pairs?.keys]) {
          expect(gloss(w), isNotNull, reason: '${e.id}: "$w" lüğətdə yoxdur');
        }
        if (e.kind == ExKind.order) {
          for (final w in e.orderAnswer!.split(' ')) {
            expect(e.options, contains(w), reason: e.id);
          }
          // Alternativ sıra — eyni sözlər, başqa düzülüş (təkrarsız).
          final words = e.orderAnswer!.split(' ')..sort();
          final seen = {e.orderAnswer};
          for (final alt in e.orderAlts) {
            expect(seen.add(alt), isTrue, reason: '${e.id}: təkrar alternativ');
            expect(alt.split(' ')..sort(), words, reason: '${e.id}: $alt');
          }
        } else if (e.kind != ExKind.match) {
          expect(e.answer, lessThan(e.options.length), reason: e.id);
          expect(e.focus, isNotEmpty, reason: e.id);
        }
        // «Yoxla»dan sonra tərcümə və səhvdə izah.
        if (e.kind == ExKind.choice || e.kind == ExKind.ending) {
          expect(e.tr, isNotNull, reason: '${e.id}: tərcümə (tr) yoxdur');
        }
        if (e.kind != ExKind.match && !e.id.startsWith('t:')) {
          expect(explainOf(e), isNotNull, reason: '${e.id}: izah yoxdur');
        }
      }
    }
  });
}
