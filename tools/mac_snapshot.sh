#!/usr/bin/env bash
# Debug screenshot of the macOS app's own window: tools/mac_snapshot.sh <start> <out.png> [seconds]
set -euo pipefail
cd "$(dirname "$0")/../app"
log=$(mktemp)
pkill -f "flutter_tools.snapshot run -d macos" 2>/dev/null || true
(flutter run -d macos --debug --dart-define=CHRONICLES_LOCALE=it --dart-define=CHRONICLES_SAMPLE=true \
  --dart-define=CHRONICLES_START="$1" --dart-define=CHRONICLES_SNAPSHOT="${3:-10}" >"$log" 2>&1 &)
for _ in $(seq 1 600); do grep -qE "SNAPSHOT: |rror:" "$log" && break; sleep 1; done
path=$(grep -o "SNAPSHOT: .*" "$log" | head -1 | cut -d' ' -f2)
cp "$path" "$2" && echo "$2"
pkill -f "flutter_tools.snapshot run -d macos" 2>/dev/null || true
# The debug app carries sample data: remove it so it is never mistaken for the real one.
rm -rf build/macos/Build/Products/Debug
