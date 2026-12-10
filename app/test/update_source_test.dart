import 'dart:convert';
import 'dart:io';

import 'package:lisany/data/update/update_models.dart';
import 'package:lisany/data/update/update_source.dart';
import 'package:flutter_test/flutter_test.dart';

// Ayrı fayl: TestWidgetsFlutterBinding bütün HttpClient sorğularını 400 ilə qaytarır,
// burada isə yerli HttpServer-ə real sorğu lazımdır — binding işə salınmır.

const _sha = 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa';

void main() {
  group('SupabaseUpdateSource', () {
    test('yalnız https (loopback istisna)', () {
      expect(SupabaseUpdateSource.create('', 'k'), isNull);
      expect(SupabaseUpdateSource.create('http://example.com', 'k'), isNull);
      expect(SupabaseUpdateSource.create('https://example.com', ''), isNull);
      expect(
        SupabaseUpdateSource.create('https://example.com', 'k'),
        isNotNull,
      );
      expect(
        SupabaseUpdateSource.create('http://127.0.0.1:8787', 'k'),
        isNotNull,
      );
    });

    test('REST oxunuşu və Range ilə davam edən endirmə', () async {
      final apk = List<int>.generate(5000, (i) => i % 251);
      final ranges = <String?>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) async {
        final res = req.response;
        expect(req.headers.value('apikey'), 'key');
        final path = req.uri.path;
        if (path == '/rest/v1/lisany_releases') {
          expect(req.uri.queryParameters['status'], 'eq.published');
          expect(req.uri.queryParameters['platform'], 'eq.android_apk');
          expect(req.uri.queryParameters['min_sdk'], 'lte.34');
          res.write(
            jsonEncode([
              {
                'version_code': 6,
                'version_name': '1.0.6',
                'apk_path': 'android/lisany-6.apk',
                'apk_size': apk.length,
                'apk_sha256': _sha.toUpperCase(),
                'min_sdk': 24,
                'release_notes': ['Bir', ''],
                'rollout_percent': 50,
                'published_at': '2026-12-08T10:00:00Z',
              },
            ]),
          );
        } else if (path == '/rest/v1/lisany_update_policy') {
          res.write(
            jsonEncode([
              {'min_supported_version_code': 2, 'message': ' '},
            ]),
          );
        } else if (path ==
            '/storage/v1/object/public/lisany-apk/android/lisany-6.apk') {
          final range = req.headers.value(HttpHeaders.rangeHeader);
          ranges.add(range);
          final start = range == null
              ? 0
              : int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
          res.statusCode = range == null ? 200 : 206;
          res.add(apk.sublist(start));
        } else {
          res.statusCode = 404;
        }
        await res.close();
      });

      final src = SupabaseUpdateSource.create(
        'http://127.0.0.1:${server.port}',
        'key',
      )!;
      final s = await src.fetch(sdkInt: 34, channel: UpdateChannel.apk);
      expect(s.releases.single.sha256, _sha);
      expect(s.releases.single.notes, ['Bir']);
      expect(s.releases.single.rolloutPercent, 50);
      expect(s.policy.minSupportedVersionCode, 2);
      expect(s.policy.message, isNull);

      final dir = await Directory.systemTemp.createTemp('dl');
      final dest = File('${dir.path}/lisany-6.apk');
      File('${dest.path}.part').writeAsBytesSync(apk.sublist(0, 1200));
      var last = 0;
      await src.download(
        s.releases.single,
        dest,
        onProgress: (got, _) => last = got,
        cancel: CancelToken(),
      );
      expect(ranges, ['bytes=1200-']);
      expect(last, apk.length);
      expect(dest.readAsBytesSync(), apk);
      expect(File('${dest.path}.part').existsSync(), isFalse);
      await server.close(force: true);
      await dir.delete(recursive: true);
    });

    test(
      'App Store kanalı: ios sətirləri, minSdk filtri yox, store_url',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((req) async {
          final res = req.response;
          final q = req.uri.queryParameters;
          expect(q['platform'], 'eq.ios');
          if (req.uri.path == '/rest/v1/lisany_releases') {
            expect(q.containsKey('min_sdk'), isFalse);
            res.write(
              jsonEncode([
                {
                  'version_code': 7,
                  'version_name': '1.1.0',
                  'apk_path': null,
                  'apk_size': null,
                  'apk_sha256': null,
                  'min_sdk': 24,
                  'release_notes': [],
                  'rollout_percent': 100,
                  'published_at': null,
                },
              ]),
            );
          } else {
            expect(q['select'], contains('store_url'));
            res.write(
              jsonEncode([
                {
                  'min_supported_version_code': 0,
                  'message': null,
                  'store_url': 'https://apps.apple.com/app/id1',
                },
              ]),
            );
          }
          await res.close();
        });
        final src = SupabaseUpdateSource.create(
          'http://127.0.0.1:${server.port}',
          'key',
        )!;
        final s = await src.fetch(sdkInt: 0, channel: UpdateChannel.appStore);
        expect(s.releases.single.versionCode, 7);
        expect(s.releases.single.size, 0);
        expect(s.policy.storeUrl, 'https://apps.apple.com/app/id1');
        await server.close(force: true);
      },
    );

    test(
      'server ölçüdən çox göndərəndə endirmə dayanır, .part silinir',
      () async {
        // 1000 baytlıq buraxılış, server isə dayanmadan 64 KB-lıq parçalar göndərir.
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        server.listen((req) async {
          final res = req.response;
          try {
            for (var i = 0; i < 200; i++) {
              res.add(List<int>.filled(65536, 7));
              await res.flush();
            }
            await res.close();
          } catch (_) {
            // müştəri bağlantını kəsdi — gözlənilən
          }
        });
        final src = SupabaseUpdateSource.create(
          'http://127.0.0.1:${server.port}',
          'key',
        )!;
        final dir = await Directory.systemTemp.createTemp('dl');
        final dest = File('${dir.path}/lisany-9.apk');
        var maxSeen = 0;
        await expectLater(
          src.download(
            const ReleaseInfo(
              versionCode: 9,
              versionName: '1.0.9',
              apkPath: 'android/lisany-9.apk',
              size: 1000,
              sha256: _sha,
            ),
            dest,
            onProgress: (got, _) => maxSeen = got,
            cancel: CancelToken(),
          ),
          throwsA(
            isA<UpdateException>().having(
              (e) => e.kind,
              'kind',
              UpdateError.corrupt,
            ),
          ),
        );
        expect(maxSeen, lessThanOrEqualTo(1000));
        expect(File('${dest.path}.part').existsSync(), isFalse);
        expect(dest.existsSync(), isFalse);
        await server.close(force: true);
        await dir.delete(recursive: true);
      },
    );

    test('server xətası UpdateException(server) verir', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((req) {
        req.response.statusCode = 500;
        req.response.close();
      });
      final src = SupabaseUpdateSource.create(
        'http://127.0.0.1:${server.port}',
        'key',
      )!;
      await expectLater(
        src.fetch(sdkInt: 34, channel: UpdateChannel.apk),
        throwsA(
          isA<UpdateException>().having(
            (e) => e.kind,
            'kind',
            UpdateError.server,
          ),
        ),
      );
      await server.close(force: true);
    });
  });
}
