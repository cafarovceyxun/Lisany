import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'update_models.dart';

/// Backend ünvanı build zamanı verilir (tool/release_android.sh):
///   `--dart-define=UPDATE_API_URL=https://<ayrı domen>`
///   `--dart-define=UPDATE_API_KEY=<publishable/anon açar>` — public-dir, APK-nın içindədir.
/// Boşdursa yeniləmə sistemi tamamilə söndürülür və UI onu təklif etmir.
const updateApiUrl = String.fromEnvironment('UPDATE_API_URL');
const updateApiKey = String.fromEnvironment('UPDATE_API_KEY');

const apkBucket = 'lisany-apk';

/// Backend kök ünvanı (`/` ilə bitir). Boş/etibarsızdırsa null. HTTPS məcburidir; yalnız loopback
/// ünvanında (adb reverse ilə yerli sınaq) http-yə icazə var. Hesab sistemi də bunu işlədir.
Uri? backendBaseUri(String url) {
  if (url.isEmpty) return null;
  final u = Uri.tryParse(url.endsWith('/') ? url : '$url/');
  if (u == null || u.host.isEmpty) return null;
  final loopback = u.host == 'localhost' || u.host == '127.0.0.1';
  if (u.scheme != 'https' && !(u.scheme == 'http' && loopback)) return null;
  return u;
}

class UpdateException implements Exception {
  final UpdateError kind;
  final String? detail;
  const UpdateException(this.kind, [this.detail]);
  @override
  String toString() => 'UpdateException($kind, $detail)';
}

enum UpdateError {
  network,
  server,
  incomplete,
  corrupt,
  wrongPackage,
  wrongSigner,
  storage,
  installFailed,
}

/// Endirmə zamanı dayandırma bayrağı.
class CancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() => _cancelled = true;
}

/// Serverlə əlaqə — testdə saxtası qoyulur.
abstract class UpdateSource {
  Future<UpdateSnapshot> fetch({
    required int sdkInt,
    required UpdateChannel channel,
  });

  /// [dest]-ə endirir; yarımçıq `.part` qalıbsa Range ilə davam edir.
  Future<void> download(
    ReleaseInfo release,
    File dest, {
    required void Function(int received, int total) onProgress,
    required CancelToken cancel,
  });
}

/// Supabase REST + Storage (public bucket).
class SupabaseUpdateSource implements UpdateSource {
  final Uri base;
  final String apiKey;
  final HttpClient _http;

  SupabaseUpdateSource._(this.base, this.apiKey, this._http);

  /// URL boş və ya etibarsızdırsa null. HTTPS məcburidir; yalnız loopback ünvanında
  /// (adb reverse ilə yerli sınaq) http-yə icazə var.
  static SupabaseUpdateSource? create(
    String url,
    String key, {
    HttpClient? client,
  }) {
    if (key.isEmpty) return null;
    final u = backendBaseUri(url);
    if (u == null) return null;
    final http =
        client ??
        (HttpClient()
          ..connectionTimeout = const Duration(seconds: 15)
          ..idleTimeout = const Duration(seconds: 15));
    return SupabaseUpdateSource._(u, key, http);
  }

  Uri apkUrl(String path) =>
      base.resolve('storage/v1/object/public/$apkBucket/$path');

  @override
  Future<UpdateSnapshot> fetch({
    required int sdkInt,
    required UpdateChannel channel,
  }) async {
    final platform = channel.platform;
    // Mağaza build-ində minSdk-ni mağaza yoxlayır (iOS-da sdkInt yoxdur).
    final sdk = channel.isStore ? '' : '&min_sdk=lte.$sdkInt';
    // Son 10 dərc olunmuş build: ən yenisi rollout-da bu cihaza çatmayıbsa əvvəlkini seçmək üçün.
    final releases = await _getJson(
      base.resolve(
        'rest/v1/lisany_releases'
        '?select=version_code,version_name,apk_path,apk_size,apk_sha256,'
        'min_sdk,release_notes,rollout_percent,published_at'
        '&platform=eq.$platform&status=eq.published$sdk'
        '&order=version_code.desc&limit=10',
      ),
    );
    final policy = await _getJson(
      base.resolve(
        'rest/v1/lisany_update_policy'
        '?select=min_supported_version_code,message,store_url'
        '&platform=eq.$platform',
      ),
    );
    try {
      return UpdateSnapshot(
        [
          for (final r in releases as List)
            ReleaseInfo.fromJson((r as Map).cast<String, dynamic>()),
        ],
        (policy as List).isEmpty
            ? const UpdatePolicy()
            : UpdatePolicy.fromJson(
                (policy.first as Map).cast<String, dynamic>(),
              ),
      );
    } catch (e) {
      throw UpdateException(UpdateError.server, 'bad payload: $e');
    }
  }

  Future<Object?> _getJson(Uri url) async {
    try {
      final req = await _http.getUrl(url);
      req.headers
        ..set('apikey', apiKey)
        ..set(HttpHeaders.authorizationHeader, 'Bearer $apiKey')
        ..set(HttpHeaders.acceptHeader, 'application/json')
        ..set(HttpHeaders.cacheControlHeader, 'no-cache');
      final res = await req.close().timeout(const Duration(seconds: 20));
      final body = await res
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw UpdateException(UpdateError.server, 'HTTP ${res.statusCode}');
      }
      return jsonDecode(body);
    } on UpdateException {
      rethrow;
    } on FormatException catch (e) {
      throw UpdateException(UpdateError.server, e.message);
    } catch (e) {
      throw UpdateException(UpdateError.network, '$e');
    }
  }

  @override
  Future<void> download(
    ReleaseInfo release,
    File dest, {
    required void Function(int received, int total) onProgress,
    required CancelToken cancel,
  }) async {
    final part = File('${dest.path}.part');
    // Qısa kəsilmələrə dözsün: hər cəhd qaldığı yerdən davam edir.
    const attempts = 4;
    for (var i = 1; ; i++) {
      try {
        await _downloadOnce(release, part, onProgress, cancel);
        break;
      } on UpdateException catch (e) {
        if (cancel.isCancelled ||
            e.kind != UpdateError.network ||
            i >= attempts) {
          rethrow;
        }
        await Future<void>.delayed(Duration(seconds: 2 * i));
      }
    }
    if (await dest.exists()) await dest.delete();
    await part.rename(dest.path);
  }

  Future<void> _downloadOnce(
    ReleaseInfo release,
    File part,
    void Function(int, int) onProgress,
    CancelToken cancel,
  ) async {
    final total = release.size;
    var start = await part.exists() ? await part.length() : 0;
    if (start > total) {
      await part.delete();
      start = 0;
    }
    if (start == total) return;

    HttpClientResponse res;
    try {
      final req = await _http.getUrl(apkUrl(release.apkPath));
      req.headers.set('apikey', apiKey);
      if (start > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$start-');
      res = await req.close().timeout(const Duration(seconds: 30));
    } catch (e) {
      throw UpdateException(UpdateError.network, '$e');
    }

    final FileMode mode;
    if (res.statusCode == 206 && start > 0) {
      mode = FileMode.append;
    } else if (res.statusCode == 200) {
      start = 0; // server Range-i dəstəkləmədi — əvvəldən
      mode = FileMode.write;
    } else {
      await res.drain<void>().catchError((_) {});
      if (res.statusCode == 416) {
        await part.delete();
        throw const UpdateException(UpdateError.network, 'range reset');
      }
      throw UpdateException(UpdateError.server, 'HTTP ${res.statusCode}');
    }

    var received = start;
    // Server buraxılışdakı ölçüdən çox göndərirsə (səhv fayl, sonsuz axın) diski doldurmayaq:
    // həddi keçən kimi dayan, yarımçıq faylı sil. SHA yoxlaması bunu yalnız axın bitəndən sonra tutardı.
    var overflow = false;
    final IOSink sink;
    try {
      sink = part.openWrite(mode: mode);
    } catch (e) {
      throw UpdateException(UpdateError.storage, '$e');
    }
    try {
      await for (final chunk in res.timeout(const Duration(seconds: 30))) {
        if (cancel.isCancelled) break;
        if (received + chunk.length > total) {
          overflow = true;
          break;
        }
        sink.add(chunk);
        received += chunk.length;
        onProgress(received, total);
      }
      await sink.flush();
    } on FileSystemException catch (e) {
      throw UpdateException(UpdateError.storage, e.message);
    } catch (e) {
      throw UpdateException(UpdateError.network, '$e');
    } finally {
      await sink.close().catchError((_) {});
    }
    if (overflow) {
      await part.delete().catchError((_) => part);
      throw UpdateException(UpdateError.corrupt, 'more than $total bytes');
    }
    if (cancel.isCancelled) {
      throw const UpdateException(UpdateError.network, 'cancelled');
    }
    if (received != total) {
      throw UpdateException(UpdateError.network, 'got $received of $total');
    }
  }
}
