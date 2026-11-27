#!/usr/bin/env python3
"""Live progress of a test run, for scripts/lib.sh run_xcodebuild (SPD-1).

  test-progress.py start <log> <xcodebuild arguments...>
      Works out which tests the run selects (the test plan, -only-testing, -skip-testing), prints how many will run and
      the time the last runs of those tests took, and keeps that next to the log (<log>.progress.json).
  test-progress.py update <log> [--print]
      Counts the tests done and failed so far in the log and writes build/logs/progress.txt:
      "<done>/<total> tests, <failed> failed, <elapsed> elapsed, ETA <time>". --print also prints the line.
  test-progress.py record <log>
      After the run: keeps each test's duration in build/logs/durations.json for the next estimate.

The total comes from the sources (one `func test...` of an XCTestCase file is one test, one `@Test` is one Swift Testing
test, parameterized or not, as the log reports it), so it is an estimate when a test is skipped at run time.
"""
import glob
import json
import os
import re
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LOGS = os.path.join(ROOT, "build", "logs")
DURATIONS = os.path.join(LOGS, "durations.json")
PROGRESS = os.path.join(LOGS, "progress.txt")
BASELINE = os.path.join(ROOT, "Config", "TestPlans", "durations-baseline.json")

XCTEST_DONE = re.compile(r"Test [Cc]ase '(?:-\[\w+\.(\w+) (\w+)\]|(\w+)\.(\w+)\(\))' (passed|failed|skipped)"
                         r"(?: on '[^']*')? \(([\d.]+) seconds\)")
SWIFT_DONE = re.compile(r"(✔|✘|➜) Test (?!run with)")
SWIFT_RUN = re.compile(r"(✔|✘) Test run with \d+ tests? .*after ([\d.]+) seconds")


def read_json(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def write_json(path, value):
    with open(path, "w", encoding="utf-8") as handle:
        json.dump(value, handle, indent=0, sort_keys=True)


def lines(path):
    with open(path, encoding="utf-8", errors="replace") as handle:
        yield from handle


def durations():
    """The last measured duration of each UI test and of the unit run: build/logs/durations.json, written after every
    run of this checkout, or the baseline committed with the plans (the Full run of 2026-11-27) until there is one."""
    for path in (DURATIONS, BASELINE):
        if os.path.exists(path):
            return read_json(path), path == DURATIONS
    return {}, False


def scan(target):
    """{suite: [test names]} of a test target: XCTest classes with their test methods, Swift Testing suites."""
    suites = {}
    for path in glob.glob(os.path.join(ROOT, target, "**", "*.swift"), recursive=True):
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        xctest = re.search(r"\bclass\s+(\w+)\s*:\s*XCTestCase", text)
        if xctest:
            suites[xctest.group(1)] = re.findall(r"\bfunc\s+(test\w*)\s*\(", text)
            continue
        count = len(re.findall(r"@Test\b", text))
        if count:
            suite = re.search(r"\b(?:struct|final class|class|enum|actor)\s+(\w+)", text)
            name = suite.group(1) if suite else os.path.basename(path)[:-6]
            suites.setdefault(name, []).extend("@Test%d" % i for i in range(count))
    return suites


def strip(test):
    return test.replace("()", "")


def selection(args):
    plan_name = next((args[i + 1] for i, a in enumerate(args[:-1]) if a == "-testPlan"), None)
    only = [strip(a.split(":", 1)[1]) for a in args if a.startswith("-only-testing:")]
    skip = [strip(a.split(":", 1)[1]) for a in args if a.startswith("-skip-testing:")]
    workers = next((int(args[i + 1]) for i, a in enumerate(args[:-1]) if a == "-parallel-testing-worker-count"), 1)
    tests = []
    if not plan_name:
        return tests, workers
    plan = read_json(os.path.join(ROOT, "Config", "TestPlans", plan_name + ".xctestplan"))
    for entry in plan.get("testTargets", []):
        target = entry["target"]["name"]
        chosen = {strip(t) for t in entry.get("selectedTests", [])}
        skipped = {strip(t) for t in entry.get("skippedTests", [])}
        for suite, names in scan(target).items():
            for name in names:
                ident = "%s/%s" % (suite, name)
                full = "%s/%s" % (target, ident)
                if chosen and suite not in chosen and ident not in chosen:
                    continue
                if suite in skipped or ident in skipped:
                    continue
                if only and not any(full == o or full.startswith(o + "/") for o in only):
                    continue
                if any(full == s or full.startswith(s + "/") for s in skip):
                    continue
                tests.append((target, ident))
    return tests, workers


def clock(seconds):
    seconds = int(max(seconds, 0))
    return "%dh%02dm" % (seconds // 3600, seconds % 3600 // 60) if seconds >= 3600 else "%dm%02ds" % (seconds // 60,
                                                                                                    seconds % 60)


def start(log, args):
    if not any(a in ("test", "test-without-building") for a in args):
        return
    tests, workers = selection(args)
    known, measured_here = durations()
    ui = [ident for target, ident in tests if not ident.split("/")[1].startswith("@Test")]
    unit = len(tests) - len(ui)
    ui_known = [known["ui"][t] for t in ui if t in known.get("ui", {})]
    mean = sum(ui_known) / len(ui_known) if ui_known else 20.0
    expected = sum(known.get("ui", {}).get(t, mean) for t in ui) / max(workers, 1)
    if unit:
        expected += known.get("unitRun", 60.0)
    state = {"total": len(tests), "expected": expected, "started": time.time(), "workers": workers}
    write_json(log + ".progress.json", state)
    basis = ("the last runs' durations" if measured_here else
             "the 2026-11-27 baseline" if known else "no earlier run (a guess)")
    print("Tests: %d to run (%d unit, %d UI%s), expected about %s from %s" % (
        len(tests), unit, len(ui), " on %d clones" % workers if workers > 1 else "", clock(expected), basis))
    update(log, False)


def counts(log):
    done = failed = 0
    for line in lines(log):
        match = XCTEST_DONE.search(line)
        if match:
            done += 1
            failed += match.group(5) == "failed"
            continue
        match = SWIFT_DONE.search(line)
        if match:
            done += 1
            failed += match.group(1) == "✘"
    return done, failed


def update(log, show):
    path = log + ".progress.json"
    if not os.path.exists(path):
        return
    state = read_json(path)
    done, failed = counts(log)
    total = max(state["total"], done)
    elapsed = time.time() - state["started"]
    if done:
        eta = elapsed / done * (total - done)
    else:
        eta = max(state["expected"] - elapsed, 0)
    line = "%d/%d tests, %d failed, %s elapsed, ETA %s (%s)" % (
        done, total, failed, clock(elapsed), clock(eta), os.path.basename(log))
    with open(PROGRESS, "w") as out:
        out.write(line + "\n")
    if show:
        print("Progress: " + line, flush=True)


def record(log):
    path = log + ".progress.json"
    if not os.path.exists(path):
        return
    known = read_json(DURATIONS) if os.path.exists(DURATIONS) else {}
    ui = known.setdefault("ui", {})
    for line in lines(log):
        match = XCTEST_DONE.search(line)
        if match:
            suite, name = (match.group(1), match.group(2)) if match.group(1) else (match.group(3), match.group(4))
            ui["%s/%s" % (suite, name)] = float(match.group(6))
        match = SWIFT_RUN.search(line)
        if match:
            known["unitRun"] = float(match.group(2))
    write_json(DURATIONS, known)
    update(log, False)
    os.remove(path)


if __name__ == "__main__":
    command, log_path = sys.argv[1], sys.argv[2]
    try:
        if command == "start":
            start(log_path, sys.argv[3:])
        elif command == "update":
            update(log_path, "--print" in sys.argv[3:])
        elif command == "record":
            record(log_path)
    except (OSError, ValueError, KeyError) as error:
        # Progress is a convenience: a problem here never stops a test run.
        print("progress: %s" % error, file=sys.stderr)
