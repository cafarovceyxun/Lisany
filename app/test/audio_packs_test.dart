import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lisany/data/audio_packs/audio_packs.dart';
import 'package:lisany/data/audio_packs/pack_plan.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Ayrı fayl və `testWidgets` yox: TestWidgetsFlutterBinding bütün HttpClient sorğularını 400 ilə
// qaytarır, burada isə yerli HttpServer-ə real sorğu lazımdır (update_source_test.dart kimi).

String _sha(List<int> b) => sha256.convert(b).toString();

const _a = 'tts/0a0a0a0a.m4a';
const _b = 'tts/0b0b0b0b.m4a';
const _w = 'wbw/001_001_001.mp3';

String _manifest(Map<String, List<int>> files, {String? badSha}) => jsonEncode({
  'format': 1,
  'packs': [
    {
      'id': 'b2',
      'book': 2,
      'files': [
        for (final e in files.entries)
          [
            e.key,
            e.value.length,
            e.key == badSha ? _sha([9]) : _sha(e.value),
          ],
      ],
    },
  ],
});

/// Sınaq serveri: manifest + fayllar; [fail] içindəki yollar 500 verir, [hits] sorğuları sayır.
class _Server {
  late HttpServer http;
  Map<String, List<int>> files = {};
  String? badSha;
  final fail = <String>{};
  final hits = <String, int>{};
  Uri get base => Uri.parse('http://127.0.0.1:${http.port}/audio/');

  Future<void> start() async {
    http = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    http.listen((req) async {
      final path = req.uri.path.replaceFirst('/audio/', '');
      hits[path] = (hits[path] ?? 0) + 1;
      final res = req.response;
      if (path == 'manifest.json') {
        res.write(_manifest(files, badSha: badSha));
      } else if (fail.contains(path)) {
        res.statusCode = 500;
      } else if (files[path] case final bytes?) {
        res.add(bytes);
      } else {
        // Caddy olmayan faylda saytın səhifəsini 200 ilə verir.
        res.write('<html>sayt</html>');
      }
      await res.close();
    });
  }
}

void main() {
  late Directory tmp;
  late _Server server;

  AudioPacks make() =>
      AudioPacks(base: server.base, root: () async => tmp, workers: 2);

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tmp = await Directory.systemTemp.createTemp('audio_packs_test');
    server = _Server();
    await server.start();
    server.files = {
      _a: List.generate(3000, (i) => i % 251),
      _b: List.generate(2000, (i) => (i * 7) % 251),
      _w: List.generate(1000, (i) => (i * 3) % 251),
    };
  });

  tearDown(() async {
    await server.http.close(force: true);
    await tmp.delete(recursive: true);
  });

  group('manifest', () {
    String m(List files) => jsonEncode({
      'format': 1,
      'packs': [
        {'id': 'b2', 'book': 2, 'files': files},
      ],
    });
    final sha = 'a' * 64;

    test('düzgün manifest oxunur, ölçü və kitablar hesablanır', () {
      final x = AudioPackManifest.parse(
        m([
          [_a, 100, sha],
          [_w, 50, sha],
        ]),
      );
      expect(x.files.length, 2);
      expect(x.bytes, 150);
      expect(x.books, [2]);
    });

    test('şübhəli manifest rədd olunur', () {
      void bad(String body) => expect(
        () => AudioPackManifest.parse(body),
        throwsA(isA<FormatException>()),
        reason: body,
      );
      bad('<html>sayt</html>');
      bad(jsonEncode({'format': 2, 'packs': []}));
      // Sənədlər qovluğundan çıxmaq, mütləq yol, fərqli fayl növü.
      bad(
        m([
          ['../x.m4a', 10, sha],
        ]),
      );
      bad(
        m([
          ['tts/../../x.m4a', 10, sha],
        ]),
      );
      bad(
        m([
          ['/etc/passwd', 10, sha],
        ]),
      );
      bad(
        m([
          ['tts/ab.m4a', 10, sha],
        ]),
      );
      bad(
        m([
          ['tts/0a0a0a0a.exe', 10, sha],
        ]),
      );
      // Təkrar, sıfır/böyük ölçü, səhv sha.
      bad(
        m([
          [_a, 10, sha],
          [_a, 10, sha],
        ]),
      );
      bad(
        m([
          [_a, 0, sha],
        ]),
      );
      bad(
        m([
          [_a, 999999999, sha],
        ]),
      );
      bad(
        m([
          [_a, 10, 'xyz'],
        ]),
      );
      bad(
        m([
          [_a, 10],
        ]),
      );
    });

    test('paket yolu nümunəsi app-ın öz fayl adları ilə uyğundur', () {
      expect(
        packPathPattern.hasMatch(packRelative(ayahAudioPath(31, 11))!),
        isTrue,
      );
      expect(
        packPathPattern.hasMatch(packRelative(wordAudioPath(2, 255, 3))!),
        isTrue,
      );
      expect(packRelative('assets/vocab/x.jpg'), isNull);
    });
  });

  test('backend-siz build: dəstəklənmir, heç nə göstərilmir', () async {
    final p = AudioPacks(base: null, root: () async => tmp);
    expect(p.supported, isFalse);
    expect(await p.refresh(), isNull);
    await p.download(); // səssiz heç nə
    expect(p.downloading, isFalse);
    expect(p.has('assets/audio/$_a'), isFalse);
  });

  test('endirmə: fayllar yoxlanır, sənədlər qovluğuna düşür, yenidən açılışda qalır', () async {
    final p = make();
    await p.init();
    expect(p.complete, isFalse);
    await p.refresh();
    expect(p.missingBytes, 6000);
    await p.download();
    expect(p.error, isNull);
    expect(p.complete, isTrue);
    expect(p.progress, 1);
    final asset = 'assets/audio/$_a';
    expect(p.has(asset), isTrue);
    expect(File(p.localPath(asset)!).readAsBytesSync(), server.files[_a]);
    expect(p.localPath(asset), startsWith(tmp.path));
    expect(p.has('assets/audio/tts/ffffffff.m4a'), isFalse);
    expect(
      tmp.listSync(recursive: true).where((e) => e.path.endsWith('.part')),
      isEmpty,
    );

    // Yeni nüsxə (app yenidən açıldı) manifestsiz də yüklənmişi tanıyır.
    final q = make();
    await q.init();
    expect(q.has(asset), isTrue);
    expect(q.complete, isTrue);
    expect(q.installedBytes, 6000);
  });

  test(
    'kəsilmə: qalan fayllardan davam edir, yüklənmiş təkrar endirilmir',
    () async {
      server.fail.add(_b);
      final p = make();
      await p.init();
      await p.download();
      expect(p.error, isNotNull);
      expect(p.complete, isFalse);
      expect(p.has('assets/audio/$_a'), isTrue);
      expect(p.has('assets/audio/$_b'), isFalse);
      expect(File('${tmp.path}/audio_packs/$_b').existsSync(), isFalse);
      expect(File('${tmp.path}/audio_packs/$_b.part').existsSync(), isFalse);

      // Yarımçıq vəziyyətdə app bağlanıb açıldı, internet qayıtdı.
      server.fail.clear();
      final hitsA = server.hits[_a];
      final q = make();
      await q.init();
      expect(q.has('assets/audio/$_a'), isTrue);
      await q.download();
      expect(q.error, isNull);
      expect(q.complete, isTrue);
      expect(
        server.hits[_a],
        hitsA,
        reason: 'yüklənmiş fayl təkrar endirilməməlidir',
      );
    },
  );

  test(
    'səhv sha256 və ya saytın səhifəsi: fayl qəbul olunmur, təmizlənir',
    () async {
      server.files[_a] = utf8.encode(
        '<html>sayt</html>',
      ); // ölçü manifestdən fərqli
      server.badSha = _b; // manifest başqa sha deyir
      final p = make();
      await p.init();
      await p.download();
      expect(p.error, isNotNull);
      expect(p.has('assets/audio/$_b'), isFalse);
      expect(File('${tmp.path}/audio_packs/$_b').existsSync(), isFalse);
      expect(
        Directory('${tmp.path}/audio_packs')
            .listSync(recursive: true)
            .where((e) => e.path.endsWith('.part')),
        isEmpty,
      );
      expect(p.complete, isFalse);
    },
  );

  test('init yarımçıq .part faylını silir', () async {
    final dir = Directory('${tmp.path}/audio_packs/tts')
      ..createSync(recursive: true);
    File('${dir.path}/0a0a0a0a.m4a.part').writeAsBytesSync([1, 2, 3]);
    final p = make();
    await p.init();
    expect(dir.listSync(), isEmpty);
  });

  test('state faylı qalıb, fayl itibsə o sayılmır', () async {
    final p = make();
    await p.init();
    await p.download();
    File('${tmp.path}/audio_packs/$_w').deleteSync();
    final q = make();
    await q.init();
    expect(q.has('assets/audio/$_w'), isFalse);
    expect(q.has('assets/audio/$_a'), isTrue);
    await q.download(); // yalnız itənini təkrar çəkir
    expect(q.complete, isTrue);
    expect(server.hits[_a], 1);
    expect(server.hits[_w], 2);
  });

  test('server səsi yeniləyəndə yalnız o fayl yenidən endirilir', () async {
    final p = make();
    await p.init();
    await p.download();
    server.files[_b] = List.generate(2500, (i) => (i * 11) % 251);
    await p.refresh(force: true);
    expect(p.complete, isFalse);
    expect(p.missingBytes, 2500);
    await p.download();
    expect(p.complete, isTrue);
    expect(
      File(p.localPath('assets/audio/$_b')!).readAsBytesSync(),
      server.files[_b],
    );
    expect(server.hits[_a], 1);
  });

  test('manifestdə artıq olmayan fayl silinir', () async {
    final p = make();
    await p.init();
    await p.download();
    server.files.remove(_w);
    await p.download();
    expect(p.has('assets/audio/$_w'), isFalse);
    expect(File('${tmp.path}/audio_packs/$_w').existsSync(), isFalse);
    expect(p.complete, isTrue);
  });

  test('server cavab vermirsə: xəta, heç nə silinmir', () async {
    final p = make();
    await p.init();
    await p.download();
    final base = server.base;
    await server.http.close(force: true);
    // Yüklənmiş hər şey varkən server olmasa da xəta yoxdur; fayl itibsə — xəta, qalanlar yerində.
    await p.download();
    expect(p.error, isNull);
    File('${tmp.path}/audio_packs/$_w').deleteSync();
    final q = AudioPacks(base: base, root: () async => tmp, workers: 2);
    await q.init();
    await q.refresh(force: true);
    await q.download();
    expect(q.error, isNotNull);
    expect(q.has('assets/audio/$_a'), isTrue);
    expect(q.has('assets/audio/$_w'), isFalse);
  });

  test(
    '«indi yox» saxlanılır; silmə faylları və siyahını təmizləyir',
    () async {
      final p = make();
      await p.init();
      expect(p.dismissed, isFalse);
      await p.dismissOffer();
      final q = make();
      await q.init();
      expect(q.dismissed, isTrue);
      await q.download();
      expect(q.hasAny, isTrue);
      await q.remove();
      expect(q.hasAny, isFalse);
      expect(File('${tmp.path}/audio_packs/$_a').existsSync(), isFalse);
      final r = make();
      await r.init();
      expect(r.hasAny, isFalse);
    },
  );
}
