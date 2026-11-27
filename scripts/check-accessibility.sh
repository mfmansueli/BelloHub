#!/usr/bin/env bash
# Accessibility gate (docs/plans/accessibility-excellence.md section 4, "Lint and grep"). Run by test.sh fast and full.
# Fails when a screen file does something only some people can use:
#   reorder    .onMove (drag to reorder) without ReorderActions (Move up / Move down: WCAG 2.5.7, Switch Control, Dwell)
#   swipe      .swipeActions without a context menu or a named accessibility action doing the same
#              (.reorderActions counts: its long-press menu carries the row's actions before Move up / down)
#   toggle     a custom ToggleStyle in Screens/ (the system switch carries On/Off labels and its state)
#   sound      a sound API without a "visual twin:" comment saying what shows the same information
#   opacity    .opacity( on a text colour in Screens/ (CLAUDE.md section 5: only the Palette text tokens)
#   separator  an accessibility label built with "·" (VoiceOver says "dot"; SpokenLabel joins the parts)
# Files that broke a rule before the gate existed are listed in scripts/accessibility-baseline.txt with the slice that
# fixes them. A new offender fails; so does a listed one that no longer offends, so the list only shrinks.
#   scripts/check-accessibility.sh              the gate
#   scripts/check-accessibility.sh --self-test  proves each rule on a scratch copy
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="${ACCESSIBILITY_APP_DIR:-$ROOT/BelloHub}"
BASELINE="${ACCESSIBILITY_BASELINE:-$ROOT/scripts/accessibility-baseline.txt}"

# offenders: one "rule|path" line per file that breaks a rule, paths relative to the app folder's parent.
offenders() {
    local base
    base="$(dirname "$APP")"
    local file
    while IFS= read -r file; do
        grep -qE 'ReorderActions|\.reorderActions\(' "$file" || echo "reorder|${file#"$base"/}"
    done < <(grep -rl '\.onMove' "$APP" --include='*.swift' || true)
    while IFS= read -r file; do
        grep -qE '\.contextMenu|accessibilityAction\(named:|accessibilityActions|\.reorderActions\(' "$file" || echo "swipe|${file#"$base"/}"
    done < <(grep -rl '\.swipeActions' "$APP" --include='*.swift' || true)
    if [[ -d "$APP/Screens" ]]; then
        while IFS= read -r file; do
            echo "toggle|${file#"$base"/}"
        done < <(grep -rlE ':[[:space:]]*ToggleStyle([[:space:]]|\{|,)' "$APP/Screens" --include='*.swift' || true)
        while IFS= read -r file; do
            echo "opacity|${file#"$base"/}"
        done < <(grep -rlE 'foreground(Style|Color)\([^)]*\.opacity\(' "$APP/Screens" --include='*.swift' || true)
    fi
    while IFS= read -r file; do
        grep -q 'visual twin:' "$file" || echo "sound|${file#"$base"/}"
    done < <(grep -rlE 'AudioServicesPlay|AVAudioPlayer|AVAudioEngine' "$APP" --include='*.swift' || true)
    while IFS= read -r file; do
        echo "separator|${file#"$base"/}"
    done < <(grep -rlE 'accessibilityLabel\(Text\(verbatim:.*·' "$APP" --include='*.swift' || true)
}

# check: compares the offenders with the baseline; prints what is new and what is fixed.
check() {
    local found listed new fixed
    found="$(offenders | sort -u)"
    listed="$(grep -vE '^[[:space:]]*(#|$)' "$BASELINE" 2>/dev/null | cut -d'|' -f1,2 | sort -u || true)"
    new="$(comm -23 <(echo "$found" | sed '/^$/d') <(echo "$listed" | sed '/^$/d'))"
    fixed="$(comm -13 <(echo "$found" | sed '/^$/d') <(echo "$listed" | sed '/^$/d'))"
    local failed=0
    if [[ -n "$new" ]]; then
        echo "error: accessibility rules broken (see the header of scripts/check-accessibility.sh):" >&2
        echo "$new" | sed 's/^/  /' >&2
        failed=1
    fi
    if [[ -n "$fixed" ]]; then
        echo "error: fixed, so delete these lines from scripts/accessibility-baseline.txt:" >&2
        echo "$fixed" | sed 's/^/  /' >&2
        failed=1
    fi
    return "$failed"
}

self_test() {
    local scratch
    scratch="$(mktemp -d)"
    trap 'rm -rf "$scratch"' RETURN
    mkdir -p "$scratch/BelloHub/Screens/Sample"
    : > "$scratch/baseline.txt"
    local sample="$scratch/BelloHub/Screens/Sample/SampleView.swift"
    local saved_app="$APP" saved_baseline="$BASELINE"
    APP="$scratch/BelloHub"
    BASELINE="$scratch/baseline.txt"
    echo 'List { }.onMove { _, _ in }' > "$sample"
    if check 2> /dev/null; then echo "self-test: a drag-only reorder passed" >&2; return 1; fi
    echo 'List { }.onMove { _, _ in }.modifier(ReorderActions())' > "$sample"
    check 2> /dev/null || { echo "self-test: ReorderActions did not count" >&2; return 1; }
    echo 'List { }.onMove { _, _ in }.reorderActions(index: 0, count: 1) { _, _ in }' > "$sample"
    check 2> /dev/null || { echo "self-test: .reorderActions did not count" >&2; return 1; }
    echo 'Row().swipeActions { }' > "$sample"
    if check 2> /dev/null; then echo "self-test: a swipe without a twin passed" >&2; return 1; fi
    printf 'Row().swipeActions { }\n.contextMenu { }\n' > "$sample"
    check 2> /dev/null || { echo "self-test: the context menu twin did not count" >&2; return 1; }
    echo 'Text("a").foregroundStyle(Palette.ink.opacity(0.6))' > "$sample"
    if check 2> /dev/null; then echo "self-test: a text opacity passed" >&2; return 1; fi
    echo 'struct Pill: ToggleStyle { }' > "$sample"
    if check 2> /dev/null; then echo "self-test: a custom toggle style passed" >&2; return 1; fi
    echo 'let player = AVAudioPlayer()' > "$sample"
    if check 2> /dev/null; then echo "self-test: a sound with no visual twin passed" >&2; return 1; fi
    echo '.accessibilityLabel(Text(verbatim: "\(a) · \(b)"))' > "$sample"
    if check 2> /dev/null; then echo "self-test: a label with a dot passed" >&2; return 1; fi
    echo 'Text("ok")' > "$sample"
    echo "swipe|BelloHub/Screens/Sample/SampleView.swift|someone" > "$scratch/baseline.txt"
    if check 2> /dev/null; then echo "self-test: a fixed baseline line passed" >&2; return 1; fi
    : > "$scratch/baseline.txt"
    check 2> /dev/null || { echo "self-test: a clean file failed" >&2; return 1; }
    APP="$saved_app"
    BASELINE="$saved_baseline"
    echo "Accessibility gate self-test passed"
}

if [[ "${1:-}" == "--self-test" ]]; then
    self_test
    exit $?
fi
check
echo "Accessibility checks passed"
