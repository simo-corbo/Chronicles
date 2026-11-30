#!/usr/bin/env bash
# Builds Chronicles in release mode and installs it on the iPhone connected to this Mac.
# First run: picks the signing team from Xcode (or asks) and a unique bundle id, and saves
# them in app/ios/Flutter/Signing.xcconfig (not in git). See README.md, "Install on an iPhone".
#
#   tools/iphone.sh            build and install
#   tools/iphone.sh --reset    forget the saved team and bundle id
set -euo pipefail
cd "$(dirname "$0")/../app"
SIGNING=ios/Flutter/Signing.xcconfig

if [[ "${1:-}" == "--reset" ]]; then
  rm -f "$SIGNING"
  echo "Signing settings removed."
  exit 0
fi

# Team ID of the "Apple Development" certificate Xcode creates after signing in.
find_team() {
  security find-certificate -a -c "Apple Development" -p 2>/dev/null |
    awk '/BEGIN CERT/{c=""} {c=c $0 "\n"} /END CERT/{print c | "openssl x509 -noout -subject -nameopt multiline"; close("openssl x509 -noout -subject -nameopt multiline")}' |
    awk -F'= ' '/organizationalUnitName/{print $2}' | sort -u
}

if [[ ! -f "$SIGNING" ]]; then
  teams=$(find_team || true)
  count=$(printf '%s' "$teams" | grep -c . || true)
  if [[ -n "${CHRONICLES_TEAM:-}" ]]; then
    team=$CHRONICLES_TEAM
  elif [[ "$count" == "1" ]]; then
    team=$teams
    echo "Signing team: $team"
  else
    [[ "$count" == "0" ]] && echo "No Apple Development certificate found. Sign in to Xcode first (README.md, "Install on an iPhone", step 1)."
    [[ "$count" -gt 1 ]] && printf 'Teams found:\n%s\n' "$teams"
    read -rp "Team ID (10 characters, Xcode > Settings > Accounts): " team
  fi
  [[ -z "$team" ]] && { echo "No team, stopping."; exit 1; }
  bundle=${CHRONICLES_BUNDLE_ID:-it.chronicles.app$(openssl rand -hex 3)}
  printf 'DEVELOPMENT_TEAM = %s\nCHRONICLES_BUNDLE_ID = %s\nCODE_SIGN_STYLE = Automatic\n' "$team" "$bundle" > "$SIGNING"
  echo "Saved $SIGNING (bundle id $bundle)."
fi

device=$(flutter devices --machine 2>/dev/null | python3 -c '
import json, sys
for d in json.load(sys.stdin):
    if d.get("targetPlatform") == "ios" and not d.get("emulator"):
        print(d["id"]); break
')
if [[ -z "$device" ]]; then
  echo "No iPhone found. Connect it with a cable, unlock it and tap Trust (README.md, "Install on an iPhone", step 2)."
  exit 1
fi

# Google and Microsoft client ids, when set up (README.md, "Google and Microsoft accounts").
defines=()
[[ -f accounts.json ]] && defines=(--dart-define-from-file=accounts.json)
flutter build ios --release ${defines[@]+"${defines[@]}"}
# Installed over the existing app, so its settings stay (flutter install would uninstall first).
xcrun devicectl device install app --device "$device" build/ios/iphoneos/Runner.app >/dev/null
echo "Installed. First time only: Settings > General > VPN & Device Management > trust the developer."
