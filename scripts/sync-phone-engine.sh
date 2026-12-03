#!/usr/bin/env bash
# Usage: scripts/sync-phone-engine.sh [--check | --check-copies]
# Builds the telephone engine (web/phone-engine: our rules + libphonenumber-js + Google's pinned metadata) and writes every
# copy of it: the iPhone bundle (BelloHub/Resources/Phone), the web's data files (web/public/phone) and index, the calling
# code lists (Swift, web, server) and the shared fixtures (Swift and server tests).
#   --check         rebuilds in memory and fails on drift; needs web/node_modules (scripts/test-web.sh runs it)
#   --check-copies  the cheap half for scripts/test.sh: the copies agree with each other, no build and no npm
# No network: the metadata is the saved XML, never a download. To update it, see docs/plans/phone/engine.md section 8.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

if [[ "${1:-}" == "--check-copies" ]]; then
    exec python3 - "$ROOT" <<'EOF'
import json, os, re, sys
root = sys.argv[1]
def read(path):
    with open(os.path.join(root, path), encoding="utf-8") as handle:
        return handle.read()
def fail(text):
    sys.exit(f"error: {text}. Run scripts/sync-phone-engine.sh and commit.")
source = read("web/phone-engine/src/versions.ts")
constant = lambda name: re.search(rf"export const {name} = '?([^';]+)'?;", source).group(1)
versions = {"engine": constant("ENGINE"), "metadata": constant("METADATA"), "rules": int(constant("RULES"))}
data = json.loads(read("BelloHub/Resources/Phone/phone-data.json"))
if data["versions"] != versions:
    fail("phone-data.json is of another version than web/phone-engine/src/versions.ts")
engine = read("BelloHub/Resources/Phone/phone-engine.js.txt")
if f'{versions["engine"]} (MIT), rules {versions["rules"]}, metadata {versions["metadata"]}' not in engine.splitlines()[0]:
    fail("phone-engine.js.txt is of another version than web/phone-engine/src/versions.ts")
fixtures = read("web/phone-engine/fixtures/phone-fixtures.json")
for copy in ("BelloHubTests/Resources/Phone/phone-fixtures.json", "firebase/functions/test/fixtures/phone-fixtures.json"):
    if read(copy) != fixtures:
        fail(f"{copy} differs from the fixtures")
if json.loads(fixtures)["metadata"] != versions["metadata"]:
    fail("the fixtures are of another metadata version")
notice = read("web/phone-engine/NOTICE")
for copy in ("BelloHub/Resources/Phone/phone-licenses.txt", "web/public/phone/licenses.txt"):
    if read(copy) != notice:
        fail(f"{copy} differs from web/phone-engine/NOTICE")
codes = sorted(list(data["index"]["codes"]) + data["index"]["nonGeographic"])
for copy in ("BelloHub/Models/Phone/PhoneCallingCodes.swift", "web/phone-engine/generated/callingCodes.generated.ts",
             "firebase/functions/src/lib/callingCodes.generated.ts"):
    if sorted(re.findall(r"[\"'](\d{1,3})[\"']", read(copy))) != codes or versions["metadata"] not in read(copy):
        fail(f"{copy} lists other calling codes")
folder = f'web/public/phone/{versions["metadata"]}-{versions["rules"]}'
for code, entry in data["codes"].items():
    path = os.path.join(folder, f"{code}.json")
    if not os.path.exists(os.path.join(root, path)) or json.loads(read(path)) != entry:
        fail(f"{path} differs from the iPhone data")
print("telephone engine: the copies agree")
EOF
fi

if [[ ! -d "$ROOT/web/node_modules/libphonenumber-js" ]]; then
    echo "error: run npm ci in web/ first" >&2
    exit 1
fi
cd "$ROOT/web"
exec npx tsx phone-engine/scripts/build-engine.ts "$@"
