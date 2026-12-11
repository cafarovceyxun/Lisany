import 'dart:async';
import 'dart:collection' show Queue;
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show Digest, sha256;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../update/update_source.dart' show backendBaseUri, updateApiUrl;
import 'pack_plan.dart';

/// Kitab 2–4 səs paketləri (2026-12-11): app-ın içində yalnız Kitab 1 səsi var, qalanı Lisany
/// serverindən (`<backend>/audio/`) endirilir. Paket `tool/build_audio_packs.dart build` ilə qurulur,
/// serverdə yeri: `backend/oracle/audio-packs.md`.
///
/// Fayl-fayl endirilir (zip yox): hər faylın sha256-sı manifestdədir, yarımçıq fayl `.part`-dır və
/// yalnız yoxlamadan keçəndə əsl adına köçür. Kəsilən endirmə növbəti dəfə qalan fayllardan davam edir,
/// server faylı dəyişəndə (səs yenilənəndə) yalnız o fayl yenidən endirilir.
///
/// Ünvan: `--dart-define=AUDIO_PACKS_URL=…` (yerli sınaq üçün), yoxdursa `UPDATE_API_URL` + `audio/`.
/// İkisi də boşdursa [AudioPacks.supported] false-dur və UI paket təklif etmir.
const audioPacksUrl = String.fromEnvironment('AUDIO_PACKS_URL');

Uri? audioPacksBase() {
  if (audioPacksUrl.isNotEmpty) return backendBaseUri(audioPacksUrl);
  return backendBaseUri(updateApiUrl)?.resolve('audio/');
}

/// Manifestdəki bir fayl.
class PackFile {
  final String path;
  final int bytes;
  final String sha256;
  final int book;
  const PackFile(this.path, this.bytes, this.sha256, this.book);
}

class AudioPackManifest {
  final List<PackFile> files;
  const AudioPackManifest(this.files);

  static const maxBody = 4 << 20;
  static const _maxFile = 20 << 20;
  static const _maxTotal = 1 << 30;

  int get bytes => files.fold(0, (s, f) => s + f.bytes);
  List<int> get books => {for (final f in files) f.book}.toList()..sort();

  /// Serverin manifestini yoxlayıb oxuyur; şübhəli hər şeyi rədd edir ([FormatException]).
  /// Format: `{"format": 1, "packs": [{"id": "b2", "book": 2, "files": [[yol, bayt, sha256], …]}]}`.
  static AudioPackManifest parse(String body) {
    final j = jsonDecode(body);
    if (j is! Map || j['format'] != 1 || j['packs'] is! List) {
      throw const FormatException('manifest formatı');
    }
    final files = <PackFile>[];
    final seen = <String>{};
    var total = 0;
    for (final p in j['packs'] as List) {
      if (p is! Map || p['book'] is! int || p['files'] is! List) {
        throw const FormatException('paket');
      }
      for (final f in p['files'] as List) {
        if (f is! List || f.length != 3) throw const FormatException('fayl');
        final [path, bytes, sha] = f;
        if (path is! String ||
            !packPathPattern.hasMatch(path) ||
            !seen.add(path) ||
            bytes is! int ||
            bytes <= 0 ||
            bytes > _maxFile ||
            sha is! String ||
            !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha)) {
          throw FormatException('fayl: $path');
        }
        total += bytes;
        files.add(PackFile(path, bytes, sha, p['book'] as int));
      }
    }
    if (total > _maxTotal) throw const FormatException('ölçü');
    return AudioPackManifest(files);
  }
}

class AudioPacks extends ChangeNotifier {
  AudioPacks({
    Uri? base,
    Future<Directory> Function()? root,
    @visibleForTesting this.workers = 4,
  }) : base = base ?? audioPacksBase(),
       _root = root ?? getApplicationSupportDirectory;

  /// Server qovluğu (`…/audio/`); null — backend-siz build, paket yoxdur.
  final Uri? base;
  final Future<Directory> Function() _root;
  final int workers;

  static const _dirName = 'audio_packs';
  static const _stateFile = 'installed.json';
  static const _dismissedKey = 'audioPacksOfferDismissed';

  bool get supported => base != null;

  Directory? _dir;

  /// Yoxlanmış fayllar: paket yolu → (sha256, bayt).
  final Map<String, (String, int)> _installed = {};
  bool _complete = false;

  AudioPackManifest? _manifest;
  DateTime? _checkedAt;
  Future<AudioPackManifest?>? _checking;

  bool _downloading = false;
  _Cancel? _cancel;
  int _received = 0, _total = 0;
  String? _error;
  bool _dismissed = false;

  /// Son yoxlamada alınan manifest (hələ yoxlanmayıbsa və ya server cavab vermədisə null).
  AudioPackManifest? get manifest => _manifest;
  bool get downloading => _downloading;
  String? get error => _error;
  int get received => _received;
  int get total => _total;
  double? get progress => _total == 0 ? null : _received / _total;
  bool get dismissed => _dismissed;
  bool get hasAny => _installed.isNotEmpty;
  int get installedBytes => _installed.values.fold(0, (s, e) => s + e.$2);

  /// Bütün paket yüklənib. Manifest məlumdursa onunla müqayisə edilir, deyilsə son endirmənin nəticəsi.
  bool get complete => switch (_manifest) {
    final m? => _missing(m).isEmpty,
    null => _complete && _installed.isNotEmpty,
  };

  /// Hələ endirilməli olan baytlar (manifest məlum deyilsə null).
  int? get missingBytes => switch (_manifest) {
    final m? => _missing(m).fold<int>(0, (s, f) => s + f.bytes),
    null => null,
  };

  List<PackFile> _missing(AudioPackManifest m) => [
    for (final f in m.files)
      if (_installed[f.path]?.$1 != f.sha256) f,
  ];

  /// Bu səs (asset yolu ilə, məs. `ttsAsset(...)`) endirilib yoxlanıbmı?
  bool has(String asset) {
    final rel = packRelative(asset);
    return rel != null && _installed.containsKey(rel);
  }

  /// Endirilmiş faylın tam yolu, yoxdursa null.
  String? localPath(String asset) {
    final rel = packRelative(asset);
    final d = _dir;
    if (rel == null || d == null || !_installed.containsKey(rel)) return null;
    return '${d.path}/$rel';
  }

  /// Açılışda: yüklənmiş faylların siyahısını oxuyur, yarımçıq `.part` fayllarını silir.
  Future<void> init() async {
    try {
      final d = _dir = Directory('${(await _root()).path}/$_dirName');
      await d.create(recursive: true);
      await _excludeFromBackup(d);
      final present = <String>{};
      await for (final e in d.list(recursive: true)) {
        if (e is! File) continue;
        final rel = e.path.substring(d.path.length + 1);
        if (rel.endsWith('.part')) {
          await e.delete().catchError((_) => e);
        } else {
          present.add(rel);
        }
      }
      _installed.clear();
      final state = File('${d.path}/$_stateFile');
      if (await state.exists()) {
        final j = jsonDecode(await state.readAsString());
        if (j is Map && j['files'] is Map) {
          for (final MapEntry(:key, :value) in (j['files'] as Map).entries) {
            if (key is! String ||
                !present.contains(key) ||
                !packPathPattern.hasMatch(key)) {
              continue;
            }
            if (value case [final String sha, final int bytes]) {
              _installed[key] = (sha, bytes);
            }
          }
          _complete = j['complete'] == true;
        }
      }
    } catch (e) {
      debugPrint('audio packs init: $e');
    }
    try {
      _dismissed =
          (await SharedPreferences.getInstance()).getBool(_dismissedKey) ??
          false;
    } catch (e) {
      debugPrint('audio packs prefs: $e');
    }
    notifyListeners();
  }

  /// iOS sənəd/Application Support qovluğunu iCloud ehtiyatına qatır — serverdən yenidən endirilə
  /// bilən 90 MB ora düşməməlidir (App Store qaydası). Android-də `allowBackup=false`-dur.
  static Future<void> _excludeFromBackup(Directory d) async {
    if (kIsWeb || !Platform.isIOS) return;
    try {
      await const MethodChannel('com.cafarovceyxun.lisany/updater')
          .invokeMethod<bool>('excludeFromBackup', {'path': d.path});
    } catch (e) {
      debugPrint('audio packs backup flag: $e');
    }
  }

  /// «İndi yox» — Kitab 1-in sonundakı təklif bir daha çıxmır; ayarlarda və Kitab 2–4
  /// dərslərində sakit sətir qalır.
  Future<void> dismissOffer() async {
    _dismissed = true;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setBool(_dismissedKey, true);
    } catch (e) {
      debugPrint('audio packs prefs: $e');
    }
  }

  /// Manifesti (ölçünü) serverdən alır; bir saatda bir dəfədən çox getmir. Uğursuzluq səssizdir —
  /// manifest null qalır və UI təklif göstərmir.
  Future<AudioPackManifest?> refresh({bool force = false}) {
    if (!supported) return Future.value();
    final fresh =
        _checkedAt != null &&
        DateTime.now().difference(_checkedAt!) < const Duration(hours: 1);
    if (!force && fresh) return Future.value(_manifest);
    return _checking ??= _fetchManifest().whenComplete(() => _checking = null);
  }

  Future<AudioPackManifest?> _fetchManifest() async {
    final client = _client();
    try {
      final req = await client.getUrl(base!.resolve('manifest.json'));
      final res = await req.close().timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        await res.drain<void>().catchError((_) {});
        throw HttpException('manifest ${res.statusCode}');
      }
      final bytes = <int>[];
      await for (final c in res.timeout(const Duration(seconds: 20))) {
        bytes.addAll(c);
        if (bytes.length > AudioPackManifest.maxBody) {
          throw const FormatException('manifest çox böyükdür');
        }
      }
      _manifest = AudioPackManifest.parse(utf8.decode(bytes));
      _checkedAt = DateTime.now();
      notifyListeners();
      return _manifest;
    } catch (e) {
      // Caddy olmayan faylda saytın index.html-ini 200 ilə qaytarır — JSON xətası da buraya düşür.
      debugPrint('audio packs manifest: $e');
      return _manifest;
    } finally {
      client.close(force: true);
    }
  }

  static HttpClient _client() => HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..idleTimeout = const Duration(seconds: 15)
    ..userAgent = 'Lisany';

  /// Çatışmayan və dəyişmiş faylları endirir. Təkrar çağırış (məs. xətadan sonra) qalan yerdən davam edir.
  Future<void> download() async {
    if (_downloading || !supported) return;
    final d = _dir;
    if (d == null) return;
    _downloading = true;
    _error = null;
    _received = _total = 0;
    final cancel = _cancel = _Cancel();
    notifyListeners();
    final client = _client();
    var lastSave = DateTime.now();
    try {
      final m = await refresh(force: true);
      if (m == null || _checkedAt == null) {
        throw const _PackError('Serverə qoşulmaq alınmadı. İnterneti yoxla.');
      }
      await _dropObsolete(d, m);
      final todo = Queue.of(_missing(m));
      _total = todo.fold(0, (s, f) => s + f.bytes);
      _complete = false;
      Future<void> worker() async {
        while (todo.isNotEmpty && !cancel.done) {
          final f = todo.removeFirst();
          await _fetchFile(client, d, f, cancel);
          if (cancel.done) return;
          _installed[f.path] = (f.sha256, f.bytes);
          _received += f.bytes;
          notifyListeners();
          if (DateTime.now().difference(lastSave) >
              const Duration(seconds: 3)) {
            lastSave = DateTime.now();
            await _save(d);
          }
        }
      }

      await Future.wait([for (var i = 0; i < workers; i++) worker()]);
      if (cancel.error case final e?) throw e;
      _complete = !cancel.done || _missing(m).isEmpty;
    } on _PackError catch (e) {
      _error = e.message;
    } catch (e) {
      debugPrint('audio packs: $e');
      _error = 'Yükləmə alınmadı — yenidən cəhd et.';
    } finally {
      cancel.done = true;
      client.close(force: true);
      await _save(d);
      _downloading = false;
      _cancel = null;
      notifyListeners();
    }
  }

  /// Endirməni dayandırır; yüklənmiş fayllar qalır, növbəti dəfə qalandan davam edir.
  void cancel() => _cancel?.done = true;

  /// Bir fayl: `.part`-a yaz, ölçü və sha256 düzdürsə əsl adına köçür. Şəbəkə xətasında 3 cəhd.
  Future<void> _fetchFile(
    HttpClient client,
    Directory d,
    PackFile f,
    _Cancel cancel,
  ) async {
    final dest = File('${d.path}/${f.path}');
    // Əvvəlki endirmədə köçürülüb, amma siyahıya yazılmamış ola bilər (app bağlandı) — yoxla.
    if (await dest.exists() && await _sha(dest) == f.sha256) return;
    final part = File('${dest.path}.part');
    for (var attempt = 1; ; attempt++) {
      if (cancel.done) return;
      try {
        await dest.parent.create(recursive: true);
        final req = await client.getUrl(base!.resolve(f.path));
        final res = await req.close().timeout(const Duration(seconds: 30));
        if (res.statusCode != 200) {
          await res.drain<void>().catchError((_) {});
          throw HttpException('${f.path}: ${res.statusCode}');
        }
        final sink = part.openWrite();
        final hash = _HashSink();
        final hasher = sha256.startChunkedConversion(hash);
        var n = 0;
        try {
          await for (final c in res.timeout(const Duration(seconds: 30))) {
            if (cancel.done) break;
            n += c.length;
            if (n > f.bytes) break;
            hasher.add(c);
            sink.add(c);
          }
        } finally {
          await sink.close();
        }
        if (cancel.done) {
          await part.delete().catchError((_) => part);
          return;
        }
        hasher.close();
        if (n != f.bytes || hash.value.toString() != f.sha256) {
          await part.delete().catchError((_) => part);
          // Caddy olmayan faylı saytın səhifəsi ilə əvəzləyir (200) — bu da buraya düşür.
          throw _Corrupt(f.path);
        }
        await part.rename(dest.path);
        return;
      } on FileSystemException catch (e) {
        await part.delete().catchError((_) => part);
        debugPrint('audio packs: $e');
        cancel.fail(
          const _PackError('Telefonda yer yetmir və ya fayl yazılmadı.'),
        );
        return;
      } catch (e) {
        await part.delete().catchError((_) => part);
        if (attempt >= 3 || cancel.done) {
          debugPrint('audio packs: ${f.path} — $e');
          cancel.fail(
            e is _Corrupt
                ? const _PackError(
                    'Serverdəki fayl zədəlidir — bir az sonra yenidən cəhd et.',
                  )
                : const _PackError(
                    'İnternet kəsildi. Yenidən cəhd et — qalan yerdən davam edəcək.',
                  ),
          );
          return;
        }
        await Future<void>.delayed(Duration(milliseconds: 600 * attempt));
      }
    }
  }

  static Future<String> _sha(File f) async =>
      (await sha256.bind(f.openRead()).first).toString();

  /// Manifestdə artıq olmayan (dərsdən çıxarılmış) faylları silir.
  Future<void> _dropObsolete(Directory d, AudioPackManifest m) async {
    final keep = {for (final f in m.files) f.path};
    for (final rel in _installed.keys.toList()) {
      if (keep.contains(rel)) continue;
      _installed.remove(rel);
      final f = File('${d.path}/$rel');
      await f.delete().catchError((_) => f);
    }
  }

  Future<void> _save(Directory d) async {
    try {
      final tmp = File('${d.path}/$_stateFile.tmp');
      await tmp.writeAsString(
        jsonEncode({
          'v': 1,
          'complete': _complete,
          'files': {
            for (final MapEntry(:key, :value) in _installed.entries)
              key: [value.$1, value.$2],
          },
        }),
        flush: true,
      );
      await tmp.rename('${d.path}/$_stateFile');
    } catch (e) {
      debugPrint('audio packs save: $e');
    }
  }

  /// Yüklənmiş səsləri silir (ayarlarda, təsdiqdən sonra). Lazım olsa yenidən endirilir.
  Future<void> remove() async {
    cancel();
    final d = _dir;
    _installed.clear();
    _complete = false;
    notifyListeners();
    if (d == null) return;
    try {
      if (await d.exists()) await d.delete(recursive: true);
      await d.create(recursive: true);
    } catch (e) {
      debugPrint('audio packs remove: $e');
    }
  }
}

class _Cancel {
  bool done = false;
  _PackError? error;
  void fail(_PackError e) {
    error ??= e;
    done = true;
  }
}

class _PackError implements Exception {
  final String message;
  const _PackError(this.message);
}

class _Corrupt implements Exception {
  final String path;
  const _Corrupt(this.path);
}

class _HashSink implements Sink<Digest> {
  late Digest value;
  @override
  void add(Digest data) => value = data;
  @override
  void close() {}
}

/// App-ın paket vəziyyəti. Testlər öz nüsxəsini qoya bilər.
AudioPacks audioPacks = AudioPacks();
