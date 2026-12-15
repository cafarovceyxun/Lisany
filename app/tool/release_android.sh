#!/bin/zsh
# Android APK buraxılışı (tətbiqdaxili yeniləmə üçün).
#
#   zsh app/tool/release_android.sh            # release açarı ilə (android/key.properties)
#   zsh app/tool/release_android.sh --allow-debug-key   # YALNIZ yerli sınaq
#
# Nə edir:
#   1. pubspec.yaml-dakı versiyanı oxuyur (version: 1.2.0+7 → versionName 1.2.0, versionCode 7).
#      versionCode hər buraxılışda ARTMALIDIR — yoxsa cihaz yeniləməni görmür.
#   2. Backend ünvanını ~/.lisany-release.env-dən götürür (UPDATE_API_URL,
#      UPDATE_API_KEY) və build-ə --dart-define kimi qoyur. Faylı başqa yerdən oxumaq üçün:
#      LISANY_RELEASE_ENV=/yol/fayl.env. Dəyərlər çap olunmur.
#   3. flutter build apk --release
#   4. İmzanı yoxlayır: debug açarı ilə imzalanıbsa dayanır (--allow-debug-key olmasa).
#   5. dist/android/lisany-<versionName>+<versionCode>.apk — admin panelinə bunu yüklə.
#      Nüsxəsi ~/Desktop/build/Lidsany/-ə də qoyulur (LISANY_BUILD_COPY_DIR ilə dəyişir).
#   6. Gradle/Kotlin daemon-larını söndürür (CLAUDE.md, qayda 4).
set -euo pipefail

ALLOW_DEBUG=0
[[ "${1:-}" == "--allow-debug-key" ]] && ALLOW_DEBUG=1

APP="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(cd "$APP/.." && pwd)"
export PATH="$HOME/development/flutter/bin:$PATH"
JH="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
[[ -d "$JH" ]] && export JAVA_HOME="$JH" && export PATH="$JH/bin:$PATH"
BT="$(ls -d "$HOME"/Library/Android/sdk/build-tools/* 2>/dev/null | sort -V | tail -1)"

cleanup() { zsh "$ROOT/.claude/hooks/stop-daemons.sh" || true; }
trap cleanup EXIT

ENV_FILE="${LISANY_RELEASE_ENV:-$HOME/.lisany-release.env}"
if [[ ! -f "$ENV_FILE" ]]; then
  print -u2 "✗ $ENV_FILE yoxdur. İçində olmalıdır:"
  print -u2 "    UPDATE_API_URL=https://<backend domeni>"
  print -u2 "    UPDATE_API_KEY=<publishable/anon açar>"
  exit 1
fi
set -a; source "$ENV_FILE"; set +a
: "${UPDATE_API_URL:?UPDATE_API_URL boşdur ($ENV_FILE)}"
: "${UPDATE_API_KEY:?UPDATE_API_KEY boşdur ($ENV_FILE)}"
if [[ "$UPDATE_API_URL" != https://* && "$UPDATE_API_URL" != http://127.0.0.1* && "$UPDATE_API_URL" != http://localhost* ]]; then
  print -u2 "✗ UPDATE_API_URL https olmalıdır (app http-ni yalnız localhost üçün qəbul edir)"
  exit 1
fi
print "✓ backend: ${UPDATE_API_URL%%/*}//${${UPDATE_API_URL#*://}%%/*} · açar ${#UPDATE_API_KEY} simvol"

VERSION="$(grep -E '^version:' "$APP/pubspec.yaml" | awk '{print $2}')"
NAME="${VERSION%%+*}"
CODE="${VERSION##*+}"
[[ "$CODE" == <-> ]] || { print -u2 "✗ pubspec.yaml-da +versionCode yoxdur ($VERSION)"; exit 1; }
print "✓ versiya: $NAME (versionCode $CODE)"

if [[ ! -f "$APP/android/key.properties" && $ALLOW_DEBUG -eq 0 ]]; then
  print -u2 "✗ android/key.properties yoxdur — release açarı olmadan buraxmaq olmaz."
  print -u2 "  Açar yaratmaq: CLAUDE.md → «APK yeniləmə» bölməsi."
  exit 1
fi

cd "$APP"
# Yalnız arm64 (2026-12-11, istifadəçinin qərarı): 3 ABI ~108 MB, arm64 ~58 MB. 32-bit (armeabi-v7a) telefon quraşdıra bilmir.
flutter build apk --release --target-platform android-arm64 \
  --dart-define=UPDATE_API_URL="$UPDATE_API_URL" \
  --dart-define=UPDATE_API_KEY="$UPDATE_API_KEY"
OUT="$APP/build/app/outputs/flutter-apk/app-release.apk"

CERT="$("$BT/apksigner" verify --print-certs "$OUT" 2>/dev/null)"
DN="$(print -r -- "$CERT" | grep -m1 'certificate DN' | sed 's/.*DN: //')"
SIGNER="$(print -r -- "$CERT" | grep -m1 'certificate SHA-256' | awk '{print $NF}')"
if [[ "$DN" == *"Android Debug"* && $ALLOW_DEBUG -eq 0 ]]; then
  print -u2 "✗ APK debug açarı ilə imzalanıb ($DN). Buraxılış dayandırıldı."
  exit 1
fi

DEST_DIR="$ROOT/dist/android"
mkdir -p "$DEST_DIR"
DEST="$DEST_DIR/lisany-$NAME+$CODE.apk"
cp "$OUT" "$DEST"
SIZE="$(stat -f%z "$DEST")"
SHA="$(shasum -a 256 "$DEST" | awk '{print $1}')"

# İstifadəçinin istəyi (2026-12-15): hər buraxılış masaüstündəki build qovluğuna da düşür.
COPY_DIR="${LISANY_BUILD_COPY_DIR:-$HOME/Desktop/build/Lidsany}"
if [[ -d "$COPY_DIR" ]]; then
  cp -p "$DEST" "$COPY_DIR/" && print "✓ nüsxə: $COPY_DIR/${DEST:t}"
else
  print -u2 "! $COPY_DIR yoxdur — nüsxə qoyulmadı (LISANY_BUILD_COPY_DIR ilə başqa qovluq ver)"
fi

print ""
print "Hazırdır: $DEST"
print "  ölçü     $SIZE bayt ($(( SIZE / 1048576 )) MB)"
print "  sha256   $SHA"
print "  imza     $SIGNER  ($DN)"
print ""
print "Növbəti addım: admin panelində (admin/index.html) «Yeni buraxılış» → bu faylı seç →"
print "qeydləri yaz → qaralama → yoxla → «Dərc et» (əvvəl kiçik faizlə, məs. 10%)."
