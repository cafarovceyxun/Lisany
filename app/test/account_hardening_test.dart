// Server sərtləşdirməsinə (20261211150000_lisany_hardening.sql) app tərəfi və audit 1.3:
// açma (unlock) gedən sinxronu gözləyir, `rate_limited` səssiz təkrarlanır, sinif üzvü adı silə bilmir.
import 'dart:async';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/account_api.dart';
import 'package:lisany/data/account/account_service.dart';
import 'package:lisany/data/account/vault.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/screens/account_screen.dart';
import 'package:lisany/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'account_test.dart' show FakeApi;

/// `me()` qapıda gözləyə bilir; eyni anda neçə sinxronun serverə getdiyini sayır.
class GatedApi extends FakeApi {
  Completer<void>? gate;
  int inFlight = 0, maxInFlight = 0, meCalls = 0;

  /// Növbəti N yazı `rate_limited` alır (başqa cihaz indicə yazıb).
  int rateLimited = 0;

  @override
  Future<AccountSnapshot> me() async {
    meCalls++;
    inFlight++;
    maxInFlight = max(maxInFlight, inFlight);
    try {
      if (gate case final g?) await g.future;
      return await super.me();
    } finally {
      inFlight--;
    }
  }

  @override
  Future<int> saveProgress(String e, Map<String, Object?> s, int baseRev) {
    if (rateLimited > 0 && session && keyWrap != null) {
      rateLimited--;
      throw const AccountException('rate_limited');
    }
    return super.saveProgress(e, s, baseRev);
  }
}

void main() {
  group('AccountService (sərtləşdirmə)', () {
    late AppState state;
    late GatedApi api;
    late AccountService acc;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      state = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await state.load();
      api = GatedApi();
      acc = AccountService(
        api: api,
        state: state,
        debounce: const Duration(milliseconds: 5),
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await acc.init();
    });

    tearDown(() {
      acc.dispose();
      state.dispose();
    });

    test(
      'unlock gedən sinxronu gözləyir, iki sinxron üst-üstə düşmür',
      () async {
        state.completeLesson(1, 90, earnedXp: 20);
        await acc.signup(password: 'parol12345', username: 'ali');

        SharedPreferences.setMockInitialValues({}); // təzə telefon
        final state2 = AppState(clock: () => DateTime(2026, 12, 8, 12));
        await state2.load();
        final phone2 = AccountService(
          api: api,
          state: state2,
          debounce: const Duration(milliseconds: 5),
          keyStore: MemoryKeyStore(),
          kdf: KdfParams.fast,
        );
        await phone2.init();
        await phone2.signInWithPasskey();
        expect(phone2.needsUnlock, isTrue);

        // Sinxron (məs. app fondan qayıdanda) server cavabını gözləyir…
        final gate = api.gate = Completer<void>();
        api.maxInFlight = 0;
        final syncing = phone2.sync();
        await Future<void>.delayed(Duration.zero);
        expect(api.inFlight, 1);
        // …bu vaxt istifadəçi parolu yazır. Açma sinxron bitənə qədər serverə getmir.
        final unlocking = phone2.unlock('parol12345');
        await Future<void>.delayed(const Duration(milliseconds: 10));
        expect(api.inFlight, 1, reason: 'unlock gedən sinxronu gözləməlidir');
        api.gate = null;
        gate.complete();
        await syncing;
        await unlocking;

        expect(api.maxInFlight, 1);
        expect(phone2.needsUnlock, isFalse);
        expect(phone2.status, SyncStatus.idle);
        expect(state2.lessonScores, {1: 90});
        phone2.dispose();
        state2.dispose();
      },
    );

    test('açma gedərkən istənən sinxron sonra işləyir', () async {
      await acc.signup(password: 'parol12345');
      final gate = api.gate = Completer<void>();
      final unlocking = acc.unlock('parol12345');
      await Future<void>.delayed(Duration.zero);
      final calls = api.meCalls;
      await acc.sync(); // növbəyə düşür, dərhal qayıdır
      expect(api.meCalls, calls);
      api.gate = null;
      gate.complete();
      await unlocking;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(
        api.meCalls,
        greaterThan(calls),
        reason: 'növbədəki sinxron işləməli idi',
      );
      expect(api.maxInFlight, 1);
    });

    test('rate_limited xəta deyil: yazı bir az sonra təkrarlanır', () async {
      await acc.signup(password: 'parol12345');
      final before = api.saves;
      api.rateLimited = 1;
      state.completeLesson(1, 90, earnedXp: 20);
      await acc.sync();
      expect(acc.status, SyncStatus.idle);
      expect(api.saves, before);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(api.saves, before + 1);
      expect(acc.status, SyncStatus.idle);
      expect(api.summary?['lessonsDone'], 1);
    });

    test('in_class və friend_not_found mətni var', () {
      expect(
        accountErrorText(const AccountException('in_class')),
        contains('sinifdən ayrıl'),
      );
      expect(
        accountErrorText(const AccountException('friend_not_found')),
        contains('qoy o səni əlavə etsin'),
      );
    });
  });

  testWidgets('sinif üzvü: adı silmək təklif olunmur, səbəbi yazılır', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await t.runAsync(state.load);
    final api = FakeApi();
    api.rpcs['lisany_my_classes'] = (_) => {
      'classes': [
        {'id': 'c1', 'name': '7-A', 'teacher': 'muellim', 'teacher_key': null},
      ],
    };
    accountService = AccountService(
      api: api,
      state: state,
      keyStore: MemoryKeyStore(),
      kdf: KdfParams.fast,
    );
    await t.runAsync(accountService.init);
    await t.runAsync(
      () => accountService.signup(password: 'parol12345', username: 'ali'),
    );
    await t.runAsync(accountService.refreshClasses);
    expect(accountService.joinedClasses, hasLength(1));

    await t.pumpWidget(
      MaterialApp(theme: buildTheme(), home: const AccountScreen()),
    );
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await t.pumpAndSettle();

    final name = find.byWidgetPredicate(
      (w) => w is TextField && w.controller?.text == 'ali',
    );
    await t.scrollUntilVisible(
      name,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final ctl = t.widget<TextField>(name).controller!;
    final field = find.byWidgetPredicate(
      (w) => w is TextField && w.controller == ctl,
    );
    final save = find.text('Saxla');
    final why = find.textContaining('sinifdən ayrıl');

    await t.enterText(field, '');
    await t.pump();
    expect(save, findsNothing);
    expect(why, findsOneWidget);

    // Adı dəyişmək olar.
    await t.enterText(field, 'veli');
    await t.pump();
    expect(save, findsOneWidget);
    expect(why, findsNothing);

    accountService.dispose();
    state.dispose();
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
