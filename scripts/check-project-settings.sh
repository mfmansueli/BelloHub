#!/usr/bin/env bash
# Fails if project.pbxproj holds any build setting. They belong in Config/*.xcconfig.
set -euo pipefail

pbxproj="$(cd "$(dirname "$0")/.." && pwd)/BelloHub.xcodeproj/project.pbxproj"

offenders="$(awk '
    /buildSettings = \{/ { inside = 1; next }
    inside && /^[[:space:]]*\};/ { inside = 0; next }
    inside { print "  line " NR ": " $0 }
' "$pbxproj")"

if [[ -n "$offenders" ]]; then
    echo "error: build settings found in project.pbxproj. Move them to Config/*.xcconfig:" >&2
    echo "$offenders" >&2
    exit 1
fi
echo "project.pbxproj has no inline build settings"

# The fourteen localizations (docs/07-LOCALIZATION.md section 1) must all be known regions, or Xcode
# drops the language from the app even though the String Catalog carries it.
expected="en Base pt-BR pt-PT es-MX es-419 es en-GB it fr de tr id hi ar"
actual="$(awk '
    /knownRegions = \(/ { inside = 1; next }
    inside && /^[[:space:]]*\);/ { inside = 0; next }
    inside { gsub(/[",[:space:]]/, ""); print }
' "$pbxproj" | sort | xargs)"
if [[ "$actual" != "$(echo "$expected" | xargs -n1 | sort | xargs)" ]]; then
    echo "error: knownRegions in project.pbxproj is [$actual], expected the fourteen localizations plus Base" >&2
    exit 1
fi
echo "knownRegions lists the fourteen localizations"

# The Info.plist fragment must list the same localizations and keep the silent-push background mode.
plist="$(cd "$(dirname "$0")/.." && pwd)/Config/App-Info.plist"
listed="$(plutil -extract CFBundleLocalizations json -o - "$plist" | tr -d '[]"' | tr ',' '\n' | sort | xargs)"
wanted="$(echo "pt-BR pt-PT es-MX es-419 es en-GB en it fr de tr id hi ar" | xargs -n1 | sort | xargs)"
if [[ "$listed" != "$wanted" ]]; then
    echo "error: CFBundleLocalizations in Config/App-Info.plist is [$listed], expected [$wanted]" >&2
    exit 1
fi
if ! plutil -extract UIBackgroundModes json -o - "$plist" | grep -q remote-notification; then
    echo "error: Config/App-Info.plist lost the remote-notification background mode" >&2
    exit 1
fi
echo "Info.plist fragment lists the fourteen localizations and remote-notification"

# A plan that names a test that was renamed or removed runs without it (or no longer skips it) and says nothing.
root="$(cd "$(dirname "$0")/.." && pwd)"
missing="$(python3 - "$root" <<'EOF'
import glob, json, os, re, sys
root = sys.argv[1]
declared = {}
for plan in sorted(glob.glob(os.path.join(root, "Config", "TestPlans", "*.xctestplan"))):
    for entry in json.load(open(plan)).get("testTargets", []):
        target = entry.get("target", {}).get("name", "")
        if target not in declared:
            types, funcs = set(), set()
            for path in glob.glob(os.path.join(root, target, "**", "*.swift"), recursive=True):
                text = open(path, encoding="utf-8").read()
                types.update(re.findall(r"\b(?:class|struct|enum|actor)\s+(\w+)", text))
                funcs.update(re.findall(r"\bfunc\s+(\w+)\s*\(", text))
            declared[target] = (types, funcs)
        types, funcs = declared[target]
        for test in entry.get("selectedTests", []) + entry.get("skippedTests", []):
            suite, _, function = test.partition("/")
            function = function.split("(")[0]
            if suite not in types or (function and function not in funcs):
                print(f"{os.path.basename(plan)}: {target}/{test}")
EOF
)"
if [[ -n "$missing" ]]; then
    echo "error: test plans name tests that don't exist:" >&2
    printf '%s\n' "$missing" | sed 's/^/    /' >&2
    exit 1
fi
echo "test plans name only tests that exist"

# Each configuration talks to one Firebase project, never the production placeholder (D78, LP-01).
"$root/scripts/check-backend-config.sh" > /dev/null
echo "the per-configuration backend is consistent"

# Push: the entitlement reads APS_ENVIRONMENT, which is production in every configuration but Debug, so the archive
# for TestFlight and the App Store registers with the production APNs (wave 5 ST-02, ENTRY-ACCOUNT-23).
entitlements="$root/BelloHub/SupportFiles/BelloHub.entitlements"
app_config="$root/Config/App.xcconfig"
aps="$(plutil -extract aps-environment raw -o - "$entitlements")"
if [[ "$aps" != '$(APS_ENVIRONMENT)' ]] \
    || ! grep -qE '^APS_ENVIRONMENT = production$' "$app_config" \
    || ! grep -qE '^APS_ENVIRONMENT\[config=Debug\] = development$' "$app_config" \
    || [[ "$(grep -cE '^APS_ENVIRONMENT' "$app_config")" != 2 ]]; then
    echo "error: aps-environment must be \$(APS_ENVIRONMENT), production with a Debug-only development override" >&2
    exit 1
fi
echo "aps-environment is production outside Debug"

# iCloud sync of the vault (D102): the one entitlements file (Debug and Release) names the container the app opens
# (VaultCloud.containerID), with CloudKit, and no configuration signs with another entitlements file.
container_id="$(sed -nE 's/.*static let containerID = "([^"]+)".*/\1/p' "$root/BelloHub/Managers/Persistence/VaultCloud.swift")"
# plutil -extract reads the dots of these keys as a path, so Python's plistlib reads them.
icloud="$(python3 -c 'import plistlib, sys; p = plistlib.load(open(sys.argv[1], "rb"))
print(",".join(p.get("com.apple.developer.icloud-container-identifiers", [])) + "|"
      + ",".join(p.get("com.apple.developer.icloud-services", [])))' "$entitlements")"
if [[ -z "$container_id" || "$icloud" != "$container_id|CloudKit" ]] \
    || [[ "$(grep -cE '^CODE_SIGN_ENTITLEMENTS' "$app_config")" != 1 ]]; then
    echo "error: BelloHub.entitlements must list the iCloud container $container_id with CloudKit, for every configuration" >&2
    exit 1
fi
echo "the iCloud container $container_id is in the entitlements of every configuration"
