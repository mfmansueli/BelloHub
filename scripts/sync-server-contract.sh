#!/usr/bin/env bash
# Usage: scripts/sync-server-contract.sh [--check]
# Copies what the app's tests check against into the test bundle (BelloHubTests/Resources/ServerContract/):
# the backend's published schemas (firebase/functions/contracts/schemas.json) for the request-shape tests, and the
# sealed-mailbox vectors the web and the backend share (web/test/vectors/inbox-v1.json) for the HPKE suite test, and
# what the page's own code sealed (web/test/vectors/js-sealed.json) for the opener and payload readers, and the push
# alert keys the server sends (firebase/functions/contracts/push-keys.json) for the string-catalog test, the limits
# the app also promises her (firebase/functions/contracts/limits.json: the 365-day address redirect) for SharedLimitsTests,
# and the check-in page's option words in every localization (from web/src/i18n, JOURNEY-12) for the check-in card test,
# and the StoreKit configuration the app runs with (Config/BelloHub.storekit, into BelloHubTests/Resources/StoreKit/)
# for the SKTestSession tests of StoreKitSubscriptionProvider (QA-01).
# --check fails on drift.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/BelloHubTests/Resources/ServerContract"
PAIRS=(
    "$ROOT/firebase/functions/contracts/schemas.json:$DEST/schemas.json"
    "$ROOT/web/test/vectors/inbox-v1.json:$DEST/inbox-v1.json"
    "$ROOT/web/test/vectors/js-sealed.json:$DEST/js-sealed.json"
    "$ROOT/firebase/functions/contracts/push-keys.json:$DEST/push-keys.json"
    "$ROOT/firebase/functions/contracts/limits.json:$DEST/limits.json"
    "$ROOT/Config/BelloHub.storekit:$ROOT/BelloHubTests/Resources/StoreKit/BelloHub.storekit"
)
# The four feelings of the check-in page (cl5.*) in each web catalog, as one small JSON: the simulator cannot read the
# source tree, so the test reads this copy.
checkin_words() {
    python3 - "$ROOT/web/src/i18n" <<'EOF'
import json, os, sys
root = sys.argv[1]
keys = ["cl5.good", "cl5.okay", "cl5.irritated", "cl5.reaction"]
out = {}
for name in sorted(os.listdir(root)):
    if name.endswith(".json"):
        with open(os.path.join(root, name), encoding="utf-8") as handle:
            data = json.load(handle)
        out[name[:-5]] = {key: data[key] for key in keys if isinstance(data.get(key), str)}
print(json.dumps(out, ensure_ascii=False, indent=1, sort_keys=True))
EOF
}
if [[ "${1:-}" == "--check" ]]; then
    for pair in "${PAIRS[@]}"; do
        source="${pair%%:*}"; copy="${pair##*:}"
        if ! cmp -s "$source" "$copy"; then
            echo "error: $copy differs from $source. Run scripts/sync-server-contract.sh and commit." >&2
            exit 1
        fi
    done
    if ! cmp -s <(checkin_words) "$DEST/checkin-words.json"; then
        echo "error: $DEST/checkin-words.json differs from web/src/i18n. Run scripts/sync-server-contract.sh and commit." >&2
        exit 1
    fi
    echo "server contract, mailbox vectors and StoreKit configuration in the test bundle match their sources"
    exit 0
fi
mkdir -p "$DEST"
for pair in "${PAIRS[@]}"; do
    mkdir -p "$(dirname "${pair##*:}")"
    cp "${pair%%:*}" "${pair##*:}"
done
checkin_words > "$DEST/checkin-words.json"
echo "copied the server contract, the mailbox vectors and the StoreKit configuration into the test bundle"
