import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/account_api.dart';
import 'package:lisany/data/account/account_service.dart';
import 'package:lisany/data/account/classroom.dart';
import 'package:lisany/data/account/vault.dart';
import 'package:lisany/data/activity.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/data/course.dart' show Lesson;
import 'package:lisany/screens/class_board_screen.dart';
import 'package:lisany/screens/class_join_screen.dart';
import 'package:lisany/screens/teacher_screen.dart';
import 'package:lisany/theme.dart';
import 'package:lisany/widgets/homework.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_test.dart' show FakeApi;

void main() {
  final today = dayKey(DateTime.now());

  /// Şagirdin irəliləyişi (sinxron formatı).
  Map<String, Object?> progress({int a = 0, bool mistake = false}) => {
    'lessonScores': {'1': 90},
    'lessonLevels': {'1': 3},
    'mistakes': [
      if (mistake)
        {
          'l': 2,
          'e': 'q2_01',
          'w': ['بَيْتٌ'],
        },
    ],
    'activity': {
      'dev': {
        if (a > 0) today: {'a': a, 'c': a - 1, 'ra': 2, 'rc': 2, 'r': 1},
      },
    },
  };

  /// Serverin qaytardığı sətir: açıq xülasə + müəllimin açarı ilə şifrəli nüsxə.
  Future<Map<String, Object?>> row(
    String teacherKey,
    String name, {
    int a = 0,
    bool mistake = false,
  }) async => {
    'username': name,
    'lessons_done': 1,
    'crowns': 1,
    'xp': 80,
    'streak': 2,
    'last_study_day': a > 0 ? today : '2026-01-01',
    'payload': await sealFor(
      teacherKey,
      teacherView(progress(a: a, mistake: mistake)),
    ),
  };

  test('müəllim nüsxəni açır; başqa açarla şifrəli olan oxunmur', () async {
    final teacher = await newAccountKeys();
    final other = await newAccountKeys();
    final api = FakeApi();
    final good = await row(teacher.publicKeyB64, 'ali', a: 10, mistake: true);
    final bad = await row(other.publicKeyB64, 'veli', a: 3);
    api.rpcs['lisany_teacher_student'] = (a) =>
        a['p_username'] == 'ali' ? good : bad;
    final room = Classroom(api.rpc, () => teacher);
    final d = await room.student('c1', 'ali');
    expect(d.unreadable, isFalse);
    expect(d.lessonLevels, {1: 3});
    expect(d.lessonsWithMistakes, [2]);
    expect(d.mistakeWords(2), ['بَيْتٌ']);
    expect(d.days[today]!.tasks, 12);
    expect(describeMistake(d.mistakes.first), isNotNull);

    final v = await room.student('c1', 'veli');
    expect(v.unreadable, isTrue);
    expect(v.days, isEmpty);
    expect(v.lessonsDone, 1); // açıq xülasə görünür

    // Açar yoxdursa (yeni telefon, parol yazılmayıb) — kilidli.
    await expectLater(
      Classroom(api.rpc, () => null).student('c1', 'ali'),
      throwsA(
        isA<AccountException>().having(
          (e) => e.code,
          'code',
          AccountException.locked,
        ),
      ),
    );
  });

  test('sinif lövhəsi: rəqəmlər, adlı sıralama, razılıq RPC-ləri', () async {
    final api = FakeApi();
    api.rpcs['lisany_class_board'] = (_) => {
      'name': '7-A',
      'teacher': 'muellim',
      'board': true,
      'show_name': true,
      'total': 3,
      'today': 2,
      'week': 3,
      'shown': 2,
      'xp': 400,
      'avg_lessons': 4.5,
      'students': [
        {
          'username': 'ali',
          'lessons_done': 6,
          'xp': 300,
          'streak': 3,
          'today': true,
        },
        {'username': 'u', 'lessons_done': 2, 'xp': 100, 'me': true},
      ],
    };
    api.rpcs['lisany_class_show_me'] = (_) => {'ok': true};
    api.rpcs['lisany_class_set_board'] = (a) => {
      'class': {
        'id': a['p_class'],
        'name': '7-A',
        'code': 'ABCD-EFGH',
        'board': a['p_on'],
        'students': const [],
      },
    };
    final room = Classroom(api.rpc, () => null);
    final b = await room.board('c1');
    expect(api.rpcCalls.last.$1, 'lisany_class_board');
    expect(api.rpcCalls.last.$2, {'p_class': 'c1'});
    expect(b.seesNames, isTrue);
    expect((b.total, b.today, b.week, b.shown, b.xp), (3, 2, 3, 2, 400));
    expect(b.avgLessons, 4.5);
    expect(b.students.first.today, isTrue);
    expect(b.students.last.me, isTrue);

    await room.showMe('c1', false);
    expect(api.rpcCalls.last.$1, 'lisany_class_show_me');
    expect(api.rpcCalls.last.$2, {'p_class': 'c1', 'p_on': false});

    // Postgres `numeric` mətn kimi də gələ bilər; müəllim həmişə adları görür.
    expect(ClassBoard.fromJson({'avg_lessons': '4.0'}).avgLessons, 4.0);
    expect(ClassBoard.fromJson({'is_teacher': true}).seesNames, isTrue);
    expect(ClassBoard.fromJson(const {}).seesNames, isFalse);

    // Sıralamaya ilk baxış ayrıca istəkdir; baxıbsa paylaşma kilidlidir.
    await room.board('c1', names: true);
    expect(api.rpcCalls.last.$2, {'p_class': 'c1', 'p_names': true});
    final hidden = ClassBoard.fromJson({
      'show_name': true,
      'names_hidden': true,
      'locked_until': null,
    });
    expect(
      (hidden.seesNames, hidden.namesHidden, hidden.lockedUntil),
      (true, true, null),
    );
    final locked = ClassBoard.fromJson({
      'locked_until': '2026-12-10T10:00:00+00:00',
    });
    expect(locked.lockedUntil, DateTime.utc(2026, 12, 10, 10).toLocal());
    expect(
      classroomErrorText(const AccountException('share_locked'), (_) => 'x'),
      contains('1 gün sonra'),
    );
    final now = DateTime(2026, 12, 9, 22, 15);
    expect(unlockText(DateTime(2026, 12, 9, 23, 5), now: now), 'bu gün 23:05');
    expect(unlockText(DateTime(2026, 12, 10, 9, 0), now: now), 'sabah 09:00');

    api.rpcs['lisany_class_board'] = (_) => {'error': 'board_off'};
    await expectLater(
      room.board('c1'),
      throwsA(
        isA<AccountException>().having((e) => e.code, 'code', 'board_off'),
      ),
    );
  });

  test('ev tapşırığı: oxunuş, bitmə, son tarix mətni, RPC', () async {
    final a = ClassAssignment.fromJson({
      'lesson': 5,
      'level': 3,
      'due': '2026-12-18',
    });
    expect((a.lesson, a.level, a.due), (5, 3, DateTime(2026, 12, 18)));
    expect(a.doneBy((n) => n == 5 ? 3 : 0), isTrue);
    expect(a.doneBy((n) => n == 5 ? 2 : 5), isFalse);
    expect(
      a.overdue(DateTime(2026, 12, 18, 23)),
      isFalse,
    ); // son gün hələ keçməyib
    expect(a.overdue(DateTime(2026, 12, 19)), isTrue);
    expect(ClassAssignment.fromJson({'lesson': 2, 'level': 9}).level, 5);

    final now = DateTime(2026, 12, 11, 10);
    expect(assignmentLine(a, now), '3-cü səviyyəyə qədər · 18 dekabra qədər');
    expect(
      assignmentLine(ClassAssignment(4, 1, due: DateTime(2027, 4, 2)), now),
      'Dərsi bitir · 2 aprelə qədər',
    );
    expect(
      assignmentLine(ClassAssignment(4, 2, due: DateTime(2026, 12, 12)), now),
      '2-ci səviyyəyə qədər · sabah son gündür',
    );
    expect(
      assignmentLine(ClassAssignment(4, 1, due: DateTime(2026, 12, 9)), now),
      'Dərsi bitir · vaxtı keçib (9 dekabr)',
    );
    expect(assignmentLine(const ClassAssignment(4, 1), now), 'Dərsi bitir');

    final teacher = await newAccountKeys();
    final api = FakeApi();
    api.rpcs['lisany_class_assign'] = (_) => {
      'class': {
        'id': 'c1',
        'name': '7-A',
        'code': 'ABCD-EFGH',
        'assignments': [
          {'lesson': 5, 'level': 3, 'due': '2026-12-18'},
          {'lesson': 0, 'level': 1}, // zədəli sətir atılır
        ],
      },
    };
    final c = await Classroom(
      api.rpc,
      () => teacher,
    ).assign('c1', 5, 3, due: DateTime(2026, 12, 18));
    expect(api.rpcCalls.last.$2, {
      'p_class': 'c1',
      'p_lesson': 5,
      'p_level': 3,
      'p_due': '2026-12-18',
    });
    expect(c.assignments.map((a) => a.lesson), [5]);
  });

  group('ekranlar', () {
    late FakeApi api;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      api = FakeApi();
    });

    Future<AppState> open(WidgetTester t, Widget home) async {
      final state = AppState();
      await t.runAsync(state.load);
      accountService = AccountService(
        api: api,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await t.runAsync(accountService.init);
      await t.runAsync(
        () => accountService.signup(password: 'parol12345', username: 'u'),
      );
      await t.pumpWidget(MaterialApp(theme: buildTheme(), home: home));
      // Şriftlər asinxron yüklənir (account_test-dəki kimi).
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();
      return state;
    }

    Future<void> settle(WidgetTester t) async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pumpAndSettle();
    }

    testWidgets('şagird: razılıqsız qoşulmaq olmur, nüsxə şifrəli gedir', (
      t,
    ) async {
      final teacher = (await t.runAsync(newAccountKeys))!;
      var joined = false;
      String? payload;
      api.rpcs['lisany_my_classes'] = (_) => {
        'classes': [
          if (joined)
            {
              'id': 'c1',
              'name': '7-A',
              'teacher': 'muellim',
              'teacher_key': teacher.publicKeyB64,
            },
        ],
      };
      api.rpcs['lisany_class_preview'] = (a) => a['p_code'] == 'ABCD-EFGH'
          ? {
              'id': 'c1',
              'name': '7-A',
              'teacher': 'muellim',
              'teacher_key': teacher.publicKeyB64,
            }
          : {'error': 'not_found'};
      api.rpcs['lisany_class_join'] = (a) {
        joined = true;
        payload = a['p_payload'] as String;
        return {'ok': true};
      };
      api.rpcs['lisany_class_leave'] = (_) {
        joined = false;
        return {'ok': true};
      };
      api.rpcs['lisany_class_push'] = (_) => {'ok': true};
      var shown = false;
      api.rpcs['lisany_class_show_me'] = (a) {
        shown = a['p_on'] == true && a['p_class'] == 'c1';
        return {'ok': true};
      };
      final state = await open(t, const ClassJoinScreen());
      state.completeLesson(1, 90);
      expect(find.text('Hələ heç bir sinfə qoşulmamısan.'), findsOneWidget);

      await t.enterText(find.byKey(const Key('class-code')), 'YANLIS');
      await t.tap(find.text('Tap'));
      await settle(t);
      expect(find.textContaining('Bu kodla sinif tapılmadı'), findsOneWidget);

      await t.enterText(find.byKey(const Key('class-code')), 'ABCD-EFGH');
      await t.tap(find.text('Tap'));
      await settle(t);
      expect(find.text('Müəllim: @muellim'), findsOneWidget);
      for (final s in teacherSees) {
        expect(find.text(s), findsOneWidget);
      }
      expect(find.text(teacherNeverSees), findsOneWidget);
      expect(find.text(teacherE2eNote), findsOneWidget);
      expect(find.textContaining(classmatesSee), findsOneWidget);

      // Razılıq yoxdur → düymə işləmir.
      await t.scrollUntilVisible(
        find.text(azUpper('Razıyam, qoşul')),
        200,
        scrollable: find
            .byType(Scrollable)
            .first, // TextField-in də öz Scrollable-ı var
      );
      await t.pumpAndSettle();
      await t.tap(find.text(azUpper('Razıyam, qoşul')));
      await settle(t);
      expect(joined, isFalse);

      await t.ensureVisible(find.byKey(const Key('class-consent')));
      await t.tap(find.byKey(const Key('class-consent')));
      await t.pumpAndSettle();
      // İstəyə bağlı ikinci razılıq: sinif yoldaşları.
      await t.ensureVisible(find.byKey(const Key('class-consent-classmates')));
      await t.tap(find.byKey(const Key('class-consent-classmates')));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text(azUpper('Razıyam, qoşul')),
        200,
        scrollable: find
            .byType(Scrollable)
            .first, // TextField-in də öz Scrollable-ı var
      );
      await t.pumpAndSettle();
      await t.tap(find.text(azUpper('Razıyam, qoşul')));
      await settle(t);
      expect(joined, isTrue);
      expect(shown, isTrue);
      expect(find.text('Müəllim @muellim irəliləyişini görür'), findsOneWidget);
      expect(find.text('Sinif lövhəsi bağlıdır'), findsOneWidget);
      // Server açıq mətn görmür; müəllim açır.
      expect(payload, isNot(contains('lessonScores')));
      final view = (await t.runAsync(() => openSealed(teacher, payload!)))!;
      expect((view as Map)['lessonScores'], {'1': 90});

      // Razılığı geri götür.
      await t.ensureVisible(find.text('Ayrıl'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ayrıl'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ayrıl').last);
      await settle(t);
      expect(joined, isFalse);
      expect(find.text('Hələ heç bir sinfə qoşulmamısan.'), findsOneWidget);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();
    });

    testWidgets('müəllim: sinif → şagirdlər → səhvlər → çıxar, kod, sil', (
      t,
    ) async {
      late Map<String, Object?> ali, veli;
      var code = 'ABCD-EFGH';
      var removed = false, deleted = false;
      Map<String, Object?> cls() => {
        'id': 'c1',
        'name': '7-A',
        'code': code,
        'students': [if (!removed) ali, veli],
      };
      api.rpcs['lisany_teacher_classes'] = (_) => {
        'classes': [if (!deleted) cls()],
      };
      api.rpcs['lisany_teacher_student'] = (_) => ali;
      api.rpcs['lisany_class_remove'] = (a) {
        removed = a['p_username'] == 'ali';
        return {'ok': true};
      };
      api.rpcs['lisany_class_new_code'] = (_) {
        code = 'WXYZ-2345';
        return {'class': cls()};
      };
      api.rpcs['lisany_class_delete'] = (_) {
        deleted = true;
        return {'ok': true};
      };
      final state = AppState();
      await t.runAsync(state.load);
      accountService = AccountService(
        api: api,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await t.runAsync(accountService.init);
      await t.runAsync(
        () => accountService.signup(password: 'parol12345', username: 'm'),
      );
      final key = accountService.keys!.publicKeyB64;
      ali = (await t.runAsync(() => row(key, 'ali', a: 12, mistake: true)))!;
      veli = (await t.runAsync(() => row(key, 'veli')))!;
      await t.pumpWidget(
        MaterialApp(theme: buildTheme(), home: const TeacherScreen()),
      );
      await settle(t);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();
      expect(find.text('7-A'), findsOneWidget);
      expect(find.text('2 şagird · bu gün 1 nəfər oxuyub'), findsOneWidget);

      await t.tap(find.text('7-A'));
      await t.pumpAndSettle();
      expect(find.text('ABCD-EFGH'), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget); // bu gün oxuyan
      // Az oxuyan yuxarıda: veli ali-dən əvvəl (ev tapşırıqları bölməsinin altında).
      await t.scrollUntilVisible(
        find.text('@ali'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      final veliY = t.getTopLeft(find.text('@veli')).dy;
      final aliY = t.getTopLeft(find.text('@ali')).dy;
      expect(veliY, lessThan(aliY));
      expect(find.textContaining('gün əvvəl oxuyub'), findsOneWidget);
      expect(find.text('1 səhv'), findsOneWidget);

      await t.tap(find.text('@ali'));
      await settle(t);
      expect(find.text('Bu gün'), findsOneWidget);
      await t.scrollUntilVisible(find.text('Dərs 2'), 300);
      expect(find.text(azUpper('Səhvlər · 1 sual')), findsOneWidget);

      // Şagirdi sinifdən çıxar.
      await t.tap(find.byTooltip('Sinifdən çıxar'));
      await t.pumpAndSettle();
      expect(find.text('@ali sinifdən çıxarılsın?'), findsOneWidget);
      await t.tap(find.text('Çıxar'));
      await settle(t);
      expect(removed, isTrue);
      expect(find.text('@ali'), findsNothing);
      expect(find.text('@veli'), findsOneWidget);

      // Sinfin kodunu dəyiş.
      await t.tap(find.byType(PopupMenuButton<String>));
      await t.pumpAndSettle();
      await t.tap(find.text('Yeni kod'));
      await t.pumpAndSettle();
      await t.tap(find.text('Yeni kod').last);
      await settle(t);
      expect(find.text('WXYZ-2345'), findsOneWidget);
      expect(find.text('ABCD-EFGH'), findsNothing);

      // Sinfi sil.
      await t.tap(find.byType(PopupMenuButton<String>));
      await t.pumpAndSettle();
      await t.tap(find.text('Sinfi sil'));
      await t.pumpAndSettle();
      await t.tap(find.text('Sil'));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 100)));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(deleted, isTrue);
      expect(find.text('7-A'), findsNothing);
      // Boş ekranda demo dövrlə oynayır — pumpAndSettle bitməz.
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets(
      'ekranı açmaq müəllim etmir — «Müəllim baxışı» şagirdə görünmür',
      (t) async {
        api.rpcs['lisany_teacher_classes'] = (_) => {'classes': const []};
        appState.isTeacher = false;
        final state = AppState();
        await t.runAsync(state.load);
        accountService = AccountService(
          api: api,
          state: state,
          keyStore: MemoryKeyStore(),
          kdf: KdfParams.fast,
        );
        await t.runAsync(accountService.init);
        await t.runAsync(
          () => accountService.signup(password: 'parol12345', username: 'u'),
        );
        // Boş ekranda demo dövrlə oynayır — pumpAndSettle bitməz, sabit pump.
        await t.pumpWidget(
          MaterialApp(theme: buildTheme(), home: const TeacherScreen()),
        );
        await t.runAsync(
          () => Future.delayed(const Duration(milliseconds: 500)),
        );
        await t.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const Key('class-demo-stage')), findsOneWidget);
        expect(appState.isTeacher, isFalse);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      },
    );

    testWidgets('müəllim sinif lövhəsini açır', (t) async {
      var board = false;
      Map<String, Object?> cls() => {
        'id': 'c1',
        'name': '7-A',
        'code': 'ABCD-EFGH',
        'board': board,
        'students': [
          {'username': 'ali', 'show_name': true},
          {'username': 'veli'},
        ],
      };
      api.rpcs['lisany_teacher_classes'] = (_) => {
        'classes': [cls()],
      };
      api.rpcs['lisany_class_set_board'] = (a) {
        board = a['p_on'] == true;
        return {'class': cls()};
      };
      appState.isTeacher = false;
      await open(t, const TeacherScreen());
      await settle(t);
      expect(appState.isTeacher, isTrue); // sinfi var → müəllimdir
      appState.isTeacher = false;
      await t.tap(find.text('7-A'));
      await t.pumpAndSettle();
      expect(find.text('Şagirdlərə bağlıdır'), findsOneWidget);
      expect(find.textContaining('(1/2)'), findsOneWidget);
      await t.tap(find.byKey(const Key('class-board-switch')));
      await settle(t);
      expect(board, isTrue);
      expect(
        find.text('Şagirdlər sinfin statistikasını görür'),
        findsOneWidget,
      );
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();
    });

    testWidgets('şagird lövhəsi: razılıq verməyən adları görmür', (t) async {
      var me = false;
      var off = true;
      DateTime? peeked;
      api.rpcs['lisany_class_board'] = (a) {
        if (off) return {'error': 'board_off'};
        // Server kimi: siyahı yalnız «Sıralamaya bax» ilə gəlir, baxış paylaşmanı kilidləyir.
        if (me && peeked == null && a['p_names'] == true) {
          peeked = DateTime.now();
        }
        final names = me && peeked != null;
        return {
          'name': '7-A',
          'board': true,
          'show_name': me,
          'names_hidden': me && !names,
          'locked_until': peeked
              ?.add(const Duration(days: 1))
              .toUtc()
              .toIso8601String(),
          'total': 3,
          'today': 2,
          'week': 3,
          'shown': me ? 2 : 1,
          'xp': 400,
          'avg_lessons': 4,
          'students': [
            if (names) ...[
              {'username': 'ali', 'lessons_done': 6, 'xp': 300, 'today': true},
              {'username': 'u', 'lessons_done': 2, 'xp': 100, 'me': true},
            ],
          ],
        };
      };
      final shows = <bool>[];
      api.rpcs['lisany_class_show_me'] = (a) {
        final on = a['p_on'] == true;
        shows.add(on);
        if (!on && peeked != null) return {'error': 'share_locked'};
        if (!on) peeked = null;
        me = on;
        return {'ok': true};
      };
      await open(t, const ClassBoardScreen(classId: 'c1', name: '7-A'));
      await settle(t);
      expect(find.text('Müəllim sinif lövhəsini hələ açmayıb'), findsOneWidget);

      off = false;
      await t.pumpWidget(
        MaterialApp(
          theme: buildTheme(),
          // Başqa açar: yeni State, lövhə yenidən yüklənir.
          home: const ClassBoardScreen(
            key: ValueKey('again'),
            classId: 'c1',
            name: '7-A',
          ),
        ),
      );
      await settle(t);
      expect(find.text('3'), findsOneWidget); // şagird
      expect(find.text('bu gün oxuyub'), findsOneWidget);
      expect(
        find.textContaining('1 sinif yoldaşın sıralamadadır'),
        findsOneWidget,
      );
      expect(find.text('@ali'), findsNothing);

      final toggle = find.byKey(const Key('board-show-me'));
      final status = find.byKey(const Key('board-show-me-status'));
      final peek = find.byKey(const Key('board-peek'));
      await t.tap(toggle);
      await settle(t);
      expect(me, isTrue);
      // Razılıq verdi, amma baxmadı: adlar hələ gəlmir, dərhal geri götürə bilir.
      expect(find.text('@ali'), findsNothing);
      expect(peek, findsOneWidget);
      expect(t.widget<Text>(status).data, contains('hələ baxmamısan'));
      await t.tap(toggle);
      await settle(t);
      expect(me, isFalse);
      expect(shows, [true, false]);
      expect(peek, findsNothing);

      // Yenidən açır, «Sıralamaya bax» → xəbərdarlıq; «Ləğv et» heç nə açmır.
      await t.tap(toggle);
      await settle(t);
      await t.ensureVisible(peek);
      await t.tap(peek);
      await settle(t);
      expect(find.text('Sıralamaya baxırsan?'), findsOneWidget);
      await t.tap(find.text('Ləğv et'));
      await settle(t);
      expect(peeked, isNull);
      expect(find.text('@ali'), findsNothing);

      await t.ensureVisible(peek);
      await t.tap(peek);
      await settle(t);
      await t.tap(find.byKey(const Key('board-peek-confirm')));
      await settle(t);
      expect(peeked, isNotNull);
      expect(find.text('@ali'), findsOneWidget);
      expect(find.textContaining('SƏN'), findsOneWidget);
      expect(find.textContaining('1 nəfər adını göstərmir'), findsOneWidget);
      // Baxdı → açar 1 gün kilidlidir.
      await t.tap(toggle);
      await t.pump();
      await t.pump(const Duration(milliseconds: 300));
      expect(shows, [true, false, true]); // bağlamaq istəyi serverə getmədi
      expect(find.textContaining('1 gün bağlaya bilməzsən'), findsOneWidget);
      expect(t.widget<Switch>(toggle).value, isTrue);
      expect(t.widget<Text>(status).data, contains('baxmısan'));
      expect(t.widget<Text>(status).data, contains('sabah'));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();
    });

    testWidgets('müəllim ev tapşırığı verir, kim bitirdiyini görür, silir', (
      t,
    ) async {
      late Map<String, Object?> ali, veli;
      var hw = <Map<String, Object?>>[];
      Map<String, Object?> cls() => {
        'id': 'c1',
        'name': '7-A',
        'code': 'ABCD-EFGH',
        'assignments': hw,
        'students': [ali, veli],
      };
      api.rpcs['lisany_teacher_classes'] = (_) => {
        'classes': [cls()],
      };
      Map<String, Object?>? sent;
      api.rpcs['lisany_class_assign'] = (a) {
        sent = a;
        hw = [
          {'lesson': 1, 'level': a['p_level'], 'due': a['p_due']},
        ];
        return {'class': cls()};
      };
      api.rpcs['lisany_class_unassign'] = (a) {
        hw = [];
        return {'class': cls()};
      };
      await open(t, const SizedBox());
      final key = accountService.keys!.publicKeyB64;
      final other = (await t.runAsync(newAccountKeys))!;
      // ali: Dərs 1 — 3 səviyyə; veli-nin nüsxəsi başqa açarla → naməlum.
      ali = (await t.runAsync(() => row(key, 'ali')))!;
      veli = (await t.runAsync(() => row(other.publicKeyB64, 'veli')))!;
      await t.pumpWidget(
        MaterialApp(theme: buildTheme(), home: const TeacherScreen()),
      );
      await settle(t);
      await t.tap(find.text('7-A'));
      await t.pumpAndSettle();
      expect(find.textContaining('yolun başında görəcək'), findsOneWidget);

      await t.tap(find.byKey(const Key('homework-add')));
      await t.pumpAndSettle();
      expect(find.text('Hansı səviyyəyə qədər'), findsOneWidget);
      await t.tap(find.byKey(const Key('homework-level-3')));
      await t.pump();
      await t.tap(find.text('1 həftə'));
      await t.pump();
      await t.tap(find.byKey(const Key('homework-save')));
      await settle(t);
      final now = DateTime.now();
      expect(sent, {
        'p_class': 'c1',
        'p_lesson': 2, // şagirdlərin ortancı 1 dərs bitirib → növbəti
        'p_level': 3,
        'p_due': dayKey(DateTime(now.year, now.month, now.day + 7)),
      });
      // Fake server Dərs 1 qaytarır: ali 3 səviyyəni bitirib, veli naməlum.
      expect(
        t.widget<Text>(find.byKey(const Key('homework-count-1'))).data,
        '1/2',
      );

      await t.tap(find.textContaining('3-cü səviyyəyə qədər'));
      await t.pumpAndSettle();
      expect(find.text('Bitirib (1)'), findsOneWidget);
      expect(find.text('@ali'), findsWidgets);
      expect(find.text('Məlumatı açılmadı (1)'), findsOneWidget);
      await t.tap(find.text('Sil'));
      await t.pumpAndSettle();
      expect(find.text('Ev tapşırığı silinsin?'), findsOneWidget);
      await t.tap(find.text('Sil').last);
      await settle(t);
      expect(api.rpcCalls.last.$1, 'lisany_class_unassign');
      expect(find.byKey(const Key('homework-count-1')), findsNothing);
    });

    testWidgets('şagird ev tapşırığını yolun başında görür', (t) async {
      final due = DateTime.now().add(const Duration(days: 3));
      api.rpcs['lisany_my_classes'] = (_) => {
        'classes': [
          {
            'id': 'c1',
            'name': '7-A',
            'teacher': 'muellim',
            'assignments': [
              {'lesson': 1, 'level': 2, 'due': dayKey(due)},
              {'lesson': 3, 'level': 1},
              {'lesson': 2, 'level': 1},
            ],
          },
        ],
      };
      Lesson? opened;
      await open(t, Scaffold(body: HomeworkPanel(onOpen: (l) => opened = l)));
      // Qeydiyyatdan sonrakı sinxron siyahını artıq yükləyib; burada yenidən.
      await t.runAsync(accountService.refreshClasses);
      appState
        ..lessonScores.clear()
        ..lessonLevels.clear()
        ..completeLesson(2, 90); // Dərs 2 bitib → o tapşırıq hazırdır
      await t.pumpAndSettle();
      expect(find.byKey(const Key('homework-panel')), findsOneWidget);
      expect(find.text('1/3 hazırdır'), findsOneWidget);
      // Son tarixi olan əvvəldir; bitmiş Dərs 2 siyahıda yoxdur.
      final first = t.getTopLeft(find.textContaining('Dərs 1 ·')).dy;
      final third = t.getTopLeft(find.textContaining('Dərs 3 ·')).dy;
      expect(first, lessThan(third));
      expect(find.textContaining('Dərs 2 ·'), findsNothing);
      expect(find.text('0/2'), findsOneWidget);
      await t.tap(find.textContaining('Dərs 3 ·'));
      expect(opened?.n, 3);

      appState
        ..completeLesson(1, 90)
        ..completeLesson(1, 90, level: 2)
        ..completeLesson(3, 90);
      await t.pumpAndSettle();
      expect(find.text('Hamısını bitirmisən. Afərin!'), findsOneWidget);
      appState
        ..lessonScores.clear()
        ..lessonLevels.clear();
    });
  });
}
