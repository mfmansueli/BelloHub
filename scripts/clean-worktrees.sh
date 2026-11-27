#!/usr/bin/env bash
# Frees disk the way Cue Studio does, without throwing anything important away:
#   1. every git worktree under .claude/worktrees whose branch is fully in the integration branch and has no
#      uncommitted change is removed (its build/ DerivedData goes with it; the branch itself stays);
#   2. the simulator clones that parallel UI tests leave (xcrun simctl --set testing delete all);
#   3. this checkout's build logs and result bundles older than a day.
# Anything not merged or not clean is kept and listed. Run it at the end of every round and whenever disk is low.
# Usage: scripts/clean-worktrees.sh [integration-branch] [--keep name ...] [--dry-run]   (default branch: flow-completeness)
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
base="flow-completeness"
dry=0
keep=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run) dry=1 ;;
        --keep) shift; keep+=("$1") ;;
        *) base="$1" ;;
    esac
    shift
done
run() { if [[ $dry -eq 1 ]]; then echo "  would run: $*"; else "$@"; fi; }
echo "free before: $(df -h / | awk 'NR==2 {print $4}')"
git -C "$ROOT" worktree list --porcelain | awk '/^worktree / {print $2}' | grep "/.claude/worktrees/" | while read -r wt; do
    name="$(basename "$wt")"
    for k in "${keep[@]:-}"; do [[ "$name" == "$k" ]] && { echo "kept  $name (asked)"; continue 2; }; done
    if [[ -n "$(git -C "$wt" status --porcelain --untracked-files=no)" ]]; then echo "KEPT  $name: uncommitted changes"; continue; fi
    ahead="$(git -C "$wt" rev-list --count "$base..HEAD")"
    if [[ "$ahead" != 0 ]]; then echo "KEPT  $name: $ahead commit(s) not in $base"; continue; fi
    run rm -rf "$wt/build"
    run git -C "$ROOT" worktree remove --force "$wt"
    echo "gone  $name"
done
run git -C "$ROOT" worktree prune
# Never under a running test: its clones would vanish mid-run (seen 2026-11-26 while R3 agents were testing).
if pgrep -x xcodebuild > /dev/null; then echo "kept  simulator test clones: an xcodebuild is running"; else run xcrun simctl --set testing delete all; fi
if [[ $dry -eq 0 ]]; then
    find "$ROOT/build/logs" -type f -mtime +0 -delete 2>/dev/null || true
    find "$ROOT/build/results" -maxdepth 1 -name "*.xcresult" -mtime +0 -exec rm -rf {} + 2>/dev/null || true
fi
echo "free after: $(df -h / | awk 'NR==2 {print $4}')"
