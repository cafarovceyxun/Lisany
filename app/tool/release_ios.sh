#!/bin/zsh
# iOS (App Store) buraxılışı.
#
#   zsh app/tool/release_ios.sh
#
# Nə edir:
#   1. pubspec.yaml-dakı versiyanı oxuyur (version: 1.2.0+7 → CFBundleShortVersionString 1.2.0,
#      CFBundleVersion 7). Build nömrəsi hər yükləmədə ARTMALIDIR (App Store Connect eyni nömrəni
#      qəbul etmir) — Android versionCode ilə eyni sayğacdır.
#   2. Backend ünvanını ~/.lisany-release.env-dən götürür (UPDATE_API_URL, UPDATE_API_KEY) — hesablar,
#      sinif və «App Store-da yenilə» bunsuz işləmir. Dəyərlər çap olunmur.
#   3. flutter build ipa --release (App Store export, Xcode-dakı avtomatik imza — Team G442RZYG7Y).
#   4. dist/ios/lisany-<versiya>+<build>.ipa
#
# Yükləmə: Transporter app-ı (Mac App Store, pulsuz) → .ipa-nı sürüklə → Deliver.
# Və ya Xcode → Window → Organizer → Archives → Distribute App (build/ios/archive/Runner.xcarchive).
# Sonra: store/app-store.md → «Hər buraxılışda».
set -euo pipefail

APP="$(cd "$(dirname "$0")/.." && pwd)"
ROOT="$(cd "$APP/.." && pwd)"
export PATH="$HOME/development/flutter/bin:$PATH"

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
if [[ "$UPDATE_API_URL" != https://* ]]; then
  print -u2 "✗ UPDATE_API_URL https olmalıdır (App Store build-i localhost ilə buraxılmır)"
  exit 1
fi
print "✓ backend: ${UPDATE_API_URL%%/*}//${${UPDATE_API_URL#*://}%%/*} · açar ${#UPDATE_API_KEY} simvol"

VERSION="$(grep -E '^version:' "$APP/pubspec.yaml" | awk '{print $2}')"
NAME="${VERSION%%+*}"
CODE="${VERSION##*+}"
[[ "$CODE" == <-> ]] || { print -u2 "✗ pubspec.yaml-da +build nömrəsi yoxdur ($VERSION)"; exit 1; }
print "✓ versiya: $NAME (build $CODE)"

# Mağazaya göndərməzdən əvvəl: ilk açılışdakı «Açıq mənbəli» bəndi doğru olmalıdır (repo public).
print "! Yoxla: repo public-dirmi? (ilk açılışda «Açıq mənbəli» yazılıb — App Store 2.3)"

cd "$APP"
# LISANY_CHANNEL verilmir: iOS həmişə App Store kanalıdır (update_platform.dart → channelFor).
flutter build ipa --release \
  --dart-define=UPDATE_API_URL="$UPDATE_API_URL" \
  --dart-define=UPDATE_API_KEY="$UPDATE_API_KEY"

IPA="$(ls -t "$APP"/build/ios/ipa/*.ipa 2>/dev/null | head -1)"
[[ -n "$IPA" ]] || { print -u2 "✗ .ipa yaranmadı (imza? Xcode-da Runner → Signing & Capabilities-ə bax)"; exit 1; }

# Giriş açarı üçün Associated Domains imzaya düşməlidir — yoxsa iOS-da passkey «domen təsdiqi» xətası verir.
ENT="$(codesign -d --entitlements :- "$APP/build/ios/archive/Runner.xcarchive/Products/Applications/Runner.app" 2>/dev/null || true)"
if [[ "$ENT" != *"webcredentials:lisany.cafarovceyxun.com"* ]]; then
  print -u2 "✗ İmzada Associated Domains (webcredentials:lisany.cafarovceyxun.com) yoxdur."
  print -u2 "  Xcode → Runner → Signing & Capabilities → + Associated Domains (App ID-də capability açılmalıdır)."
  exit 1
fi
print "✓ Associated Domains imzadadır"

DEST_DIR="$ROOT/dist/ios"
mkdir -p "$DEST_DIR"
DEST="$DEST_DIR/lisany-$NAME+$CODE.ipa"
cp "$IPA" "$DEST"

print ""
print "Hazırdır: $DEST ($(( $(stat -f%z "$DEST") / 1048576 )) MB)"
print ""
print "Növbəti addım: Transporter ilə yüklə → App Store Connect-də build-i seç → Review-a göndər."
print "Apple yayımlayandan SONRA admin panelində App Store sekməsinə $NAME (build $CODE) yaz və dərc et."
