import 'dart:async' show unawaited;
import 'dart:io' show Directory, Platform;
import 'dart:math' show Random, min;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import 'audio_packs/audio_packs.dart';
import 'audio_packs/pack_plan.dart';

/// App səs oxuyucusu.
/// Quran: yalnız real qiraət (content/tools/fetch_audio.py → assets/audio/ayah, wbw).
/// Dərs cümlələri: assets/audio/tts (bax: tts.dart) — Quran üçün TTS yoxdur.
/// Kitab 2–4-ün dərs və Quran səsləri app-da deyil, endirilən paketdədir (audio_packs/).
/// Cavab effektləri: assets/audio/sfx (tool/gen_sfx.dart) — düz/səhv səslərinin
/// bir neçə variantı, ardıcıl düz cavablar üçün kombo, cütləşdirmə notları, final.
class AppAudio {
  AppAudio._();
  static final instance = AppAudio._();

  static const _sfxDir = 'assets/audio/sfx';
  static List<String> _set(String name, int n) => List.unmodifiable([
    for (var i = 1; i <= n; i++) '$_sfxDir/${name}_$i.wav',
  ]);

  static final correctAssets = _set('correct', 3);
  static final wrongAssets = _set('wrong', 2);

  /// Ardıcıl 3, 4, 5+ düz cavab — getdikcə yüksələn.
  static final comboAssets = _set('combo', 3);

  /// Cütləşdirmədə 1-ci, 2-ci… tapılan cüt — hər biri bir pillə yuxarı.
  static final pairAssets = _set('pair', 5);
  static const completeAsset = '$_sfxDir/complete.wav';

  static List<String> get allSfx => [
    ...correctAssets,
    ...wrongAssets,
    ...comboAssets,
    ...pairAssets,
    completeAsset,
  ];

  /// Kombo səsi neçənci ardıcıl düz cavabdan başlayır.
  static const comboFrom = 3;

  final _rng = Random();
  String? _lastCorrect, _lastWrong;
  String? _lastSfx;

  AudioPlayer? _player;
  final Map<String, Future<AudioPlayer?>> _sfx = {};
  final Map<String, AudioPlayer> _readySfx = {};
  Set<String>? _bundledAssets;

  /// Paketdəki səs fayllarını bir dəfə oxuyur ki, səsi olmayan dərslərdə
  /// boş düymə göstərilməsin.
  Future<void> init() async {
    await _clearAssetCache();
    // Kitab 2–4 səsləri app-da yoxdur — endirilibsə sənəd qovluğundan oxunur (audio_packs.dart).
    await audioPacks.init();
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      _bundledAssets = manifest.listAssets().toSet();
    } catch (e) {
      debugPrint('audio manifest: $e');
    }
  }

  /// just_audio asset-i `<temp>/just_audio_cache/assets/<yol>` faylına köçürür və
  /// fayl varsa YENİDƏN YAZMIR. TTS fayl adı mətnin hash-idir — səs yenilənəndə
  /// (məs. Hamed/Zariyah → Asmaa) ad dəyişmir və telefon köhnə səsi çalırdı.
  /// Hər açılışda keşi silirik: fayllar kiçikdir, ilk çalınmada yenidən çıxarılır.
  static Future<void> _clearAssetCache() async {
    if (kIsWeb) return;
    try {
      final tmp = await getTemporaryDirectory();
      final dir = Directory('${tmp.path}/just_audio_cache/assets');
      if (dir.existsSync()) dir.deleteSync(recursive: true);
    } catch (e) {
      debugPrint('audio cache: $e');
    }
  }

  /// Bu səs çalına bilərmi: app paketindədir və ya (Kitab 2–4) endirilib yoxlanıb.
  /// False olanda UI düyməni göstərmir — səssiz düymə olmasın.
  bool hasAsset(String asset) => _isBundled(asset) || audioPacks.has(asset);

  bool _isBundled(String asset) => _bundledAssets?.contains(asset) ?? false;

  /// Testlərdə cavab səslərini platforma kanalsız yoxlamaq üçün.
  @visibleForTesting
  void Function(bool right)? onFeedback;

  /// Hazırda oxunan asset yolu (UI vəziyyəti üçün), yoxdursa null.
  final playing = ValueNotifier<String?>(null);

  static String ayahAsset(int s, int a) => ayahAudioPath(s, a);

  /// [word] 1-dən başlayır (Quran.com nömrələməsi).
  static String wordAsset(int s, int a, int word) => wordAudioPath(s, a, word);

  AudioPlayer _ensure() {
    if (_player case final p?) return p;
    final p = _player = AudioPlayer();
    p.processingStateStream.listen((s) {
      if (s == ProcessingState.completed) playing.value = null;
    });
    return p;
  }

  Future<AudioPlayer?> _loadSfx(
    String asset,
  ) => _sfx.putIfAbsent(asset, () async {
    try {
      // Sessiya aktivləşdirməsi söndürülüb: just_audio onu HƏR play()-dən əvvəl
      // edir (Android — audio focus sorğusu, iOS — setActive), bu platforma
      // gedib-gəlməsidir və cavab «Yoxla»-dan sonrakı kadr qurulana qədər
      // gözləyir — səs ekrandan gecikirdi. Sessiya bir dəfə [_configureSession]-də
      // qurulur. Effekt həm də başqa app-ın musiqisini dayandırmır (focus yoxdur).
      final p = AudioPlayer(
        handleAudioSessionActivation: false,
        handleInterruptions: false,
      );
      await p.setAsset(asset);
      // Bitən kimi başa qaytar ki, növbəti çalınma tək play() olsun:
      // çalma anında pause+seek gecikmə verirdi, bitmiş oxuyucuda seek
      // (Android) faylı yenidən hazırlayır — səs gec və ya yarımçıq gəlirdi.
      p.processingStateStream.listen((s) {
        if (s == ProcessingState.completed) unawaited(_rewind(p));
      });
      _readySfx[asset] = p;
      return p;
    } catch (e) {
      debugPrint('sfx: $asset — $e');
      _sfx.remove(asset);
      return null;
    }
  });

  static bool get _isFlutterTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Effektləri əvvəlcədən yükləyir ki, ilk toxunuşda gecikmə olmasın.
  Future<void> warmUpSfx() async {
    if (onFeedback != null || _isFlutterTest) return;
    await _configureSession();
    await Future.wait(allSfx.map(_loadSfx));
  }

  /// Effekt oxuyucuları sessiyanı özləri aktivləşdirmir — kateqoriyanı bir dəfə
  /// qururuq ki, iOS-da əvvəlki kimi (just_audio-nun default-u: music) çalsın.
  /// iOS sessiyanı çalma başlayanda özü aktivləşdirir.
  Future<void> _configureSession() async {
    try {
      final s = await AudioSession.instance;
      if (!s.isConfigured) {
        await s.configure(const AudioSessionConfiguration.music());
      }
    } catch (e) {
      debugPrint('audio session: $e');
    }
  }

  /// Siyahıdan təsadüfi variant, sonuncunu təkrarlamadan.
  String _pick(List<String> list, String? last) {
    if (list.length < 2) return list.first;
    final pool = [
      for (final a in list)
        if (a != last) a,
    ];
    return pool[_rng.nextInt(pool.length)];
  }

  /// Cavab üçün hansı səsin çalınacağını seçir (və növbəti seçim üçün yadda
  /// saxlayır). [streak] — bu cavab da daxil olmaqla ardıcıl düz cavab sayı.
  @visibleForTesting
  String feedbackAsset(bool right, {int streak = 0}) {
    if (!right) return _lastWrong = _pick(wrongAssets, _lastWrong);
    if (streak >= comboFrom) {
      return comboAssets[min(streak - comboFrom, comboAssets.length - 1)];
    }
    return _lastCorrect = _pick(correctAssets, _lastCorrect);
  }

  /// [n]-ci tapılan cütün səsi (1-dən başlayır).
  static String pairAsset(int n) =>
      pairAssets[(n - 1).clamp(0, pairAssets.length - 1)];

  /// Cavab yoxlananda düz/səhv səsini oxudur.
  Future<void> playFeedback(bool right, {int streak = 0}) async {
    if (onFeedback case final cb?) {
      cb(right);
      return;
    }
    if (_isFlutterTest) return;
    await _playSfx(feedbackAsset(right, streak: streak));
  }

  /// Cütləşdirmədə [n]-ci düz cüt — qısa, getdikcə yüksələn not.
  Future<void> playPair(int n) async {
    if (onFeedback case final cb?) {
      cb(true);
      return;
    }
    if (_isFlutterTest) return;
    await _playSfx(pairAsset(n));
  }

  /// Dərs/təkrar/məşq bitəndə nəticə ekranına keçid səsi.
  Future<void> playComplete() async {
    if (onFeedback != null || _isFlutterTest) return;
    await _playSfx(completeAsset);
  }

  /// Effekti dayandırıb əvvələ qaytarır (növbəti çalınmaya hazır).
  static Future<void> _rewind(AudioPlayer p) async {
    try {
      await p.pause();
      await p.seek(Duration.zero);
    } catch (e) {
      debugPrint('sfx rewind: $e');
    }
  }

  /// Gecikməsiz çalma: hazır oxuyucuda yalnız play() çağırılır, o biri səslər
  /// gözlənilmədən dayandırılır (əvvəllər hər biri ardıcıl gözlənilirdi).
  Future<void> _playSfx(String asset) async {
    try {
      if (playing.value != null) {
        playing.value = null;
        _player?.stop().ignore();
      }
      final prev = _lastSfx == null ? null : _readySfx[_lastSfx];
      _lastSfx = asset;
      final p = _readySfx[asset] ?? await _loadSfx(asset);
      if (p == null) return;
      // Əvvəlki effekt hələ çalırsa kəs ki, səslər üst-üstə düşməsin.
      if (prev != null && prev != p && prev.playing) unawaited(_rewind(prev));
      // Eyni səs hələ çalır və ya başa qayıtmayıb (məs. ardıcıl kombo).
      if (p.playing || p.position > Duration.zero) await _rewind(p);
      await p.play();
    } catch (e) {
      debugPrint('sfx: $asset — $e');
    }
  }

  /// Eyni səsə yenidən toxunmaq onu dayandırır.
  Future<void> toggle(String asset, {double speed = 1.0}) async {
    final p = _ensure();
    if (playing.value == asset) {
      await p.stop();
      playing.value = null;
      return;
    }
    playing.value = asset;
    try {
      // Əvvəl app-ın içi, sonra endirilmiş fayl. Endirilən fayl just_audio-nun asset keşinə
      // düşmür (setFilePath birbaşa oxuyur), yenilənəndə köhnə səs çalınmır.
      final local = _isBundled(asset) ? null : audioPacks.localPath(asset);
      if (local != null) {
        await p.setFilePath(local);
      } else {
        await p.setAsset(asset);
      }
      await p.setSpeed(speed);
      await p.play();
    } catch (e) {
      debugPrint('audio: $asset — $e');
      if (playing.value == asset) playing.value = null;
    }
  }
}
