#!/usr/bin/env python3
"""Groups the accessibility findings of a UI-test run (docs/plans/accessibility-findings.md).

Run the audits with TEST_RUNNER_AUDIT_REPORT=1 (every finding is printed, nothing fails), then:
    scripts/accessibility-report.py build/results/<bundle>.xcresult [more bundles] [--tsv]
It reads the A11Y-FINDING lines from each bundle's action log and prints one row per screen, rule and element, with
the localizations and text sizes it was seen in. --tsv prints the raw lines instead.
"""
import glob
import json
import os
import subprocess
import sys
from collections import OrderedDict


def staged_lines(bundle):
    """A run stopped before it finished leaves no action log, only the runners' output under Staging/."""
    found = []
    for path in glob.glob(os.path.join(bundle, "Staging", "**", "StandardOutputAndStandardError*.txt"), recursive=True):
        with open(path, encoding="utf-8", errors="replace") as handle:
            found.extend(line.rstrip("\n") for line in handle if line.startswith("A11Y-"))
    return found


def lines_of(bundle):
    result = subprocess.run(
        ["xcrun", "xcresulttool", "get", "log", "--path", bundle, "--type", "action"],
        capture_output=True, text=True,
    )
    if result.returncode != 0:
        return staged_lines(bundle)
    raw = result.stdout
    found = []

    def walk(node):
        if isinstance(node, dict):
            for value in node.values():
                walk(value)
        elif isinstance(node, list):
            for value in node:
                walk(value)
        elif isinstance(node, str) and "A11Y-" in node:
            found.extend(line for line in node.split("\n") if line.startswith("A11Y-"))

    walk(json.loads(raw))
    return found


def main(argv):
    tsv = "--tsv" in argv
    bundles = [arg for arg in argv if not arg.startswith("--")]
    if not bundles:
        print(__doc__, file=sys.stderr)
        return 2
    seen = OrderedDict()
    raw = []
    for bundle in bundles:
        for line in lines_of(bundle):
            if line in raw:
                continue
            raw.append(line)
            parts = line.split("\t")
            if parts[0] != "A11Y-FINDING" or len(parts) < 10:
                continue
            _, known, locale, size, screen, rule, identifier, label, frame, detail = parts[:10]
            kind = parts[10] if len(parts) > 10 else ""
            key = (screen, rule, identifier or label[:40])
            entry = seen.setdefault(key, {"known": known, "locales": set(), "sizes": set(), "frame": frame,
                                          "label": label, "detail": detail, "type": kind})
            entry["locales"].add(locale)
            entry["sizes"].add(size)
    if tsv:
        print("\n".join(raw))
        return 0
    for (screen, rule, element), entry in seen.items():
        print("\t".join([
            entry["known"], screen, rule, element, entry["type"], ",".join(sorted(entry["locales"])),
            ",".join(sorted(entry["sizes"])), entry["frame"], entry["detail"][:140],
        ]))
    print("%d findings" % len(seen), file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
