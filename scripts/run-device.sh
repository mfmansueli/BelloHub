#!/usr/bin/env bash
# Usage: scripts/run-device.sh [device name or UDID] [launch arguments...]   (default: the first paired iPhone)
# Builds the Debug app for a real iPhone, installs it and launches it. The phone must be unlocked. Arguments after the
# device go to the app, e.g. -initCloudKitSchema writes the vault's CloudKit schema to Development (docs/14 H2).
# Debug builds sign in with the development provider: any phone number, code 123456 (docs/PROGRESS.md).
source "$(dirname "$0")/lib.sh"

udid="$(paired_iphone_udid "${1:-}")"
[[ $# -gt 0 ]] && shift
name="$(xcrun devicectl list devices 2>/dev/null | awk -v u="$udid" 'index($0, u) { sub(/ +[0-9A-F-]{25,}.*/, ""); print; exit }')"
echo "Device: ${name:-iPhone} ($udid)"

run_xcodebuild "device-Debug" build \
    -scheme BelloHub \
    -configuration Debug \
    -destination "platform=iOS,id=$udid" \
    -allowProvisioningUpdates

app="$DERIVED_DATA/Build/Products/Debug-iphoneos/BelloHub.app"
[[ -d "$app" ]] || { echo "error: $app was not built" >&2; exit 1; }
xcrun devicectl device install app --device "$udid" "$app"
# "--" keeps app arguments such as -initCloudKitSchema from being read as devicectl options.
xcrun devicectl device process launch --device "$udid" --terminate-existing com.bellohub ${1+--} "$@"
