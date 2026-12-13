#!/usr/bin/env bash
# Usage: scripts/test.sh [fast|smoke|ui|full|audit|snapshots [Suite...]|only <id>...|device [iPhone [id...]]] [--no-build] [--repeat N] [--parallel N] [--sheets]   (default: full)
#   fast   unit tests only (test plan Fast): the everyday run while working
#   snapshots  the component snapshot suites (every *SnapshotTests, or the ones named) over the full sweep: 14
#          localizations x 3 themes x 3 text sizes x 3 widths; --sheets also writes one review sheet per component
#          under build/snapshots/ (docs/13-TESTING-QUALITY.md, "Component snapshots")
#   smoke  one UI test per flow (test plan UISmoke): the everyday UI check
#   ui     every functional UI test of the Full plan, spread over 2 simulator clones
#   full   unit + functional UI tests (test plan Full): the unit tests on one simulator, then the UI tests on 2 clones
#          without building again (the CueStudio scripts measured the UI part going from ~113 to ~45 minutes with two clones)
#   audit  the heavy suites (test plan Audit: the *AuditUITests, CommonTasksAccessibility, LargerText, the localization
#          screenshots, the iPad pass, the long-press reorder) on 2 clones; once at the end of a wave, never per slice
#   only   chosen tests, one build and one simulator boot for all of them; ids of the Audit plan run with it:
#          scripts/test.sh only BelloHubTests/RootViewModelTests BelloHubUITests/OnboardingUITests/testWelcome
#   device DeviceCheckUITests on a real iPhone (name or UDID; default the first paired one), on her own signed-in
#          workspace, with a screenshot of every screen in the result bundle; --writes also adds one test client
#          and one visit. The phone must be unlocked; Face ID opens the app (or turn the lock off for the run).
#          Test ids after the iPhone run those instead: scripts/test.sh device "<iPhone>" BelloHubUITests/ContactsImportUITests
# Flags after the mode: --no-build reuses the last build (test-without-building); --repeat N runs until a failure, at
# most N times (to chase a flaky test); --parallel N spreads the test classes over N clones (1 = one simulator).
# The clones a run makes are deleted when it ends. ONLY_TESTING=a,b narrows any mode, as before.
# Every run writes a result bundle to build/results/ and prints its counts and each failure with its message.
source "$(dirname "$0")/lib.sh"

usage() {
    sed -n '2,20p' "$0" >&2
    exit 2
}

mode="${1:-full}"
[[ $# -gt 0 ]] && shift
action="test"
workers=""
ids=()
extra=()
repeat_flags=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-build) action="test-without-building" ;;
        --repeat)
            [[ $# -ge 2 ]] || usage
            repeat_flags+=(-test-iterations "$2" -run-tests-until-failure)
            shift
            ;;
        --writes) export TEST_RUNNER_BELLO_DEVICE_WRITES=1 ;;
        --sheets) export TEST_RUNNER_BELLO_SNAPSHOT_SHEETS=1 ;;
        --parallel)
            [[ $# -ge 2 ]] || usage
            workers="$2"
            shift
            ;;
        -*) usage ;;
        *) ids+=("$1") ;;
    esac
    shift
done
extra+=(${repeat_flags[@]+"${repeat_flags[@]}"})

case "$mode" in
    fast) plan="Fast" ;;
    snapshots) plan="Fast" ;;
    smoke) plan="UISmoke" ;;
    ui | full | only | device) plan="Full" ;;
    audit) plan="Audit" ;;
    *) usage ;;
esac
case "$mode" in ui | full | audit) workers="${workers:-2}" ;; esac
# `only` sends each id to the plan that holds it: the Full plan skips the Audit plan's tests, and -only-testing cannot
# bring a skipped test back, so an audit id run with Full would run nothing and pass.
audit_ids=()
if [[ "$mode" == only ]]; then
    [[ ${#ids[@]} -gt 0 ]] || usage
    in_audit="$(python3 - "$ROOT/Config/TestPlans/Audit.xctestplan" "${ids[@]}" <<'PY'
import json, sys
selected = set()
for entry in json.load(open(sys.argv[1]))["testTargets"]:
    selected.update(t.replace("()", "") for t in entry.get("selectedTests", []))
for test_id in sys.argv[2:]:
    parts = test_id.replace("()", "").split("/")
    print("1" if len(parts) > 1 and (parts[1] in selected or "/".join(parts[1:3]) in selected) else "0")
PY
)"
    flags=()
    while IFS= read -r flag; do flags+=("$flag"); done <<< "$in_audit"
    for index in "${!ids[@]}"; do
        if [[ "${flags[$index]}" == 1 ]]; then audit_ids+=(-only-testing:"${ids[$index]}")
        else extra+=(-only-testing:"${ids[$index]}"); fi
    done
fi
# snapshots: every component snapshot suite (or the named ones) over the full sweep (ComponentSnapshot, SnapshotSweep).
if [[ "$mode" == snapshots ]]; then
    export TEST_RUNNER_BELLO_SNAPSHOT_SWEEP=full
    if [[ ${#ids[@]} -eq 0 ]]; then
        while IFS= read -r suite; do ids+=("$suite"); done < <(
            find "$ROOT/BelloHubTests" -name '*SnapshotTests.swift' -exec basename {} .swift \; | sort
        )
    fi
    for suite in "${ids[@]}"; do extra+=(-only-testing:"BelloHubTests/${suite#BelloHubTests/}"); done
fi
if [[ -n "${ONLY_TESTING:-}" ]]; then
    IFS=',' read -r -a only_list <<< "$ONLY_TESTING"
    for item in "${only_list[@]}"; do extra+=(-only-testing:"$item"); done
fi

# The cheap gates (strings, privacy, legal drafts, their bundled copies, profession and health form catalogs) run
# before the simulator does (docs/13-TESTING-QUALITY.md). They only read the repo, so they run side by side and the run
# waits for all of them (W7c, 2026-12-12: 140 s one after another on a busy Mac, 76 s together). A failing gate prints
# its own messages and stops the run, as before.
if [[ "$mode" == fast || "$mode" == full ]]; then
    gates=(
        "check-strings.sh --self-test" "check-strings.sh --final" "check-localization-sources.sh --self-test"
        "check-localization-sources.sh" "import-strings.sh --self-test" "check-privacy.sh"
        "check-accessibility.sh --self-test" "check-accessibility.sh" "check-backend-config.sh" "check-legal-status.sh"
        "check-legal-resources.sh" "check-server-contract.sh" "sync-phone-engine.sh --check-copies"
        "check-professions.sh" "check-health-forms.sh" "check-form-templates.sh"
    )
    gate_pids=()
    for gate in "${gates[@]}"; do
        read -r -a gate_words <<< "$gate"
        "$ROOT/scripts/${gate_words[0]}" "${gate_words[@]:1}" > /dev/null &
        gate_pids+=("$!")
    done
    for index in "${!gate_pids[@]}"; do
        wait "${gate_pids[$index]}" || { echo "error: scripts/${gates[$index]} failed" >&2; exit 1; }
    done
fi


# The server suites (firebase/functions) need Java and the Firebase emulators and take minutes, so they never run by
# default and the iOS plans stay fast. Opt in with RUN_FIREBASE=1, or run scripts/test-firebase.sh directly.
if [[ "${RUN_FIREBASE:-0}" == "1" ]]; then
    "$ROOT/scripts/test-firebase.sh" all
fi

# Assigned on its own line so a missing simulator stops the script (set -e ignores $(...) in arguments).
if [[ "$mode" == device ]]; then
    udid="$(paired_iphone_udid "${ids[0]:-}")"
    device_tests=("${ids[@]:1}")
    [[ ${#device_tests[@]} -gt 0 ]] || device_tests=(BelloHubUITests/DeviceCheckUITests)
    ids=()
    destination="platform=iOS,id=$udid"
    for id in "${device_tests[@]}"; do extra+=(-only-testing:"$id"); done
    extra+=(-allowProvisioningUpdates)
else
    destination="$(simulator_destination)"
fi

# A test past its allowance fails at once; without `never` xcodebuild then spends up to 10 minutes on a sysdiagnose.
diagnostics=(-collect-test-diagnostics "${TEST_DIAGNOSTICS:-never}")
parallel=()
if [[ -n "$workers" && "$workers" -gt 1 ]]; then
    parallel=(-parallel-testing-enabled YES -parallel-testing-worker-count "$workers")
    # Clones left by an earlier run (another project's, or one that was stopped) are reused by xcodebuild with their
    # old apps and state, and one of them failed to start its runner ("Timed out waiting for AX loaded notification",
    # W8 audit, 2026-12-13): xcodebuild drops that worker for the whole run, so the run went on one clone. With no
    # xcodebuild running, every clone is stale: delete them so this run boots fresh ones.
    if ! pgrep -x xcodebuild > /dev/null; then xcrun simctl --set testing delete all > /dev/null 2>&1 || true; fi
    remember_clones
fi

status=0
stamp="$(date +%Y%m%d-%H%M%S)"

# run_tests <name> <action> <xcodebuild arguments...>: one xcodebuild run with its result bundle, summary and relaunch check.
run_tests() {
    local name="$1" what="$2"
    shift 2
    local bundle="$RESULTS_DIR/$name-$stamp.xcresult"
    # One simulator: booted and quiet first (settle_simulator), under the lock so no other run shuts it down meanwhile.
    # Clones are copied from a shut-down simulator, so a parallel run leaves the booting to xcodebuild.
    if [[ "$mode" != device && ${#parallel[@]} -eq 0 ]]; then
        acquire_lock
        settle_simulator "${destination##*id=}"
    fi
    run_xcodebuild "$name" "$what" -scheme BelloHub -testPlan "$plan" -destination "$destination" \
        "${diagnostics[@]}" -resultBundlePath "$bundle" "$@" || status=1
    summarize "$bundle"
    relaunches "$LAST_LOG" || status=1
}

if [[ "$mode" == full && ${#parallel[@]} -gt 0 ]]; then
    # The unit tests first, on one simulator (they already run side by side in their process); beside the UI clones they
    # overload the Mac and run past their time allowances. Then the UI tests on the clones, without building again.
    run_tests "test-Full-unit" "$action" -only-testing:BelloHubTests ${extra[@]+"${extra[@]}"}
    run_tests "test-Full-ui" test-without-building -only-testing:BelloHubUITests "${parallel[@]}" ${extra[@]+"${extra[@]}"}
    exit "$status"
fi

if [[ "$mode" == only && ${#audit_ids[@]} -gt 0 ]]; then
    # Audit ids alone run with the Audit plan; mixed with others, the others first, then the audit ones without building.
    if [[ ${#extra[@]} -eq ${#repeat_flags[@]} ]]; then
        plan="Audit"
        run_tests "test-$plan" "$action" ${parallel[@]+"${parallel[@]}"} "${audit_ids[@]}" ${extra[@]+"${extra[@]}"}
        exit "$status"
    fi
    run_tests "test-$plan" "$action" ${parallel[@]+"${parallel[@]}"} "${extra[@]}"
    plan="Audit"
    run_tests "test-$plan" test-without-building ${parallel[@]+"${parallel[@]}"} "${audit_ids[@]}" ${repeat_flags[@]+"${repeat_flags[@]}"}
    exit "$status"
fi
if [[ "$mode" == ui ]]; then extra+=(-only-testing:BelloHubUITests); fi
run_tests "test-$plan" "$action" ${parallel[@]+"${parallel[@]}"} ${extra[@]+"${extra[@]}"}
exit "$status"
