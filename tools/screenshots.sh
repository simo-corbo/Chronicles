#!/usr/bin/env bash
# Simulator screenshots for the README. Usage: tools/screenshots.sh <simulator-udid>
# Each shot launches the debug app with a CHRONICLES_START shortcut and the invented
# sample edition (CHRONICLES_SAMPLE: no real news or people; debug builds only).
set -euo pipefail
UDID="${1:?simulator udid}"
OUT="$(cd "$(dirname "$0")/.." && pwd)/docs/screenshots"
mkdir -p "$OUT"
cd "$(dirname "$0")/../app"
LOG="$(mktemp)"
shot() { # name start [delay]
  pkill -f "flutter run -d $UDID" 2>/dev/null || true
  sleep 2
  (flutter run -d "$UDID" --debug --dart-define=CHRONICLES_LOCALE=it --dart-define=CHRONICLES_SAMPLE=true --dart-define=CHRONICLES_START="$2" >"$LOG" 2>&1 &)
  for _ in $(seq 1 300); do grep -qE "key commands|rror:" "$LOG" && break; sleep 1; done
  sleep "${3:-9}"
  xcrun simctl io "$UDID" screenshot "$OUT/$1.png" >/dev/null
  sips -Z 1200 "$OUT/$1.png" >/dev/null
}
shot home home
shot printed print 30
shot reader reader
shot onboarding-welcome ob0
shot onboarding-name ob1
shot onboarding-news ob5
shot settings settings
shot settings-markets settings-chart
shot games games
shot write write-sample
pkill -f "flutter run -d $UDID" 2>/dev/null || true
echo "Screenshots in $OUT"
