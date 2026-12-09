import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import 'update_models.dart';

/// Android build-inin kanalı: `--dart-define=LISANY_CHANNEL=play` Google Play üçün; verilməyibsə APK.
/// iOS həmişə App Store-dur.
const androidChannelDefine = String.fromEnvironment('LISANY_CHANNEL');

UpdateChannel channelFor({
  required bool ios,
  String define = androidChannelDefine,
}) => ios
    ? UpdateChannel.appStore
    : define == 'play'
    ? UpdateChannel.play
    : UpdateChannel.apk;

/// Quraşdırılmış build.
class AppVersion {
  final String packageName;
  final int versionCode;
  final String versionName;

  /// Android API səviyyəsi; iOS-da 0.
  final int sdkInt;
  final UpdateChannel channel;
  const AppVersion({
    required this.packageName,
    required this.versionCode,
    required this.versionName,
    required this.sdkInt,
    this.channel = UpdateChannel.apk,
  });
}

/// Endirilmiş APK haqqında native yoxlamanın nəticəsi.
class ApkInspection {
  final String sha256;
  final int size;
  final bool valid;
  final String? packageName;
  final int? versionCode;
  final bool sameSigner;
  const ApkInspection({
    required this.sha256,
    required this.size,
    required this.valid,
    required this.packageName,
    required this.versionCode,
    required this.sameSigner,
  });
}

/// `pendingUserAction`, `success`, `aborted`, `failure`.
class InstallEvent {
  final String status;
  final String? message;
  const InstallEvent(this.status, [this.message]);
}

/// Native tərəf (android/.../UpdateBridge.kt, ios/Runner/AppDelegate.swift). Testdə saxtası qoyulur.
abstract class UpdatePlatform {
  /// Android/iOS deyilsə null — yeniləmə sistemi söndürülür.
  Future<AppVersion?> appInfo();

  /// Mağaza səhifəsini açır (mağaza kanalı). Açılmadısa false.
  Future<bool> openUrl(String url);
  Future<bool> canInstall();
  Future<void> openInstallSettings();
  Future<ApkInspection> inspect(String path);
  Future<void> install(String path);
  Stream<InstallEvent> get installEvents;
  Future<Directory> updatesDir();
}

class MethodChannelUpdatePlatform implements UpdatePlatform {
  static const _ch = MethodChannel('com.cafarovceyxun.lisany/updater');
  final _events = StreamController<InstallEvent>.broadcast();

  @override
  Future<AppVersion?> appInfo() async {
    if (!Platform.isAndroid && !Platform.isIOS) return null;
    // Native-dən gələn quraşdırma nəticələri (InstallResultReceiver → UpdateBridge.emit).
    _ch.setMethodCallHandler((call) async {
      if (call.method == 'installStatus') {
        final m = (call.arguments as Map).cast<String, Object?>();
        _events.add(
          InstallEvent(m['status'] as String, m['message'] as String?),
        );
      }
    });
    try {
      final m = (await _ch.invokeMapMethod<String, Object?>('appInfo'))!;
      return AppVersion(
        packageName: m['packageName'] as String,
        versionCode: (m['versionCode'] as num).toInt(),
        versionName: (m['versionName'] as String?) ?? '',
        sdkInt: (m['sdkInt'] as num?)?.toInt() ?? 0,
        channel: channelFor(ios: Platform.isIOS),
      );
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<bool> openUrl(String url) async {
    try {
      return await _ch.invokeMethod<bool>('openUrl', {'url': url}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<bool> canInstall() async =>
      await _ch.invokeMethod<bool>('canInstall') ?? false;

  @override
  Future<void> openInstallSettings() =>
      _ch.invokeMethod<bool>('openInstallSettings');

  @override
  Future<ApkInspection> inspect(String path) async {
    final m = (await _ch.invokeMapMethod<String, Object?>('inspectApk', {
      'path': path,
    }))!;
    return ApkInspection(
      sha256: m['sha256'] as String,
      size: (m['size'] as num).toInt(),
      valid: m['valid'] as bool,
      packageName: m['packageName'] as String?,
      versionCode: (m['versionCode'] as num?)?.toInt(),
      sameSigner: m['sameSigner'] as bool,
    );
  }

  @override
  Future<void> install(String path) =>
      _ch.invokeMethod<int>('install', {'path': path});

  @override
  Stream<InstallEvent> get installEvents => _events.stream;

  @override
  Future<Directory> updatesDir() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}/updates').create(recursive: true);
  }
}
