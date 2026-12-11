#!/usr/bin/env bash
# Usage: scripts/test-web.sh [quick|full]   (default: full)
#        scripts/test-web.sh e2e <spec or playwright args...>
#   quick = install if needed, npm audit of the production dependencies, the telephone engine copies, lint, typecheck, i18n, contrast, privacy, readability (report), unit tests, build with the size budget and the shipped-files check
#   full  = quick, then the Playwright suite (Chromium, WebKit and the throttled low-end project)
#   e2e   = only the e2e build and the Playwright specs named (targeted runs while working; `quick` still gates)
#
# The client web app (web/) has its own toolchain (npm); this wrapper gives it the rules of the other scripts:
# only failures and a result line are printed, the full log goes to build/logs/, one Playwright run at a time per
# checkout (it owns a port and a browser pool). E2E_PORT picks the mock server's port when 4010 is busy.
source "$(dirname "$0")/lib.sh"

case "${1:-full}" in
    quick) mode="quick" ;;
    full) mode="full" ;;
    e2e) mode="e2e" ;;
    *)
        echo "usage: scripts/test-web.sh [quick|full] | e2e <spec...>" >&2
        exit 2
        ;;
esac
shift || true

WEB="$ROOT/web"
WEB_LOCK_DIR="$ROOT/build/.playwright.lock"
LOG="$LOG_DIR/test-web-$mode-$(date +%Y%m%d-%H%M%S).log"
: > "$LOG"
echo "Full log: ${LOG#"$ROOT"/}"

if ! command -v node > /dev/null 2>&1; then
    echo "error: node >= 22.18 is required (web/package.json engines)" >&2
    exit 1
fi

# SEC-34: what ships to clients (the production dependencies) has no high or critical advisory. Dev-only tools stay
# out of this gate (their findings are triaged in docs/flows/backlog.md SEC-34). It needs the package registry: a network
# failure is reported and skipped, a vulnerability fails the run (like scripts/test-firebase.sh).
production_audit() {
    local out
    if out="$(npm audit --omit=dev --audit-level=high 2>&1)"; then
        echo "$out"
        return 0
    fi
    if echo "$out" | grep -qiE 'ENOTFOUND|ECONNREFUSED|EAI_AGAIN|ETIMEDOUT|network'; then
        echo "warning: npm audit could not reach the registry; skipped"
        return 0
    fi
    echo "$out"
    return 1
}

# Prints the failing lines of a step's output, never the whole thing (a passing Playwright line starts with a tick).
failures() {
    grep -E '^\s*✘|^\s+[0-9]+\) \[|error|Error|FAIL|✖|[1-9][0-9]* problems?|not ok|over budget|failed' "$1" \
        | grep -vE '^\s*✓|0 problems|0 errors|no problems|errors="0"|Error Context:|test-results/' | head -40 || true
}

# step <name> <command...>: runs in web/, appends everything to the log, prints only failures.
step() {
    local name="$1"
    shift
    local out
    out="$(mktemp "${TMPDIR:-/tmp}/test-web.XXXXXX")"
    printf '\n===== %s =====\n' "$name" >> "$LOG"
    if (cd "$WEB" && "$@") > "$out" 2>&1; then
        cat "$out" >> "$LOG"
        rm -f "$out"
        return 0
    fi
    cat "$out" >> "$LOG"
    echo "** $name FAILED **"
    failures "$out"
    rm -f "$out"
    return 1
}

# Playwright owns a port and a browser pool: one run per checkout (the lock dies with the process).
acquire_playwright_lock() {
    mkdir -p "$ROOT/build"
    if ! mkdir "$WEB_LOCK_DIR" 2>/dev/null; then
        local pid
        pid="$(cat "$WEB_LOCK_DIR/pid" 2>/dev/null || true)"
        if [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null; then
            echo "error: another Playwright run is active in this checkout (pid $pid)" >&2
            exit 1
        fi
        rm -rf "$WEB_LOCK_DIR"
        mkdir "$WEB_LOCK_DIR"
    fi
    echo $$ > "$WEB_LOCK_DIR/pid"
    trap 'rm -rf "$WEB_LOCK_DIR"' EXIT
}

status=0

# Install only when something is missing: npm ci is slow and the lockfile is the truth.
if [[ ! -d "$WEB/node_modules" ]]; then
    step "npm ci" npm ci || exit 1
fi
# A no-op when the browsers are already in the Playwright cache.
if [[ "$mode" == "full" || "$mode" == "e2e" ]]; then
    step "playwright browsers" npx playwright install chromium webkit || exit 1
fi

# Targeted: the e2e build, then only the specs (and Playwright options) given.
if [[ "$mode" == "e2e" ]]; then
    acquire_playwright_lock
    step "e2e build" npm run build:e2e || exit 1
    if ! step "playwright" npx playwright test "$@"; then
        grep -E '^\s+[0-9]+\) \[' "$LOG" | tail -40 || true
        echo "** WEB TESTS FAILED (e2e) **"
        exit 1
    fi
    grep -E '^\s+[0-9]+ passed|^\s+[0-9]+ (failed|flaky|skipped)' "$LOG" | sed 's/^/  /' || true
    echo "** WEB TESTS SUCCEEDED (e2e) **"
    exit 0
fi
# The cross-implementation vectors are committed; the Python venv is only for regenerating them.
if [[ ! -d "$WEB/.venv" ]] && command -v python3 > /dev/null 2>&1; then
    (cd "$WEB" && python3 -m venv .venv && .venv/bin/pip install -q -r test/vectors/generate/requirements.txt) >> "$LOG" 2>&1 || echo "note: the Python venv for the vectors could not be created (optional; see web/test/vectors/generate/README.md)"
fi

step "npm audit (production dependencies)" production_audit || status=1
step "telephone engine copies" "$ROOT/scripts/sync-phone-engine.sh" --check || status=1
step "lint" npm run lint || status=1
step "typecheck" npm run typecheck || status=1
step "i18n" npm run i18n || status=1
step "contrast" npm run contrast || status=1
step "privacy" npm run privacy || status=1
# Report only (accessibility-excellence.md §2.5): the reading level of the client copy, for the copywriter.
step "readability" npm run readability || status=1
step "unit tests" npm test || status=1
step "build and size budget" npm run build || status=1

if [[ "$mode" == "full" && "$status" == 0 ]]; then
    acquire_playwright_lock
    # The e2e build is separate from the production one (its own API config); the mock serves it.
    step "e2e build" npm run build:e2e || status=1
    if [[ "$status" == 0 ]]; then
        if ! step "playwright" npx playwright test; then
            status=1
            # The failing tests, one per line, from the log of this step.
            grep -E '^\s+[0-9]+\) \[' "$LOG" | tail -40 || true
        fi
    fi
    # Lighthouse CI on the same build (performance >= 0.9 mobile, accessibility >= 0.95; web/lighthouserc.json). Without a
    # Chrome it prints the command for the owner and passes; LIGHTHOUSE=0 skips it on a slow machine.
    if [[ "$status" == 0 && "${LIGHTHOUSE:-1}" != 0 ]]; then
        step "lighthouse" npm run lighthouse || status=1
    fi
fi

# The measured numbers, so a passing run still says how far it is from the budgets (docs/10 section 1, S9 exit).
grep -E '^(ok|FAIL) +initial JavaScript|^lighthouse /|^(ok  |over) (pages|e-mails) ' "$LOG" | sed 's/^/  /' || true

if [[ "$status" == 0 ]]; then
    echo "** WEB TESTS SUCCEEDED ($mode) **"
else
    echo "** WEB TESTS FAILED ($mode) **"
fi
exit "$status"
