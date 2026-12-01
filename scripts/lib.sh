#!/usr/bin/env bash
# Shared by the other scripts. Source it, don't run it.
#
# Rules it enforces (see CLAUDE.md, section 7):
#  - one DerivedData per checkout, inside the repo (build/DerivedData)
#  - one xcodebuild at a time on this Mac: a run waits for the one already going (another session or worktree) instead
#    of competing with it for memory and cores (the CueStudio scripts measured a 3-minute build taking 29 that way)
#  - package checkouts shared by every checkout (~/Library/Caches/BelloHub/SourcePackages): Firebase is fetched once
#  - only errors, warnings and failures are printed; the full log goes to build/logs/, result bundles to build/results/
#  - no simulator is ever created by hand: an existing one is picked (parallel UI runs use xcodebuild's own clones and
#    delete them at the end, see scripts/test.sh)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DERIVED_DATA="$ROOT/build/DerivedData"
LOG_DIR="$ROOT/build/logs"
RESULTS_DIR="$ROOT/build/results"
SHARED="$HOME/Library/Caches/BelloHub"
PACKAGES="$SHARED/SourcePackages"
LOCK_DIR="$SHARED/xcodebuild.lock"
LAST_LOG=""
LOCK_HELD=0
BOOTED_SIMULATOR=""
CLONES_BEFORE=""

# Xcode's App Intents extractor prints "warning: Metadata extraction skipped" for every target of
# an app that doesn't use App Intents. It is log noise, not an Xcode issue, and no setting silences
# it (LM_FILTER_WARNINGS does not), so it is dropped here. Remove this once App Intents are adopted.
TOOL_NOISE='appintentsmetadataprocessor'

mkdir -p "$LOG_DIR" "$RESULTS_DIR" "$SHARED"

# Runs on every exit of a script that sourced this file: frees the Mac-wide lock and deletes the simulator clones a
# parallel test run made (only those: another project's run keeps its own).
cleanup() {
    if [[ -n "$CLONES_BEFORE" ]]; then
        python3 - "$CLONES_BEFORE" <<'PY' || true
import json, subprocess, sys
before = set(sys.argv[1].split(","))
listing = json.loads(subprocess.run(["xcrun", "simctl", "--set", "testing", "list", "devices", "-j"],
                                    capture_output=True, text=True).stdout or "{}")
for devices in listing.get("devices", {}).values():
    for device in devices:
        if device["udid"] not in before:
            subprocess.run(["xcrun", "simctl", "--set", "testing", "delete", device["udid"]], capture_output=True)
PY
    fi
    if [[ -n "$BOOTED_SIMULATOR" ]]; then xcrun simctl shutdown "$BOOTED_SIMULATOR" > /dev/null 2>&1 || true; fi
    if [[ "$LOCK_HELD" == 1 ]]; then rm -rf "$LOCK_DIR"; fi
}
trap cleanup EXIT

# remember_clones: records the simulator clones that exist now, so cleanup deletes only the ones this run adds.
remember_clones() {
    CLONES_BEFORE="$(xcrun simctl --set testing list devices -j 2>/dev/null | python3 -c '
import json, sys
data = json.load(sys.stdin) if sys.stdin.readable() else {}
print(",".join(d["udid"] for ds in data.get("devices", {}).values() for d in ds) or "none")' 2>/dev/null || echo none)"
}

# paired_iphone_udid [name or UDID]: the UDID of a paired physical iPhone (the first one when no name is given).
paired_iphone_udid() {
    local wanted="${1:-}" json
    json="$(mktemp)"
    xcrun devicectl list devices --json-output "$json" > /dev/null 2>&1
    local udid
    udid="$(WANTED="$wanted" python3 -I - "$json" <<'PY'
import json, os, sys
wanted = os.environ.get("WANTED", "").lower()
devices = json.load(open(sys.argv[1]))["result"]["devices"]
for d in devices:
    props, hw = d["deviceProperties"], d["hardwareProperties"]
    if hw.get("reality") != "physical" or hw.get("platform") != "iOS":
        continue
    if d["connectionProperties"].get("pairingState") != "paired":
        continue
    if not wanted or wanted in (hw["udid"].lower(), props["name"].lower()):
        print(hw["udid"])
        break
PY
)"
    rm -f "$json"
    if [[ -z "$udid" ]]; then
        echo "error: no paired iPhone found${wanted:+ matching '$wanted'}. Connect it and unlock it." >&2
        return 1
    fi
    echo "$udid"
}


# Prints the xcodebuild destination. Override with SIM_UDID, or SIM_NAME (default "iPhone 17").
# Among simulators with that name it picks the oldest runtime >= iOS 26, our minimum.
simulator_destination() {
    if [[ -n "${SIM_UDID:-}" ]]; then
        echo "platform=iOS Simulator,id=$SIM_UDID"
        return
    fi
    local udid
    export SIM_NAME="${SIM_NAME:-iPhone 17}"
    udid="$(xcrun simctl list devices available -j | python3 -c '
import json, os, sys
name = os.environ["SIM_NAME"]
found = []
for runtime, devices in json.load(sys.stdin)["devices"].items():
    if "iOS-" not in runtime:
        continue
    # Device-specific runtimes add a suffix (iOS-27-2-iPhone19-4): keep only the leading numeric parts.
    parts = runtime.split("iOS-")[1].split("-")
    numeric = []
    for part in parts:
        if not part.isdigit():
            break
        numeric.append(int(part))
    version = tuple(numeric)
    if version < (26, 0):
        continue
    found += [(version, d["udid"]) for d in devices if d["name"] == name]
if found:
    print(sorted(found)[0][1])
')"
    if [[ -z "$udid" ]]; then
        echo "error: no available '$SIM_NAME' simulator on iOS 26+. Set SIM_NAME or SIM_UDID." >&2
        exit 1
    fi
    echo "platform=iOS Simulator,id=$udid"
}

# settle_simulator <udid>: boots the simulator and waits until it is quiet, before a UI test touches it. Left to itself,
# xcodebuild boots a shut-down simulator and starts the tests at once, while the simulator's own services still take
# 300-600% CPU for about a minute (measured 2026-11-29: 5 s to "booted", ~60 s more to go quiet). In that minute UIKit's
# system gesture gate times out on a tap and the tap is lost: the first UI test of a run saw a menu item that never fired
# (CalendarUITests testABlockIsListedOpenedAndRemoved, 4 of 11 runs on a fresh boot, 0 of 8 on a quiet simulator).
# Quiet = this simulator's processes under 50% CPU for three samples in a row, two seconds apart; at most 180 s.
# A simulator this run booted is shut down when it ends (cleanup), as xcodebuild does with the ones it boots.
settle_simulator() {
    local udid="$1" state quiet=0 started=$SECONDS cpu
    state="$(xcrun simctl list devices | grep -F "$udid" || true)"
    if [[ "$state" != *"(Booted)"* ]]; then
        xcrun simctl boot "$udid" > /dev/null 2>&1 || true
        BOOTED_SIMULATOR="$udid"
        echo "Booting the simulator and waiting for it to go quiet (about a minute)..."
    fi
    xcrun simctl bootstatus "$udid" -b > /dev/null 2>&1 || true
    while true; do
        cpu="$(simulator_cpu "$udid")"
        if (( cpu < 50 )); then quiet=$((quiet + 1)); else quiet=0; fi
        (( quiet >= 3 || SECONDS - started >= 180 )) && break
        sleep 2
    done
}

# simulator_cpu <udid>: the CPU percentage of the processes of that simulator (everything under its launchd_sim).
simulator_cpu() {
    ps -A -o pid=,ppid=,%cpu=,command= | python3 -I -c '
import sys
udid = sys.argv[1]
rows, root = [], None
for line in sys.stdin:
    parts = line.split(None, 3)
    if len(parts) < 4:
        continue
    pid, ppid, cpu, command = int(parts[0]), int(parts[1]), float(parts[2]), parts[3]
    rows.append((pid, ppid, cpu))
    if command.startswith("launchd_sim") and f"/Devices/{udid}/" in command:
        root = pid
inside, total, grew = {root}, 0.0, True
while grew:
    grew = False
    for pid, ppid, _ in rows:
        if ppid in inside and pid not in inside:
            inside.add(pid)
            grew = True
print(int(sum(cpu for pid, _, cpu in rows if pid in inside and pid != root)) if root else 0)
' "$1"
}

# acquire_lock: takes the Mac-wide xcodebuild lock for the rest of this script, waiting while another checkout holds it.
acquire_lock() {
    [[ "$LOCK_HELD" == 1 ]] && return
    local told=0 pid owner
    until mkdir "$LOCK_DIR" 2>/dev/null; do
        pid="$(cat "$LOCK_DIR/pid" 2>/dev/null || true)"
        owner="$(cat "$LOCK_DIR/root" 2>/dev/null || true)"
        if [[ -n "$pid" ]] && ! kill -0 "$pid" 2>/dev/null; then
            rm -rf "$LOCK_DIR"
            continue
        fi
        if [[ "$told" == 0 ]]; then
            echo "Another xcodebuild is running on this Mac (pid ${pid:-?}, ${owner:-another checkout}): waiting for it..."
            told=1
        fi
        sleep 5
    done
    echo $$ > "$LOCK_DIR/pid"
    echo "$ROOT" > "$LOCK_DIR/root"
    LOCK_HELD=1
}

# run_xcodebuild <log-name> <xcodebuild arguments...>
# Sets LAST_LOG to the full log and returns xcodebuild's exit status.
#
# Xcode 27 sometimes keeps `xcodebuild test` alive for minutes after the tests have finished (nothing is
# running; the process sits idle). A watchdog stops it once the log shows the test run is complete and has not
# grown for 30 seconds, and takes the verdict from the log, so a finished run never blocks the next one.
# The filtered summary is printed when the run ends; while it runs, test-progress.py reports the count and the ETA.
run_xcodebuild() {
    local name="$1"
    shift
    acquire_lock
    LAST_LOG="$LOG_DIR/$name-$(date +%Y%m%d-%H%M%S).log"
    echo "Full log: ${LAST_LOG#"$ROOT"/}"
    : > "$LAST_LOG"

    xcodebuild "$@" \
        -project "$ROOT/BelloHub.xcodeproj" \
        -derivedDataPath "$DERIVED_DATA" \
        -clonedSourcePackagesDirPath "$PACKAGES" > "$LAST_LOG" 2>&1 &
    local build_pid=$!
    # Live progress (SPD-1): how many tests will run and the time they took last; then build/logs/progress.txt every
    # 15 s and a line here every 5 minutes ("<done>/<total> tests, <failed> failed, elapsed, ETA").
    local progress="$ROOT/scripts/test-progress.py"
    python3 "$progress" start "$LAST_LOG" "$@" || true
    local next_note=$((SECONDS + 15)) next_line=$((SECONDS + 300))

    local last_size=-1 idle_since=$SECONDS size hung=0
    while kill -0 "$build_pid" 2>/dev/null; do
        if (( SECONDS >= next_note )); then
            if (( SECONDS >= next_line )); then
                python3 "$progress" update "$LAST_LOG" --print || true
                next_line=$((SECONDS + 300))
            else
                python3 "$progress" update "$LAST_LOG" || true
            fi
            next_note=$((SECONDS + 15))
        fi
        size="$(wc -c < "$LAST_LOG" | tr -d ' ')"
        if [[ "$size" != "$last_size" ]]; then
            last_size="$size"
            idle_since=$SECONDS
        elif (( SECONDS - idle_since >= $(idle_limit "$LAST_LOG") )) && test_run_finished "$LAST_LOG"; then
            hung=1
            kill "$build_pid" 2>/dev/null || true
            break
        fi
        sleep 1
    done

    local status=0
    wait "$build_pid" 2>/dev/null || status=$?
    python3 "$progress" record "$LAST_LOG" || true
    if [[ "$hung" == 1 ]]; then
        # A Swift Testing test that started and never ended (a stuck await) is a failure, not a quiet success (QA-01).
        local started ended
        # grep -o: parallel output interleaves lines and prefixes some with a zero-width space.
        started="$(grep -oE '◇ Test "' "$LAST_LOG" | wc -l | tr -d ' ')"
        ended="$(grep -oE '(✔|✘|➜) Test "' "$LAST_LOG" | wc -l | tr -d ' ')"
        if grep -qE '✘ Test run|Test Case .* failed|\*\* TEST FAILED \*\*' "$LAST_LOG"; then
            status=1
            echo "** TEST FAILED ** (xcodebuild did not exit after the run; stopped by the watchdog)"
        elif (( started > ended )); then
            status=1
            echo "** TEST FAILED ** ($((started - ended)) test(s) started and never ended; stopped by the watchdog)"
        else
            status=0
            echo "** TEST SUCCEEDED ** (xcodebuild did not exit after the run; stopped by the watchdog)"
        fi
    fi
    # Only errors, warnings and results are printed; the full log stays in build/logs/.
    { grep -E '(error|warning):|\*\* [A-Z ]+ \*\*|Test Case .* failed|✘' "$LAST_LOG" | grep -v "$TOOL_NOISE" || true; }
    return "$status"
}

# test_run_finished <log>: true when Swift Testing or XCTest has printed its final summary.
# idle_limit <log>: how long a quiet log means a finished run is hanging. XCTest prints "Selected tests passed" before
# Swift Testing starts, so while Swift Testing tests are still running (started, no "Test run with" line) the quiet can
# be a long silent test (a snapshot sweep draws for 30 s and more under load; SNAP-1) and gets 5 minutes, which still
# stops a stuck await (QA-01).
idle_limit() {
    if grep -q "◇ Test run started" "$1" && ! grep -qE "(✔|✘) Test run with [0-9]+ tests?" "$1"; then
        echo 300
    else
        echo 30
    fi
}

test_run_finished() {
    grep -qE "^(✔|✘) Test run with [0-9]+ tests?|^Test Suite '(All|Selected) tests' (passed|failed)" "$1"
}

# real_warnings <log>: the warnings in a full log, minus the known tool noise.
real_warnings() {
    grep -E 'warning:' "$1" | grep -v "$TOOL_NOISE" || true
}

# summarize <xcresult>: one line of counts and every failure with its message, read from the result bundle (the log's
# own lines can hide a failure among thousands of passing ones).
summarize() {
    [[ -d "$1" ]] || return 0
    xcrun xcresulttool get test-results summary --path "$1" 2>/dev/null | python3 -c '
import json, sys
d = json.load(sys.stdin)
seconds = d.get("finishTime", 0) - d.get("startTime", 0)
print("Result: %s: %d passed, %d failed, %d skipped, %d expected failures in %.0f s" % (
    d.get("result"), d.get("passedTests", 0), d.get("failedTests", 0), d.get("skippedTests", 0),
    d.get("expectedFailures", 0), seconds))
for failure in d.get("testFailures", []):
    print("  failed: " + (failure.get("testIdentifierString") or failure.get("testName") or "?"))
    print("    " + failure.get("failureText", "").replace("\n", "\n    "))
' || true
    echo "Result bundle: ${1#"$ROOT"/}"
    # Keep the ten newest bundles: they are large.
    ls -1dt "$RESULTS_DIR"/*.xcresult 2>/dev/null | tail -n +11 | while read -r old; do rm -rf "$old"; done
}

# relaunches <log>: fails when a test process crashed or ran past its time allowance in the middle of a run. Xcode then
# kills the whole process and says "Restarting after unexpected exit, crash, or test timeout"; the tests still waiting
# in it may never run and be counted nowhere (the CueStudio scripts lost a third of their unit tests that way for two
# weeks, under a summary with one failure). A UI test stopped by a failure (continueAfterFailure = false, a tap on an
# element that is not there) also makes Xcode start a new runner on that clone, without that line: every test still runs
# and is counted, so that one is only reported (SPD-1: the Full run of 2026-11-27 had 4 of them and all 271 tests ran).
relaunches() {
    [[ -f "$1" ]] || return 0
    python3 - "$1" <<'PY'
import re, sys
last_test = {}
restarts_after_failure = []
crashes = 0
for line in open(sys.argv[1], errors="replace"):
    if "Restarting after unexpected exit, crash, or test timeout" in line:
        crashes += 1
    for name, pid in re.findall(r" on '(.+?) \((\d+)\)'", line):
        before = last_test.get(name)
        if before and before[0] != pid:
            restarts_after_failure.append((name, before[1], before[2]))
        case = re.search(r"Test case '(.+?)' (passed|failed|skipped)", line)
        last_test[name] = (pid, case.group(1), case.group(2)) if case else (pid, *(before[1:] if before else ("?", "?")))
for name, test, result in restarts_after_failure:
    if result == "failed":
        print("note: %s started a new test runner after %s stopped on a failure; no test was lost." % (name, test))
    else:
        print("warning: %s started a new test runner after %s %s; check that every test is in the counts." % (name, test, result))
if crashes:
    print("error: a test process crashed or ran past its time allowance %d time(s) and Xcode killed it." % crashes)
    print("  Tests waiting in it may never have run and are not in the counts above. Find the test in the log and fix it.")
sys.exit(1 if crashes else 0)
PY
}
