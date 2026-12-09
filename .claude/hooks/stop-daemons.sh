#!/bin/zsh
# Build daemon-larını söndürür (SessionEnd hook-u və əl ilə: .claude/hooks/stop-daemons.sh).
# Flutter-in Android build-i arxada iki növ JVM daemon qoyur və onlar build bitəndən sonra da
# yaşayır: Gradle daemon (~700 MB) və Kotlin compile daemon(lar)ı (hər Kotlin versiyası üçün ayrı).
# Dart/Flutter özü daimi daemon saxlamır.

ROOT="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"
JH="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
[ -d "$JH" ] && export JAVA_HOME="$JH"

# 1. Gradle daemon — yalnız bu layihənin Gradle versiyasınınkı (AnaMuslim başqa versiyadadır).
if [ -x "$ROOT/app/android/gradlew" ]; then
  (cd "$ROOT/app/android" && ./gradlew --stop >/dev/null 2>&1)
fi

# 2. Kotlin compile daemon-ları — gradlew --stop bunları söndürmür. Build gedirsə toxunma.
if ! pgrep -f 'GradleWrapperMain|org.gradle.launcher.GradleMain' >/dev/null; then
  pkill -TERM -f 'org.jetbrains.kotlin.daemon.KotlinCompileDaemon' 2>/dev/null
fi

exit 0
