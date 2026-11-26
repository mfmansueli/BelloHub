#!/usr/bin/env bash
# Usage: scripts/test.sh [fast|smoke|ui|full|only <id>...|device [iPhone [id...]]] [--no-build] [--repeat N] [--parallel N]   (default: full)
#   fast   unit tests only (test plan Fast): the everyday run while working
#   smoke  one UI test per flow (test plan UISmoke): the everyday UI check
#   ui     every UI test of the Full plan, spread over 2 simulator clones
#   full   everything (test plan Full): the unit tests on one simulator, then the UI tests on 2 clones without building
#          again (the CueStudio scripts measured the UI part going from ~113 to ~45 minutes with two clones)
#   only   chosen tests, one build and one simulator boot for all of them:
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
    sed -n '2,15p' "$0" >&2
    exit 2
}

mode="${1:-full}"
[[ $# -gt 0 ]] && shift
action="test"
workers=""
ids=()
extra=()
while [[ $# -gt 0 ]]; do
    case "$1" in
        --no-build) action="test-without-building" ;;
        --repeat)
            [[ $# -ge 2 ]] || usage
            extra+=(-test-iterations "$2" -run-tests-until-failure)
            shift
            ;;
        --writes) export TEST_RUNNER_BELLO_DEVICE_WRITES=1 ;;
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

case "$mode" in
    fast) plan="Fast" ;;
    smoke) plan="UISmoke" ;;
    ui | full | only | device) plan="Full" ;;
    *) usage ;;
esac
case "$mode" in ui | full) workers="${workers:-2}" ;; esac
if [[ "$mode" == only ]]; then
    [[ ${#ids[@]} -gt 0 ]] || usage
    for id in "${ids[@]}"; do extra+=(-only-testing:"$id"); done
fi
if [[ -n "${ONLY_TESTING:-}" ]]; then
    IFS=',' read -r -a only_list <<< "$ONLY_TESTING"
    for item in "${only_list[@]}"; do extra+=(-only-testing:"$item"); done
fi

# The cheap gates (strings, privacy, legal drafts, their bundled copies, profession and health form catalogs) run
# before the simulator does (docs/13-TESTING-QUALITY.md).
if [[ "$mode" == fast || "$mode" == full ]]; then
    "$ROOT/scripts/check-strings.sh" --self-test > /dev/null
    "$ROOT/scripts/check-strings.sh" --final > /dev/null
    "$ROOT/scripts/check-localization-sources.sh" --self-test > /dev/null
    "$ROOT/scripts/check-localization-sources.sh" > /dev/null
    "$ROOT/scripts/import-strings.sh" --self-test > /dev/null
    "$ROOT/scripts/check-privacy.sh" > /dev/null
    "$ROOT/scripts/check-accessibility.sh" --self-test > /dev/null
    "$ROOT/scripts/check-accessibility.sh" > /dev/null
    "$ROOT/scripts/check-backend-config.sh" > /dev/null
    "$ROOT/scripts/check-legal-status.sh" > /dev/null
    "$ROOT/scripts/check-legal-resources.sh" > /dev/null
    "$ROOT/scripts/check-server-contract.sh" > /dev/null
    "$ROOT/scripts/check-professions.sh" > /dev/null
    "$ROOT/scripts/check-health-forms.sh" > /dev/null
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
    remember_clones
fi

status=0
stamp="$(date +%Y%m%d-%H%M%S)"

# run_tests <name> <action> <xcodebuild arguments...>: one xcodebuild run with its result bundle, summary and relaunch check.
run_tests() {
    local name="$1" what="$2"
    shift 2
    local bundle="$RESULTS_DIR/$name-$stamp.xcresult"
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

if [[ "$mode" == ui ]]; then extra+=(-only-testing:BelloHubUITests); fi
run_tests "test-$plan" "$action" ${parallel[@]+"${parallel[@]}"} ${extra[@]+"${extra[@]}"}
exit "$status"
