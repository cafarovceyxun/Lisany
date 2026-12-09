#!/bin/sh
# Xcode Cloud: klondan sonra Flutter-i qurur və Xcode-un gözlədiyi yaradılan faylları hazırlayır.
#
# Niyə lazımdır: app/ios/Flutter/ephemeral/ (FlutterGeneratedPluginSwiftPackage, FlutterFramework) və
# Flutter/Generated.xcconfig git-də deyil, `flutter` əmri onları yaradır. Bunlarsız Xcode Cloud
# «Resolve package dependencies» addımında «package … cannot be accessed» verir. Layihə SwiftPM
# işlədir (Podfile yoxdur), pod install lazım deyil.
#
# Xcode Cloud workflow → Environment → mühit dəyişənləri (açarı «Secret» işarələ):
#   UPDATE_API_URL  — backend ünvanı (https://…)
#   UPDATE_API_KEY  — publishable/anon açar
# Archive build-ində ikisi də məcburidir (hesablar, sinif, «App Store-da yenilə» bunsuz işləmir).
set -eu

FLUTTER_VERSION="3.50.2" # lokaldakı ilə eyni saxla: `flutter --version`

APP_DIR="$CI_PRIMARY_REPOSITORY_PATH/app"
FLUTTER_DIR="$HOME/flutter"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
  git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
fi
export PATH="$FLUTTER_DIR/bin:$PATH"
export CI=true

flutter config --no-analytics >/dev/null
flutter --version
flutter precache --ios

cd "$APP_DIR"
flutter pub get

DEFINES=""
if [ -n "${UPDATE_API_URL:-}" ] && [ -n "${UPDATE_API_KEY:-}" ]; then
  case "$UPDATE_API_URL" in
    https://*) ;;
    *) echo "✗ UPDATE_API_URL https olmalıdır"; exit 1 ;;
  esac
  DEFINES="--dart-define=UPDATE_API_URL=$UPDATE_API_URL --dart-define=UPDATE_API_KEY=$UPDATE_API_KEY"
  echo "✓ backend dart-define verildi (açar ${#UPDATE_API_KEY} simvol)"
elif [ "${CI_XCODEBUILD_ACTION:-}" = "archive" ]; then
  echo "✗ UPDATE_API_URL / UPDATE_API_KEY Xcode Cloud workflow-da təyin olunmayıb (archive üçün məcburidir)"
  exit 1
else
  echo "! UPDATE_API_URL/KEY yoxdur — build yeniləmə/hesab sistemi olmadan qurulur (yalnız test üçün)"
fi

# Generated.xcconfig (versiya pubspec-dən, dart-define-lar) + ephemeral Swift paketləri.
# shellcheck disable=SC2086
flutter build ios --config-only --release --no-codesign $DEFINES

echo "✓ Flutter hazırdır: $(grep -E '^version:' pubspec.yaml)"
