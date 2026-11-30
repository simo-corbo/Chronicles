#!/usr/bin/env bash
# Builds the macOS app (release) and installs it in /Applications, replacing an earlier
# copy. Settings live in the app's container, so they stay.
#
#   tools/mac.sh            build and install
#   tools/mac.sh --build    build only
set -euo pipefail
cd "$(dirname "$0")/../app"

# Google and Microsoft client ids, when set up (README.md, "Google and Microsoft accounts").
defines=()
[[ -f accounts.json ]] && defines=(--dart-define-from-file=accounts.json)
flutter build macos --release ${defines[@]+"${defines[@]}"}
app=build/macos/Build/Products/Release/Chronicles.app
echo "App: app/$app"

[[ "${1:-}" == "--build" ]] && exit 0
osascript -e 'quit app id "it.chronicles.chronicles"' 2>/dev/null || true
rm -rf /Applications/Chronicles.app
ditto "$app" /Applications/Chronicles.app
echo "Installed in /Applications."
