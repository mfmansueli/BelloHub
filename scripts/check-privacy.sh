#!/usr/bin/env bash
# Privacy gate (docs/06-PRIVACY-SECURITY.md section 11 item 8, docs/13-TESTING-QUALITY.md section 4).
# Fails when the architecture boundaries are crossed. Run by check-warnings.sh and in CI.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/BelloHub"
failed=0

# fail <message> <matches>: prints the offenders and marks the run as failed.
fail() {
    echo "error: $1" >&2
    echo "$2" | sed 's/^/  /' >&2
    failed=1
}

# 1. Firebase modules only inside the booking, session and bootstrap managers (ASSUMPTION-4).
hits="$(grep -rEn '^[[:space:]]*(@_exported[[:space:]]+)?import[[:space:]]+Firebase' "$APP" --include='*.swift' \
    | grep -vE "$APP/Managers/(Booking|Session|Firebase)/" || true)"
[[ -z "$hits" ]] || fail "Firebase imported outside Managers/Booking, Managers/Session and Managers/Firebase" "$hits"

# 2. SwiftData and CloudKit only inside Managers/Persistence.
hits="$(grep -rEn '^[[:space:]]*import[[:space:]]+(SwiftData|CloudKit|CoreData)' "$APP" --include='*.swift' \
    | grep -v "$APP/Managers/Persistence/" || true)"
[[ -z "$hits" ]] || fail "SwiftData, CloudKit or CoreData imported outside Managers/Persistence" "$hits"

# 3. No print or NSLog outside a #if DEBUG branch. SEC-31: checked line by line (a file that has one #if DEBUG block
#    somewhere no longer lets every print in it through). A branch counts as DEBUG when its condition names DEBUG
#    without a "!" ("#if DEBUG", "#if DEBUG && os(iOS)"); its #else does not. Comment lines are skipped.
DEBUG_LINES_AWK='
function debugCond(c) { return c ~ /(^|[^!A-Za-z_])DEBUG([^A-Za-z_]|$)/ }
FNR == 1 { depth = 0 }
/^[[:space:]]*#if[[:space:]]/ { depth++; c = $0; sub(/^[[:space:]]*#if[[:space:]]+/, "", c); dbg[depth] = debugCond(c); next }
/^[[:space:]]*#elseif[[:space:]]/ { c = $0; sub(/^[[:space:]]*#elseif[[:space:]]+/, "", c); dbg[depth] = debugCond(c); next }
/^[[:space:]]*#else/ { dbg[depth] = 0; next }
/^[[:space:]]*#endif/ { if (depth > 0) depth--; next }
/^[[:space:]]*\/\// { next }
/(^|[^A-Za-z_.])(print|NSLog)\(/ {
    inside = 0
    for (i = 1; i <= depth; i++) if (dbg[i]) inside = 1
    if (!inside) print FILENAME ":" FNR ":" $0
}'
hits="$(grep -rlE '(print|NSLog)\(' "$APP" --include='*.swift' | while IFS= read -r file; do awk "$DEBUG_LINES_AWK" "$file"; done || true)"
[[ -z "$hits" ]] || fail "print( or NSLog( outside a #if DEBUG branch" "$hits"

# 3b. SEC-31: UI-test doubles (UITest*), seeding (*Seeding*, *UITestSeeding* included) and the local-development sign-in
#     (LocalDev*) are DEBUG-only files: the first code line is #if DEBUG and the last one #endif, so Release never
#     carries a test hook.
hits=""
while IFS= read -r file; do
    first="$(grep -vE '^[[:space:]]*(//.*)?$' "$file" | head -1)"
    last="$(grep -vE '^[[:space:]]*(//.*)?$' "$file" | tail -1)"
    [[ "$first" =~ ^#if[[:space:]]+DEBUG([[:space:]]|$) && "$last" =~ ^#endif ]] || hits+="$file"$'\n'
done < <(find "$APP" -name '*.swift' \( -name 'UITest*' -o -name '*Seeding*' -o -name 'LocalDev*' \))
[[ -z "$hits" ]] || fail "test hook or seeding file not wrapped in #if DEBUG ... #endif" "$hits"

# 3c. SEC-31: `privacy: .public` in a log line only in the files below, each reviewed: what they make public is a
#     status code, a count, a product id, a type or kind name, an error's description of a system call, never a client's
#     words, name, phone or record. A new file needs a review and a line here.
PUBLIC_LOG_FILES='Managers/Clients/ClientRegistrationService.swift
Managers/Clients/KeychainRegistrationAllowanceStore.swift
Managers/Subscription/StoreKitSubscriptionProvider.swift
Managers/Subscription/KeychainSubscriptionSnapshotStore.swift
Managers/Persistence/SharedValueList.swift
Managers/Persistence/CloudKitSchemaInitializer.swift
Managers/Persistence/SwiftDataClientRecordRepository.swift
Managers/Persistence/SwiftDataClientRecordRepository+Wipe.swift
Managers/Diagnostics/DiagnosticsService.swift
Managers/Phone/PhoneEngineMeasure.swift
Managers/Import/ContactPickerHost.swift'
hits="$(grep -rEn 'privacy:[[:space:]]*\.public' "$APP" --include='*.swift' | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(//|\*|/\*)' \
    | grep -vF -f <(echo "$PUBLIC_LOG_FILES" | sed "s|^|$APP/|; s|$|:|") || true)"
[[ -z "$hits" ]] || fail "privacy: .public in a log line outside the reviewed files (scripts/check-privacy.sh 3c)" "$hits"

# 4. No analytics or crash-reporting SDK: no client text may leave the phone through telemetry.
hits="$(grep -rEn '^[[:space:]]*import[[:space:]]+(FirebaseAnalytics|FirebaseCrashlytics|FirebasePerformance|Sentry|Mixpanel|Amplitude|AppsFlyer)' \
    "$APP" --include='*.swift' || true)"
[[ -z "$hits" ]] || fail "analytics or crash SDK imported" "$hits"

# 4b. A photo of the vault never reaches Photos: no photo-library API in the app (comments may name it) but in the one
#     file that saves a finished post when she taps Save (D143n), and there only with add-only access.
LIBRARY="$APP/Managers/PhotoPost/PhotoLibraryManager.swift"
hits="$(grep -rEn 'PHPhotoLibrary|UIImageWriteToSavedPhotosAlbum|PHAsset|^[[:space:]]*import[[:space:]]+Photos$' "$APP" --include='*.swift' \
    | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(//|\*|/\*)' | grep -v "^$LIBRARY:" || true)"
[[ -z "$hits" ]] || fail "photo library API used outside PhotoLibraryManager (photos stay in the vault)" "$hits"
hits="$(grep -En '\.readWrite|fetchAssets|PHAssetChangeRequest|authorizationStatus\(\)|requestAuthorization *\{' "$LIBRARY" || true)"
[[ -z "$hits" ]] || fail "PhotoLibraryManager may only add to Photos" "$hits"
hits="$(grep -rEln '(: any|=|:) PhotoLibrarySaving|PhotoLibraryManager\(|\.library\.save\(' "$APP" --include='*.swift' \
    | grep -vE "$APP/(Managers|Screens/Shared)/PhotoPost/" || true)"
[[ -z "$hits" ]] || fail "Photos is for the post editor only (D143n)" "$hits"

# 5. Web: no browser storage in the pages that can hold a health answer (when web/ exists).
if [[ -d "$ROOT/web/src/routes" ]]; then
    hits="$(grep -rEn 'localStorage|sessionStorage|document\.cookie' \
        "$ROOT/web/src/routes/form" "$ROOT/web/src/routes/checkin" "$ROOT/web/src/routes/data" 2>/dev/null \
        | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(//|\*|/\*)' || true)"
    [[ -z "$hits" ]] || fail "browser storage used in a sealed-form route" "$hits"
fi

# 6. Functions: no console.log of request bodies (when firebase/functions exists).
if [[ -d "$ROOT/firebase/functions/src" ]]; then
    hits="$(grep -rEn 'console\.(log|info|debug)\([^)]*(req\.body|request\.data|\.body)' "$ROOT/firebase/functions/src" || true)"
    [[ -z "$hits" ]] || fail "request body logged in a function" "$hits"
fi

# 7. Privacy manifest (docs/store/app-privacy.md): it exists, it says no tracking, and every required-reason API
#    category the app's code uses is declared in it. A new use means a new NSPrivacyAccessedAPITypes entry, not a
#    silent submission rejection.
MANIFEST="$APP/SupportFiles/PrivacyInfo.xcprivacy"
if [[ ! -f "$MANIFEST" ]]; then
    fail "privacy manifest missing" "$MANIFEST"
else
    grep -A1 '<key>NSPrivacyTracking</key>' "$MANIFEST" | grep -q '<false/>' \
        || fail "privacy manifest must declare NSPrivacyTracking false" "$MANIFEST"
    # category|pattern of the APIs Apple lists for it (code only; comments may name them). A file's creation date
    # is matched by its keys (creationDateKey, [.creationDate], FileAttributeKey.creationDate), not by a bare
    # "creationDate": EventKit's EKCalendarItem.creationDate (W4's oldest calendar) is not a required-reason API.
    while IFS='|' read -r category pattern; do
        hits="$(grep -rEn "$pattern" "$APP" --include='*.swift' | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(//|\*|/\*)' || true)"
        if [[ -n "$hits" ]] && ! grep -q "$category" "$MANIFEST"; then
            fail "required-reason API used but $category is not in PrivacyInfo.xcprivacy" "$hits"
        fi
    done <<'EOF'
NSPrivacyAccessedAPICategoryUserDefaults|UserDefaults|@AppStorage
NSPrivacyAccessedAPICategoryFileTimestamp|creationDateKey|\[\.creationDate|FileAttributeKey\.creationDate|modificationDate|ModificationDate|attributesOfItem|getattrlist|fstat\(|lstat\(|[^a-z]stat\(
NSPrivacyAccessedAPICategoryDiskSpace|volumeAvailableCapacity|volumeTotalCapacity|systemFreeSize|systemSize|statfs|statvfs
NSPrivacyAccessedAPICategorySystemBootTime|systemUptime|mach_absolute_time
NSPrivacyAccessedAPICategoryActiveKeyboards|activeInputModes
EOF
fi

# 8. The data types the manifest declares are exactly the ones docs/store/app-privacy.md lists for App Store Connect
#    (its "manifest-collected-types" line), so the label the owner enters and the manifest never drift apart (ST-02).
ANSWERS="$ROOT/docs/store/app-privacy.md"
if [[ -f "$MANIFEST" && -f "$ANSWERS" ]]; then
    declared="$(grep -oE 'NSPrivacyCollectedDataType[A-Za-z]+</string>' "$MANIFEST" \
        | sed -E 's/NSPrivacyCollectedDataType//; s/<\/string>//' | grep -vE '^Purpose' | sort | xargs)"
    listed="$(grep -oE 'manifest-collected-types:[^-]*' "$ANSWERS" | sed 's/manifest-collected-types://' | xargs -n1 | sort | xargs)"
    if [[ -z "$listed" ]]; then
        fail "docs/store/app-privacy.md has no manifest-collected-types line" "$ANSWERS"
    elif [[ "$declared" != "$listed" ]]; then
        fail "PrivacyInfo.xcprivacy declares [$declared] but docs/store/app-privacy.md lists [$listed]" "$MANIFEST"
    fi
fi

if [[ "$failed" == 0 ]]; then
    echo "Privacy checks passed"
fi
exit "$failed"
