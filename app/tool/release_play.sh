#!/bin/zsh
# Google Play buraxılışı (AAB).
#
#   zsh app/tool/release_play.sh
#
# release_android.sh-dan fərqi: LISANY_CHANNEL=play (app APK endirmir, Play səhifəsini açır), manifestdən
# APK quraşdırma və batareya icazələri çıxır (android/app/src/play/AndroidManifest.xml), bütün ABI-lər var
# (Play hər telefona yalnız öz hissəsini verir). Sonda AAB-nin manifesti, versiyası və imzası yoxlanır.
# Çıxış: dist/play/lisany-<versiya>+<kod>.aab, nüsxəsi ~/Desktop/build/Lidsany/ (LISANY_BUILD_COPY_DIR).
# versionCode (pubspec +N) hər yükləmədə ARTMALIDIR — Play eyni nömrəni ikinci dəfə qəbul etmir.
set -euo pipefail

APP="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(cd "$APP/.." && pwd)"
export PATH="$HOME/development/flutter/bin:$PATH"
JH="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
[[ -d "$JH" ]] && export JAVA_HOME="$JH" && export PATH="$JH/bin:$PATH"
die() { print -u2 "✗ $1"; exit 1; }

trap 'zsh "$ROOT/.claude/hooks/stop-daemons.sh" || true' EXIT

ENV_FILE="${LISANY_RELEASE_ENV:-$HOME/.lisany-release.env}"
[[ -f "$ENV_FILE" ]] || die "$ENV_FILE yoxdur (UPDATE_API_URL, UPDATE_API_KEY)"
set -a; source "$ENV_FILE"; set +a
: "${UPDATE_API_URL:?UPDATE_API_URL boşdur ($ENV_FILE)}"
: "${UPDATE_API_KEY:?UPDATE_API_KEY boşdur ($ENV_FILE)}"
[[ "$UPDATE_API_URL" == https://* ]] || die "UPDATE_API_URL https olmalıdır"
[[ -f "$APP/android/key.properties" ]] || die "android/key.properties yoxdur — Play debug imzanı qəbul etmir"

VERSION="$(grep -E '^version:' "$APP/pubspec.yaml" | awk '{print $2}')"
NAME="${VERSION%%+*}"
CODE="${VERSION##*+}"
[[ "$CODE" == <-> ]] || die "pubspec.yaml-da +versionCode yoxdur ($VERSION)"
print "✓ versiya: $NAME (versionCode $CODE)"

cd "$APP"
OUT="$APP/build/app/outputs/bundle/release/app-release.aab"
rm -f "$OUT" # köhnə build-in faylı yeni kimi keçməsin
LOG="$(mktemp -t lisany-aab)"
RC=0
flutter build appbundle --release \
  --dart-define=LISANY_CHANNEL=play \
  --dart-define=UPDATE_API_URL="$UPDATE_API_URL" \
  --dart-define=UPDATE_API_KEY="$UPDATE_API_KEY" 2>&1 | tee "$LOG" || RC=$?
# Android SDK-da cmdline-tools (apkanalyzer) olmayanda Flutter hazır AAB-ni «failed to strip debug symbols» ilə
# rədd edir (2026-12-15). Yalnız bu xətanı keçirik və eyni şeyi aşağıda NDK ilə özümüz yoxlayırıq.
if (( RC != 0 )); then
  grep -q "failed to strip debug symbols" "$LOG" && [[ -f "$OUT" ]] || die "build alınmadı"
  print "! Flutter-in simvol yoxlaması işləmədi (cmdline-tools yoxdur) — NDK ilə yoxlanır"
fi
rm -f "$LOG"

# ── AAB-nin özünün yoxlanması ──
TMP="$(mktemp -d -t lisany-aab)"
unzip -q "$OUT" 'base/lib/*' 'BUNDLE-METADATA/com.android.tools.build.debugsymbols/*' -d "$TMP"
READELF="$(ls "$HOME"/Library/Android/sdk/ndk/*/toolchains/llvm/prebuilt/*/bin/llvm-readelf | sort -V | tail -1)"
for ABI in arm64-v8a armeabi-v7a x86_64; do
  for SO in libapp.so libflutter.so; do
    F="$TMP/base/lib/$ABI/$SO"
    [[ -f "$F" ]] || die "$ABI/$SO AAB-də yoxdur"
    if "$READELF" -S "$F" | grep -qE '\.symtab|\.debug_info'; then die "$ABI/$SO-dan debug simvolları çıxarılmayıb"; fi
    [[ -f "$TMP/BUNDLE-METADATA/com.android.tools.build.debugsymbols/$ABI/$SO.sym" ]] || die "$ABI/$SO.sym yoxdur"
  done
done
rm -rf "$TMP"
print "✓ native kitabxanalar: 3 ABI, simvollar ayrıca fayldadır"

MF="$(find "$APP"/build/app/intermediates/merged_manifest*/release -name AndroidManifest.xml 2>/dev/null | head -1 || true)"
[[ -n "$MF" ]] || die "birləşmiş manifest tapılmadı"
# İcazələr AAB-nin özündən oxunur (protobuf, adlar düz mətndir): birləşmiş mətn manifestdə şərhlər də qalır.
AABMF="$(mktemp -t lisany-mf)"
unzip -p "$OUT" base/manifest/AndroidManifest.xml > "$AABMF"
grep -aq "android.permission.INTERNET" "$AABMF" || die "AAB manifesti oxunmadı"
for P in permission.REQUEST_INSTALL_PACKAGES permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS InstallResultReceiver; do
  if grep -aq "$P" "$AABMF"; then die "AAB manifestində $P qalıb"; fi
done
rm -f "$AABMF"
grep -q "android:versionCode=\"$CODE\"" "$MF" || die "manifestdə versionCode $CODE deyil"
print "✓ manifest: məhdud icazələr yoxdur, versionCode $CODE"
CERT="$(keytool -printcert -jarfile "$OUT")"
if print -r -- "$CERT" | grep -q "Android Debug"; then die "AAB debug açarı ilə imzalanıb"; fi
SIGNER="$(print -r -- "$CERT" | grep -m1 'SHA256:' | awk '{print $NF}')"
[[ -n "$SIGNER" ]] || die "AAB imzasızdır"

DEST_DIR="$ROOT/dist/play"
mkdir -p "$DEST_DIR"
DEST="$DEST_DIR/lisany-$NAME+$CODE.aab"
cp "$OUT" "$DEST"
COPY_DIR="${LISANY_BUILD_COPY_DIR:-$HOME/Desktop/build/Lidsany}"
[[ -d "$COPY_DIR" ]] && cp -p "$DEST" "$COPY_DIR/" && print "✓ nüsxə: $COPY_DIR/${DEST:t}"

print ""
print "Hazırdır: $DEST ($(( $(stat -f%z "$DEST") / 1048576 )) MB)"
print "  imza   $SIGNER"
print "Play Console → Testing → Internal testing → Create release → bu faylı yüklə."
