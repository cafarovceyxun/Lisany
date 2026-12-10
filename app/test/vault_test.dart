import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/account/vault.dart';

void main() {
  test(
    'məlumat açarı: şifrələ / aç, kontekst və açar fərqlidirsə açılmır',
    () async {
      final k = await newAccountKeys();
      final s = await sealJson(k.dataKey, {'xp': 5}, aad: 'u1');
      expect(s, isNot(contains('xp')));
      expect(await openJson(k.dataKey, s, aad: 'u1'), {'xp': 5});
      // eyni mətn iki dəfə fərqli şifrələnir (təsadüfi nonce)
      expect(await sealJson(k.dataKey, {'xp': 5}, aad: 'u1'), isNot(s));
      await expectLater(
        openJson(k.dataKey, s, aad: 'u2'),
        throwsA(isA<VaultException>()),
      );
      final other = await newAccountKeys();
      await expectLater(
        openJson(other.dataKey, s, aad: 'u1'),
        throwsA(isA<VaultException>()),
      );
      await expectLater(
        openJson(k.dataKey, 'zibil', aad: 'u1'),
        throwsA(isA<VaultException>()),
      );
    },
  );

  test('parolla bağlama: düz parol açır, səhv parol açmır', () async {
    final k = await newAccountKeys();
    final w = await wrapDataKey(k, 'parol12345', params: KdfParams.fast);
    expect(w.toString(), isNot(contains('parol12345')));
    final dk = await unwrapDataKey(w, 'parol12345');
    expect(await dk.extractBytes(), await k.dataKey.extractBytes());
    await expectLater(
      unwrapDataKey(w, 'sehv-parol'),
      throwsA(
        isA<VaultException>().having(
          (e) => e.code,
          'code',
          VaultException.wrongPassword,
        ),
      ),
    );
  });

  test('gizli açar serverdə məlumat açarı ilə şifrəlidir, yeni telefonda bərpa olunur', () async {
    final k = await newAccountKeys();
    final sealed = await sealPrivateKey(k);
    final again = await keysFrom(k.dataKey, sealed);
    expect(again.publicKey, k.publicKey);
  });

  test('möhürlü qutu: yalnız müəllim açır', () async {
    final teacher = await newAccountKeys();
    final stranger = await newAccountKeys();
    final box = await sealFor(teacher.publicKeyB64, {'mistakes': 3});
    expect(await openSealed(teacher, box), {'mistakes': 3});
    await expectLater(
      openSealed(stranger, box),
      throwsA(isA<VaultException>()),
    );
  });

  test('telefonda saxlama: başqa hesabın açarı qaytarılmır', () async {
    final s = MemoryKeyStore();
    final k = await newAccountKeys();
    await storeKeys(s, 'u1', k);
    expect((await loadKeys(s, 'u1'))!.publicKey, k.publicKey);
    expect(await loadKeys(s, 'u2'), isNull);
    await forgetKeys(s);
    expect(await loadKeys(s, 'u1'), isNull);
  });

  test('serverdən gələn KDF parametrləri məhdudlaşdırılır', () async {
    final k = await newAccountKeys();
    final w = await wrapDataKey(k, 'parol12345', params: KdfParams.fast);
    for (final bad in <Map<String, Object?>>[
      {'m': 1 << 20}, // 1 GiB
      {'t': 1000},
      {'p': 16},
      {'m': 0},
      {'t': 0},
      {'p': 0},
      {'m': '64'},
      {'t': null},
    ]) {
      await expectLater(
        unwrapDataKey({...w, ...bad}, 'parol12345'),
        throwsA(
          isA<VaultException>().having(
            (e) => e.code,
            'code',
            VaultException.corrupt,
          ),
        ),
        reason: '$bad',
      );
    }
    // Hədd daxilində (yuxarı sərhəd) qəbul olunur — yalnız yoxlama, Argon2id işlədilmir.
    final edge = KdfParams.fromWrap({'m': 65536, 't': 6, 'p': 4});
    expect(edge.memoryKiB, 65536);
    expect(KdfParams.fromWrap({'m': 19456, 't': 2, 'p': 1}).iterations, 2);
  });

  test('Argon2id standart parametrlərlə ağlabatan vaxtda', () async {
    final k = await newAccountKeys();
    final sw = Stopwatch()..start();
    final w = await wrapDataKey(k, 'parol12345');
    await unwrapDataKey(w, 'parol12345');
    // ignore: avoid_print
    print('argon2id (m=19 MiB, t=2) wrap+unwrap: ${sw.elapsedMilliseconds} ms');
  }, timeout: const Timeout(Duration(minutes: 2)));
}
