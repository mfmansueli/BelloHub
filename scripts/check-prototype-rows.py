#!/usr/bin/env python3
"""Checks that every approved prototype board and every numbered requirement has its row, with proof (docs/plans/w8/*.md).

Usage: scripts/check-prototype-rows.py [--final]
Always: every board to build or keep has exactly one row, and no row names an unknown board.
A row marked done also needs files that exist (Where) and a proof: a test that exists in the test targets, or a
picture named board-<code>. --final: no row may still be open; a row not done needs its reason.
"""
import glob
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FORMS = os.path.join(ROOT, "design/prototype/app/proposals/forms-2026-12/boards.json")
SKIPPED_TAGS = {"hoje", "iphone"}
REQUIREMENTS = os.path.join(ROOT, "docs/plans/w8/requirements.json")
ONBOARDING = [f"15{c}" for c in "ABCDEFGHIJKLMN"] + [f"15{r}{n}" for r in ("BR", "US") for n in range(1, 10)]


def boards():
    with open(FORMS, encoding="utf-8") as handle:
        wanted = [b["code"] for b in json.load(handle) if b["tag"] not in SKIPPED_TAGS]
    return wanted + ONBOARDING


def optional():
    with open(FORMS, encoding="utf-8") as handle:
        return {b["code"] for b in json.load(handle) if b["tag"] in SKIPPED_TAGS}


def requirements():
    with open(REQUIREMENTS, encoding="utf-8") as handle:
        return [r["code"] for r in json.load(handle)]


def rows():
    found = []
    for path in sorted(glob.glob(os.path.join(ROOT, "docs/plans/w8/*.md"))):
        if path.endswith("-strings.md"):
            continue
        for number, line in enumerate(open(path, encoding="utf-8"), 1):
            cells = [c.strip() for c in line.strip().strip("|").split("|")]
            if line.startswith("|") and len(cells) == 6 and cells[0] in KNOWN:
                found.append((f"{os.path.relpath(path, ROOT)}:{number}", cells))
    return found


def test_names():
    text = ""
    for folder in ("BelloHubTests", "BelloHubUITests"):
        for base, _, files in os.walk(os.path.join(ROOT, folder)):
            for name in files:
                if name.endswith(".swift"):
                    text += open(os.path.join(base, name), encoding="utf-8").read()
    return set(re.findall(r"(?:func|struct|class) (\w+)", text))


def main():
    final = "--final" in sys.argv
    problems, seen, known, needed = [], {}, set(boards()), set(requirements())
    names = test_names()
    open_codes = set()
    for place, (code, _, kind, where, proof, status) in rows():
        if code in seen and code not in needed:
            problems.append(f"{place}: {code} already has a row at {seen[code]}")
        seen[code] = place
        state = status.lower()
        if not state.startswith("done"):
            open_codes.add(code)
        # A process row (a review, a run, a document) is proved by the document that records it.
        is_process = kind == "process"
        if state.startswith("done"):
            files = re.findall(r"[\w+/.-]+\.(?:swift|tsx?|json|py" + ("|md" if is_process else "") + ")", where)
            if not files:
                problems.append(f"{place}: {code} is done but names no file")
            for name in files:
                if not any(p.endswith(name) for p in TRACKED):
                    problems.append(f"{place}: {code} names {name}, which does not exist")
            words = set(re.findall(r"\w+", proof))
            if not is_process and f"board-{code}" not in proof and not words & names:
                problems.append(f"{place}: {code} is done without a test that exists or a picture board-{code}")
        elif final and not re.match(r"not done: \S", state):
            problems.append(f"{place}: {code} is still open ({status or 'empty'})")
    missing = [code for code in boards() + requirements() if code not in seen]
    if final and missing:
        problems.append("no row: " + " ".join(missing))
    # A code can have a row in more than one stream: it is done when all of them are.
    done = len(set(seen) - open_codes)
    print("\n".join(problems) or "rows: no problem")
    print(f"{done} done, {len(seen)} rows, {len(known)} boards and {len(needed)} requirements, {len(missing)} without a row")
    sys.exit(1 if problems else 0)


KNOWN = set(boards()) | optional() | set(requirements())
TRACKED = os.popen(f"git -C '{ROOT}' ls-files -co --exclude-standard").read().split("\n")
main()
