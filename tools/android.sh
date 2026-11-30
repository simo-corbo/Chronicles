#!/usr/bin/env bash
# Builds the Android APK (release, signed with this Mac's debug key) and, when a device
# or emulator is connected, installs it. The APK can be shared with colleagues.
#
#   tools/android.sh             build, install if a device is connected
#   tools/android.sh --build     build only
set -euo pipefail
cd "$(dirname "$0")/../app"

# Google and Microsoft client ids, when set up (README.md, "Google and Microsoft accounts").
defines=()
[[ -f accounts.json ]] && defines=(--dart-define-from-file=accounts.json)
flutter build apk --release ${defines[@]+"${defines[@]}"}
apk=build/app/outputs/flutter-apk/app-release.apk
echo "APK: app/$apk"

[[ "${1:-}" == "--build" ]] && exit 0
device=$(flutter devices --machine 2>/dev/null | python3 -c '
import json, sys
for d in json.load(sys.stdin):
    if str(d.get("targetPlatform", "")).startswith("android"):
        print(d["id"]); break
')
if [[ -n "$device" ]]; then
  # Installed over the existing app (-r), so its settings stay; flutter install would
  # uninstall first.
  adb=$(command -v adb || echo "${ANDROID_HOME:-$HOME/Library/Android/sdk}/platform-tools/adb")
  "$adb" -s "$device" install -r "$apk" >/dev/null
  echo "Installed on $device."
else
  echo "No Android device connected: share the APK, or connect one with USB debugging on."
fi
