import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/account_api.dart';
import 'package:lisany/data/account/account_service.dart';
import 'package:lisany/data/account/progress_sync.dart';
import 'package:lisany/data/account/recovery_code.dart';
import 'package:lisany/data/account/vault.dart';
import 'package:lisany/data/app_state.dart';
import 'package:lisany/screens/account_screen.dart';
import 'package:lisany/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yaddaşda işləyən server: Supabase Auth + `lisany_*` RPC-lərinin sadə modeli.
class FakeApi implements AccountApi {
  /// Köhnə (şifrəsiz) irəliləyiş — şifrəli yazıda boşalır.
  Map<String, Object?> progress = {};
  int rev = 0;

  /// Serverin gördüyü hər şey: şifrəli mətn + açıq xülasə + bağlanmış açar.
  String? enc;
  Map<String, Object?>? summary, keyWrap;
  String? publicKey, privateEnc;
  final String uid = 'user-1';
  AccountProfile prof = const AccountProfile();
  int saves = 0;
  bool session = false;
  String? email, password;
  final labels = <String>[];
  final lost = StreamController<void>.broadcast();

  /// Növbəti saveProgress-dən əvvəl "başqa cihaz" bunu (şifrəli) yazır.
  String? otherDeviceWrites;
  String? failWith;

  /// signInWithPasskey bu kodla yıxılır (məs. `passkey_cancelled`).
  String? passkeyFails;

  void _check() {
    if (failWith != null) throw AccountException(failWith!);
    if (!session) throw const AccountException('session');
  }

  /// Verilibsə `init` bu xəta ilə yıxılır (klient qurula bilmədi).
  Object? initFails;

  @override
  Future<void> init() async {
    if (initFails != null) throw initFails!;
  }

  @override
  bool get hasSession => session;
  @override
  Stream<void> get sessionLost => lost.stream;
  @override
  String? get userId => session ? uid : null;

  @override
  Future<void> signUp(String code, String pw) async {
    if (pw.length < 8) throw const AccountException('weak_password');
    email = recoveryEmail(code);
    password = pw;
    session = true;
  }

  @override
  Future<void> signInWithPasskey() async {
    if (passkeyFails != null) throw AccountException(passkeyFails!);
    session = true;
  }

  @override
  Future<void> signInWithRecovery(String code, String pw) async {
    if (recoveryEmail(code) != email || pw != password) {
      throw const AccountException('bad_credentials');
    }
    session = true;
  }

  @override
  Future<void> registerPasskey(String label) async {
    _check();
    labels.add(label);
  }

  @override
  Future<List<PasskeyInfo>> passkeys() async => [
    for (final (i, l) in labels.indexed)
      PasskeyInfo('$i', l, DateTime.utc(2026, 12, 8)),
  ];
  @override
  Future<void> deletePasskey(String id) async => labels.removeAt(int.parse(id));

  @override
  Future<void> signOut() async => session = false;

  AccountSnapshot get _snap => AccountSnapshot(
    prof,
    progress,
    rev,
    progressEnc: enc,
    keyWrap: keyWrap,
    publicKey: publicKey,
    privateEnc: privateEnc,
  );

  @override
  Future<AccountSnapshot> me() async {
    _check();
    return _snap;
  }

  @override
  Future<int> saveProgress(
    String e,
    Map<String, Object?> s,
    int baseRev,
  ) async {
    _check();
    if (keyWrap == null) throw const AccountException('no_keys');
    if (otherDeviceWrites != null) {
      enc = otherDeviceWrites!;
      rev++;
      otherDeviceWrites = null;
    }
    if (baseRev != rev) throw ProgressConflict(progress, rev, enc);
    saves++;
    enc = e;
    summary = s;
    progress = {};
    return ++rev;
  }

  @override
  Future<void> setKeys({
    required String password,
    required Map<String, Object?> keyWrap,
    required String publicKey,
    required String privateEnc,
  }) async {
    _check();
    if (this.keyWrap != null) throw const AccountException('keys_exist');
    if (password != this.password) {
      throw const AccountException('bad_credentials');
    }
    this.keyWrap = keyWrap;
    this.publicKey = publicKey;
    this.privateEnc = privateEnc;
  }

  @override
  Future<AccountProfile> updateProfile({
    required String? username,
    required bool share,
    required bool leaderboard,
  }) async {
    _check();
    if (username == 'tutulub') throw const AccountException('username_taken');
    return prof = AccountProfile(
      username: username,
      shareProgress: share,
      inLeaderboard: leaderboard,
    );
  }

  @override
  Future<void> changePassword(
    String o,
    String n,
    Map<String, Object?>? wrap,
  ) async {
    _check();
    if (o != password) throw const AccountException('bad_credentials');
    if (keyWrap != null && wrap == null) {
      throw const AccountException('bad_keys');
    }
    password = n;
    keyWrap = wrap ?? keyWrap;
  }

  @override
  Future<String> newRecoveryCode(String pw) async => 'R';
  @override
  Future<void> deleteAccount(String pw) async {}
  @override
  Future<PublicProfile> profile(String u) async =>
      throw const AccountException('not_found');
  @override
  Future<Leaderboard> leaderboard() async => const Leaderboard([], null);
  @override
  Future<FriendsList> friends() async => const FriendsList([], [], []);
  @override
  Future<bool> addFriend(String u) async => false;
  @override
  Future<void> removeFriend(String u) async {}

  /// Müəllim modu RPC-ləri: ad → cavab (classroom_test).
  final rpcs = <String, Map<String, Object?> Function(Map<String, Object?>)>{};
  final rpcCalls = <(String, Map<String, Object?>)>[];

  @override
  Future<Map<String, Object?>> rpc(
    String fn, [
    Map<String, Object?>? args,
  ]) async {
    rpcCalls.add((fn, args ?? const {}));
    final h = rpcs[fn];
    if (h == null) throw const AccountException(AccountException.server);
    final r = h(args ?? const {});
    if (r['error'] case final String e) throw AccountException(e);
    return r;
  }
}

Future<Map<String, Object?>> serverProgress(
  FakeApi api,
  AccountService acc,
) async => ((await openJson(acc.keys!.dataKey, api.enc!, aad: api.uid)) as Map)
    .cast<String, Object?>();

Future<String> encFor(AccountService acc, Map<String, Object?> p) =>
    sealJson(acc.keys!.dataKey, p, aad: 'user-1');

Map<String, Object?> prog({
  Map<String, int> scores = const {},
  Map<String, int> levels = const {},
  int xp = 0,
  int streak = 0,
  String? day,
  String? resetAt,
  List<Map<String, Object?>> mistakes = const [],
  Map<String, String> review = const {},
}) => {
  'v': 1,
  'resetAt': ?resetAt,
  'lessonScores': scores,
  'lessonLevels': levels,
  'xp': xp,
  'streak': streak,
  'lastStudyDay': ?day,
  'reviewDone': review,
  'mistakes': mistakes,
};

void main() {
  group('mergeProgress', () {
    test('birlik: dərs, səviyyə, XP, təkrar ən yaxşısı ilə', () {
      final m = mergeProgress(
        prog(
          scores: {'1': 90, '2': 70},
          levels: {'1': 3, '2': 1},
          xp: 100,
          review: {'b1': '2026-12-07'},
        ),
        prog(
          scores: {'2': 85, '3': 60},
          levels: {'2': 2, '3': 1},
          xp: 80,
          review: {'b1': '2026-12-08', 'b2': '2026-12-01'},
        ),
      );
      expect(m['lessonScores'], {'1': 90, '2': 85, '3': 60});
      expect(m['lessonLevels'], {'1': 3, '2': 2, '3': 1});
      expect(m['xp'], 100);
      expect(m['reviewDone'], {'b1': '2026-12-08', 'b2': '2026-12-01'});
    });

    test('seriya son oxunan gündən götürülür, eyni gündə böyüyü', () {
      expect(
        mergeProgress(
          prog(scores: {'1': 1}, streak: 9, day: '2026-12-01'),
          prog(scores: {'1': 1}, streak: 2, day: '2026-12-08'),
        )['streak'],
        2,
      );
      expect(
        mergeProgress(
          prog(scores: {'1': 1}, streak: 3, day: '2026-12-08'),
          prog(scores: {'1': 1}, streak: 5, day: '2026-12-08'),
        )['streak'],
        5,
      );
    });

    test('səhvlər birləşir, eyni təmrində sözlər qoşulur', () {
      final m = mergeProgress(
        prog(
          scores: {'1': 1},
          mistakes: [
            {
              'l': 1,
              'e': 'q1_01',
              'w': ['a'],
            },
          ],
        ),
        prog(
          scores: {'1': 1},
          mistakes: [
            {
              'l': 1,
              'e': 'q1_01',
              'w': ['b'],
            },
            {'l': 2, 'e': 'q2_03', 'w': <String>[]},
          ],
        ),
      );
      expect(m['mistakes'], [
        {
          'l': 1,
          'e': 'q1_01',
          'w': ['a', 'b'],
        },
        {'l': 2, 'e': 'q2_03', 'w': <String>[]},
      ]);
    });

    test('düzəldilən səhv o biri tərəfdən geri gəlmir', () {
      const made = '2026-12-08T10:00:00.000Z';
      const fixed = '2026-12-08T11:00:00.000Z';
      const again = '2026-12-08T12:00:00.000Z';
      final server = prog(
        scores: {'1': 1},
        mistakes: [
          {
            'l': 1,
            'e': 'q1_01',
            'w': ['a'],
            't': made,
          },
          // köhnə versiyanın vaxtsız qeydi
          {'l': 1, 'e': 'q1_02', 'w': <String>[]},
        ],
      );
      final phone = {
        ...prog(scores: {'1': 1}),
        'mistakesCleared': {'1|q1_01': fixed, '1|q1_02': fixed},
      };
      for (final m in [
        mergeProgress(phone, server),
        mergeProgress(server, phone),
      ]) {
        expect(m['mistakes'], isEmpty);
        expect(m['mistakesCleared'], {'1|q1_01': fixed, '1|q1_02': fixed});
      }
      // Düzəldiləndən sonra yenidən səhv edilib — qalır, silinmə qeydi düşür.
      final later = prog(
        scores: {'1': 1},
        mistakes: [
          {
            'l': 1,
            'e': 'q1_01',
            'w': ['b'],
            't': again,
          },
        ],
      );
      final m = mergeProgress(mergeProgress(phone, server), later);
      expect(m['mistakes'], [
        {
          'l': 1,
          'e': 'q1_01',
          'w': ['b'],
          't': again,
        },
      ]);
      expect(m['mistakesCleared'], {'1|q1_02': fixed});
    });

    test('yalnız silinmə qeydi olan tərəf boş sayılmır', () {
      final phone = {
        'mistakesCleared': {'1|q1_01': '2026-12-08T11:00Z'},
      };
      expect(isEmptyProgress(phone), isFalse);
    });

    test('sonra sıfırlanan tərəf bütövlükdə qalib gəlir', () {
      final old = prog(scores: {'1': 90, '2': 80}, xp: 300);
      final reset = prog(
        scores: {'1': 50},
        xp: 10,
        resetAt: '2026-12-08T10:00Z',
      );
      for (final m in [mergeProgress(old, reset), mergeProgress(reset, old)]) {
        expect(m['lessonScores'], {'1': 50});
        expect(m['xp'], 10);
      }
    });

    test('boş tərəf o birini dəyişmir; pis tiplər atılır', () {
      final a = prog(scores: {'1': 90}, xp: 5);
      expect(progressKey(mergeProgress(a, {})), progressKey(a));
      expect(progressKey(mergeProgress({}, a)), progressKey(a));
      final bad = normalizeProgress({
        'lessonScores': {'x': 1, '2': 'çox', '3': 70},
        'xp': -5,
        'mistakes': [
          {'l': '1'},
          'x',
        ],
      });
      expect(bad['lessonScores'], {'2': 0, '3': 70});
      expect(bad['xp'], 0);
      expect(bad['mistakes'], isEmpty);
    });
  });

  group('AppState export/import', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('gediş-dönüş eyni məzmunu verir, ürəklər toxunulmur', () async {
      final s = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await s.load();
      s.completeLesson(1, 90, earnedXp: 20);
      s.completeLesson(1, 95, level: 2);
      s.addMistake(2, 'q2_01', ['بَيْتٌ']);
      s.loseHeart();
      final out = s.exportProgress();

      final t = AppState(clock: () => DateTime(2026, 12, 8, 11));
      await t.load();
      t.importProgress(out);
      expect(progressKey(t.exportProgress()), progressKey(out));
      expect(t.levelsDone(1), 2);
      expect(t.streak, 1);
      expect(t.hearts, AppState.maxHearts);
      s.dispose();
      t.dispose();
    });

    test(
      'düzəldilən səhv sinxronda geri gəlmir (cihaz → server → cihaz)',
      () async {
        var now = DateTime(2026, 12, 8, 10);
        final s = AppState(clock: () => now);
        await s.load();
        s.addMistake(1, 'q1_01', ['بَيْتٌ']);
        final server = s.exportProgress(); // səhv serverə getdi
        now = now.add(const Duration(minutes: 5));
        s.fixMistake(1, 'q1_01');
        final merged = mergeProgress(s.exportProgress(), server);
        s.importProgress(merged);
        expect(s.mistakes, isEmpty);
        // Yenidən yüklənəndə də silinmə qeydi qalır.
        final t = AppState(clock: () => now);
        await t.load();
        expect(t.clearedMistakes, contains('1|q1_01'));
        expect(mergeProgress(t.exportProgress(), server)['mistakes'], isEmpty);
        s.dispose();
        t.dispose();
      },
    );

    test('sıfırlama vaxtı yazılır və sinxronda qalib gəlir', () async {
      final s = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await s.load();
      s.completeLesson(1, 90);
      final before = s.exportProgress();
      await s.reset();
      final after = s.exportProgress();
      expect(after['resetAt'], isNotNull);
      final m = mergeProgress(before, after);
      expect(m['lessonScores'], isEmpty);
      s.dispose();
    });
  });

  group('recoveryEmail', () {
    test('SQL lisany_recovery_email ilə eyni nümunə', () {
      const want = 'r-53357ffdce289003ff56b7708ff908b2@lisany.invalid';
      expect(recoveryEmail('ABCD-EFGH-JKMN-PQRS-TVWX-YZ01'), want);
      expect(recoveryEmail('abcd efgh-jkmn-pqrs-tvwx-yz01'), want);
    });

    test('yeni kod 24 simvol, Crockford əlifbası', () {
      final c = newRecoveryCode();
      expect(
        c,
        matches(RegExp(r'^[0-9A-HJKMNP-TV-Z]{4}(-[0-9A-HJKMNP-TV-Z]{4}){5}$')),
      );
      expect(
        looksLikeRecoveryCode(c.toLowerCase().replaceAll('-', ' ')),
        isTrue,
      );
      expect(normalizeCode('o1l-I'), '0111');
    });
  });

  group('AccountService', () {
    late AppState state;
    late FakeApi api;
    late AccountService acc;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      SharedPreferences.setMockInitialValues({});
      state = AppState(clock: () => DateTime(2026, 12, 8, 10));
      await state.load();
      api = FakeApi();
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

    test('qeydiyyat bu cihazın irəliləyişini hesaba yazır', () async {
      state.completeLesson(1, 90, earnedXp: 20);
      final code = await acc.signup(password: 'parol12345', username: 'ali');
      expect(looksLikeRecoveryCode(code), isTrue);
      expect(api.email, recoveryEmail(code));
      expect(acc.signedIn, isTrue);
      expect(acc.profile.username, 'ali');
      expect(acc.passkeyLabel, '@ali');
      expect((await serverProgress(api, acc))['lessonScores'], {'1': 90});
      // Server açıq mətn görmür: yalnız reytinq rəqəmləri.
      expect(api.enc, isNot(contains('lessonScores')));
      expect(api.summary, {
        'lessonsDone': 1,
        'crowns': 0,
        'xp': 20,
        'streak': 1,
        'lastStudyDay': '2026-12-08',
        'lessonLevels': <String, int>{},
      });
      expect(api.keyWrap.toString(), isNot(contains('parol12345')));
      expect(acc.status, SyncStatus.idle);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('account.active'), isTrue);
    });

    test('ad tutulubsa hesab yenə yaranır, xəta saxlanır', () async {
      final code = await acc.signup(
        password: 'parol12345',
        username: 'tutulub',
      );
      expect(code, isNotEmpty);
      expect(acc.signedIn, isTrue);
      expect(acc.profile.username, isNull);
      expect(acc.usernameError?.code, 'username_taken');
      expect(acc.passkeyLabel, 'Lisany');
    });

    test(
      'başqa cihazda giriş açarı ilə daxil olanda irəliləyişlər birləşir',
      () async {
        api.progress = prog(
          scores: {'1': 90, '2': 80},
          levels: {'1': 3},
          xp: 200,
        );
        api.rev = 5;
        api.password = 'parol12345';
        state.completeLesson(1, 50, earnedXp: 10);
        state.completeLesson(2, 85);
        state.completeLesson(3, 70);
        // Şifrədən əvvəlki hesab: açar yoxdur, parol soruşulur.
        await acc.signInWithPasskey();
        expect(acc.needsUnlock, isTrue);
        expect(api.saves, 0);
        await expectLater(
          acc.unlock('sehv-parol'),
          throwsA(isA<AccountException>()),
        );
        expect(api.keyWrap, isNull);
        await acc.unlock('parol12345');
        expect(acc.needsUnlock, isFalse);
        expect(state.lessonScores, {1: 90, 2: 85, 3: 70});
        expect(state.levelsDone(1), 3);
        // Serverin bazası + bu cihazda qazanılan 10 XP (əvvəl maksimum idi — 10 itirdi).
        expect(state.xp, 210);
        expect(
          ((await serverProgress(api, acc))['lessonScores'] as Map)['3'],
          70,
        );
        expect(api.progress, isEmpty); // köhnə açıq mətn silindi
        expect(api.rev, 6);
      },
    );

    test('giriş açarı ləğv ediləndə daxil olunmur', () async {
      api.passkeyFails = 'passkey_cancelled';
      await expectLater(
        acc.signInWithPasskey(),
        throwsA(isA<AccountException>()),
      );
      expect(acc.signedIn, isFalse);
    });

    test(
      'ziddiyyət: başqa cihaz araya yazanda birləşdirib təkrar göndərir',
      () async {
        await acc.signup(password: 'parol12345');
        api.otherDeviceWrites = await encFor(
          acc,
          prog(scores: {'5': 77}, xp: 500),
        );
        state.completeLesson(1, 90);
        await acc.sync();
        expect((await serverProgress(api, acc))['lessonScores'], {
          '1': 90,
          '5': 77,
        });
        expect(state.lessonScores, {1: 90, 5: 77});
        expect(state.xp, 500);
      },
    );

    test(
      'dəyişiklik gecikmə ilə özü göndərilir; ürək dəyişikliyi göndərilmir',
      () async {
        await acc.signup(password: 'parol12345');
        final saves = api.saves;
        state.loseHeart();
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(api.saves, saves);
        state.completeLesson(1, 90);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(api.saves, saves + 1);
      },
    );

    test('sessiya serverdə ölübsə cihaz çıxarılır, irəliləyiş qalır', () async {
      await acc.signup(password: 'parol12345');
      state.completeLesson(1, 90);
      api.session = false;
      await acc.sync();
      expect(acc.signedIn, isFalse);
      expect(acc.sessionRevoked, isTrue);
      expect(state.isDone(1), isTrue);
    });

    test('Auth sessiyanı özü bağlayanda da (sessionLost)', () async {
      await acc.signup(password: 'parol12345');
      api.lost.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(acc.signedIn, isFalse);
      expect(acc.sessionRevoked, isTrue);
    });

    test('açılışda sessiya bərpa olunmayıbsa "çıxarıldı" göstərilir', () async {
      await acc.signup(password: 'parol12345');
      api.session = false;
      final again = AccountService(
        api: api,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await again.init();
      expect(again.signedIn, isFalse);
      expect(again.sessionRevoked, isTrue);
      again.dispose();
    });

    test('özün çıxanda "çıxarıldı" yazılmır', () async {
      await acc.signup(password: 'parol12345');
      await acc.logout();
      api.lost.add(null);
      await Future<void>.delayed(Duration.zero);
      expect(acc.signedIn, isFalse);
      expect(acc.sessionRevoked, isFalse);
      expect(api.session, isFalse);
    });

    test('internet yoxdursa status offline, sessiya qalır', () async {
      await acc.signup(password: 'parol12345');
      api.failWith = AccountException.network;
      await acc.sync();
      expect(acc.status, SyncStatus.offline);
      expect(acc.signedIn, isTrue);
    });

    test('bərpa: kod + parol', () async {
      final code = await acc.signup(password: 'parol12345');
      await acc.logout();
      await expectLater(
        acc.recover(code, 'sehv-parol'),
        throwsA(
          isA<AccountException>().having(
            (e) => e.code,
            'code',
            'bad_credentials',
          ),
        ),
      );
      await acc.recover(code.toLowerCase(), 'parol12345');
      expect(acc.signedIn, isTrue);
      await acc.registerPasskey();
      expect(api.labels, ['Lisany']);
    });

    test('yeni telefon: giriş açarından sonra parolla açılır', () async {
      state.completeLesson(1, 90, earnedXp: 20);
      await acc.signup(password: 'parol12345', username: 'ali');

      SharedPreferences.setMockInitialValues({}); // təzə telefon
      final state2 = AppState(clock: () => DateTime(2026, 12, 8, 12));
      await state2.load();
      final phone2 = AccountService(
        api: api,
        state: state2,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await phone2.init();
      await phone2.signInWithPasskey();
      expect(phone2.needsUnlock, isTrue);
      expect(state2.isDone(1), isFalse);
      await expectLater(
        phone2.unlock('sehv'),
        throwsA(
          isA<AccountException>().having((e) => e.code, 'code', 'bad_password'),
        ),
      );
      await phone2.unlock('parol12345');
      expect(state2.lessonScores, {1: 90});

      // Parol dəyişəndə açar yenidən bağlanır: yeni parol açır, köhnəsi yox.
      await phone2.changePassword('parol12345', 'yeni-parol-1');
      await expectLater(
        unwrapDataKey(api.keyWrap!, 'parol12345'),
        throwsA(isA<VaultException>()),
      );
      final dk = await unwrapDataKey(api.keyWrap!, 'yeni-parol-1');
      expect(await dk.extractBytes(), await acc.keys!.dataKey.extractBytes());

      // Çıxanda açar telefondan silinir.
      await phone2.logout();
      expect(phone2.keys, isNull);
      phone2.dispose();
      state2.dispose();
    });

    test('müəllimə nüsxə müəllimin açarı ilə şifrəli gedir', () async {
      final teacher = await newAccountKeys();
      final pushed = <String>[];
      api.rpcs['lisany_my_classes'] = (_) => {
        'classes': [
          {
            'id': 'c1',
            'name': '7-A',
            'teacher': 't',
            'teacher_key': teacher.publicKeyB64,
          },
        ],
      };
      api.rpcs['lisany_class_push'] = (a) {
        pushed.add(a['p_payload'] as String);
        return {'ok': true};
      };
      await acc.signup(password: 'parol12345');
      state.completeLesson(1, 90);
      state.addMistake(1, 'q1_01', ['بَيْتٌ']);
      await acc.sync();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(pushed, isNotEmpty);
      expect(pushed.last, isNot(contains('q1_01')));
      final view = await openSealed(teacher, pushed.last) as Map;
      expect(view['lessonScores'], {'1': 90});
      expect((view['mistakes'] as List).single['e'], 'q1_01');
      expect((view['days'] as Map).keys, ['2026-12-08']);
      // Dəyişməyibsə təkrar göndərilmir.
      final n = pushed.length;
      await acc.sync();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(pushed.length, n);
    });

    test('backend klienti qurulmasa hesab təklif olunmur', () async {
      final broken = FakeApi()..initFails = StateError('storage');
      final svc = AccountService(
        api: broken,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await svc.init();
      expect(svc.supported, isFalse);
      expect(svc.signedIn, isFalse);
      svc.dispose();
    });

    test('backend yoxdursa söndürülüb', () async {
      final off = AccountService(api: null, state: state);
      await off.init();
      expect(off.supported, isFalse);
      off.dispose();
    });
  });

  group('AccountScreen', () {
    Future<void> fonts(WidgetTester t) async {
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pump(const Duration(milliseconds: 300));
    }

    Finder label(String s) => find.byWidgetPredicate(
      (w) =>
          w is Text &&
          ((w.data?.contains(s) ?? false) ||
              (w.data?.contains(azUpper(s)) ?? false)),
    );

    testWidgets('qeydiyyat → bərpa kodu → giriş açarı', (t) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await t.runAsync(state.load);
      final api = FakeApi();
      accountService = AccountService(
        api: api,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await t.runAsync(accountService.init);

      await t.pumpWidget(
        MaterialApp(theme: buildTheme(), home: const AccountScreen()),
      );
      await fonts(t);
      expect(label('Hesab istəyə bağlıdır'), findsOneWidget);
      expect(label('Giriş açarı ilə daxil ol'), findsOneWidget);

      await t.tap(label('Hesab yarat'));
      await t.pumpAndSettle();
      final fields = find.byType(TextField);
      // 0 — bərpa kodu (yalnız oxunur, parol meneceri üçün "istifadəçi adı")
      final preset = t.widget<TextField>(fields.at(0)).controller!.text;
      expect(looksLikeRecoveryCode(preset), isTrue);
      expect(t.widget<TextField>(fields.at(0)).autofillHints, [
        AutofillHints.newUsername,
      ]);
      expect(t.widget<TextField>(fields.at(2)).autofillHints, [
        AutofillHints.newPassword,
      ]);
      await t.enterText(fields.at(1), 'Ali');
      await t.enterText(fields.at(2), 'parol12345');
      await t.enterText(fields.at(3), 'parol123');
      await t.tap(label('Yarat').last);
      await t.pump();
      expect(label('Parollar eyni deyil'), findsOneWidget);

      await t.enterText(fields.at(3), 'parol12345');
      await t.tap(label('Yarat').last);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pumpAndSettle();
      final code = find.textContaining(RegExp(r'^[0-9A-Z]{4}-'));
      expect(code, findsOneWidget);
      expect((t.widget(code) as Text).data, preset);
      expect(api.email, recoveryEmail(preset));
      expect(api.prof.username, 'ali');

      // Təsdiqsiz bağlanmır.
      await t.tap(label('Hazırdır'));
      await t.pumpAndSettle();
      expect(code, findsOneWidget);
      await t.tap(find.byType(Checkbox));
      await t.pump();
      await t.tap(label('Hazırdır'));
      await t.pumpAndSettle();
      expect(label('Son addım: giriş açarı'), findsOneWidget);

      await t.tap(label('Giriş açarı yarat').last);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pumpAndSettle();
      expect(api.labels, ['@ali']);
      expect(label('@ali'), findsOneWidget);

      accountService.dispose();
      state.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump();
    });

    testWidgets('hesabı sil: dialoq açıqkən ekran çıxış halına keçir', (
      t,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await t.runAsync(state.load);
      final api = FakeApi();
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
      await t.pumpWidget(
        MaterialApp(theme: buildTheme(), home: const AccountScreen()),
      );
      await fonts(t);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pumpAndSettle();
      final del = label('Hesabı sil');
      await t.scrollUntilVisible(
        del,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await t.tap(del);
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, 'parol12345');
      await t.tap(label('Təsdiqlə'));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 50)));
      await t.pumpAndSettle();
      expect(accountService.signedIn, isFalse);
      expect(label('Hesab istəyə bağlıdır'), findsOneWidget);
      expect(find.byType(AlertDialog), findsNothing);
      expect(t.takeException(), isNull);
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 500)));
      await t.pumpAndSettle();

      accountService.dispose();
      state.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });

    testWidgets('giriş açarı yoxdursa xəta yazılır', (t) async {
      SharedPreferences.setMockInitialValues({});
      final state = AppState();
      await t.runAsync(state.load);
      final api = FakeApi()..passkeyFails = 'passkey_none';
      accountService = AccountService(
        api: api,
        state: state,
        keyStore: MemoryKeyStore(),
        kdf: KdfParams.fast,
      );
      await t.runAsync(accountService.init);

      await t.pumpWidget(
        MaterialApp(theme: buildTheme(), home: const AccountScreen()),
      );
      await fonts(t);
      await t.tap(label('Giriş açarı ilə daxil ol'));
      await t.runAsync(() => Future.delayed(const Duration(milliseconds: 20)));
      await t.pumpAndSettle();
      expect(label('Bərpa kodu ilə daxil ol'), findsOneWidget);

      accountService.dispose();
      state.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pump();
    });
  });
}
