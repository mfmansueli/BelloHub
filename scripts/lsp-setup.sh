#!/usr/bin/env bash
# Lets SourceKit-LSP (the editor's and Claude Code's diagnostics) read this checkout's real build. Without it every file
# is checked alone and reports the project's own types and the BelloHub module as missing ("Cannot find type ... in
# scope", "No such module 'BelloHub'"), which is noise, not a build error. Writes buildServer.json (local, ignored by git)
# pointing at build/DerivedData. Run it once per checkout or worktree; it builds first when there is no build yet.
# Needs: brew install xcode-build-server
source "$(dirname "$0")/lib.sh"

if ! command -v xcode-build-server > /dev/null; then
    echo "error: xcode-build-server is missing: brew install xcode-build-server" >&2
    exit 1
fi
if [[ ! -d "$DERIVED_DATA/Logs/Build" ]]; then
    "$ROOT/scripts/build.sh"
fi
cd "$ROOT"
xcode-build-server config -project BelloHub.xcodeproj -scheme BelloHub --build_root "$DERIVED_DATA"
echo "buildServer.json points at ${DERIVED_DATA#"$ROOT"/}; reopen the editor (or the session) to pick it up."
