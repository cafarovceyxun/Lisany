import Flutter
import UIKit
import UserNotifications
import flutter_local_notifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Gündəlik xatırlatma (flutter_local_notifications): bildiriş app açıq olanda da göstərilsin.
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    // Bildirişdəki "Ertələ" düyməsi fon isolate-də işləyir — orada da plugin-lər lazımdır.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LisanyUpdater") {
      UpdateBridge.attach(messenger: registrar.messenger())
    }
  }
}

/// Yeniləmə kanalının iOS hissəsi (Dart: `lib/data/update/update_platform.dart`). iOS build-i
/// App Store kanalıdır: fayl endirmə/quraşdırma yoxdur, yalnız versiya və mağaza səhifəsi.
///  - `appInfo` — bundle id, CFBundleVersion (pubspec-dəki +N), CFBundleShortVersionString.
///  - `openUrl` — App Store səhifəsi (yalnız https).
///  - `excludeFromBackup` — səs paketləri qovluğunu iCloud ehtiyatından çıxarır.
enum UpdateBridge {
  private static var channel: FlutterMethodChannel?

  static func attach(messenger: FlutterBinaryMessenger) {
    let ch = FlutterMethodChannel(name: "com.cafarovceyxun.lisany/updater", binaryMessenger: messenger)
    ch.setMethodCallHandler { call, result in
      switch call.method {
      case "appInfo":
        let info = Bundle.main.infoDictionary ?? [:]
        guard let build = (info["CFBundleVersion"] as? String).flatMap({ Int($0) }) else {
          result(FlutterError(code: "version", message: "CFBundleVersion", details: nil))
          return
        }
        result([
          "packageName": Bundle.main.bundleIdentifier ?? "",
          "versionCode": build,
          "versionName": info["CFBundleShortVersionString"] as? String ?? "",
          "sdkInt": 0,
        ])
      case "openUrl":
        guard let s = (call.arguments as? [String: Any])?["url"] as? String,
              let url = URL(string: s), url.scheme == "https" else {
          result(false)
          return
        }
        UIApplication.shared.open(url) { ok in result(ok) }
      case "excludeFromBackup":
        // Endirilən səs paketləri (Dart: lib/data/audio_packs/audio_packs.dart) serverdən yenidən
        // endirilə bilər — iCloud ehtiyatına düşməsin (App Store saxlama qaydası).
        guard let p = (call.arguments as? [String: Any])?["path"] as? String else {
          result(false)
          return
        }
        var url = URL(fileURLWithPath: p, isDirectory: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        do {
          try url.setResourceValues(values)
          result(true)
        } catch {
          result(false)
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    channel = ch
  }
}
