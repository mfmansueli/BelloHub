#!/usr/bin/env python3
"""Usage: scripts/check-string-drafts.py [draft.json ...]   (default: docs/plans/strings-drafts/*.json)

Self-check for the per-track string drafts: every row has a value for each of the 12 authored languages,
plurals carry the categories each language needs, the placeholders of every localization match the English
master, and the few rules a script can see hold (pt-PT never says "você", no feminine client form in es,
no feminine client noun or gendered question in Arabic). Exits 1 on any problem."""
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stringslib as lib  # noqa: E402

TOKEN = re.compile(r"%(?:\d+\$)?(?:lld|@)")
GENDERED = {
    "pt-PT": re.compile(r"\bvocê\b", re.I),
    "es-MX": re.compile(r"\bclientas?\b", re.I),
    "es": re.compile(r"\bclientas?\b", re.I),
    "ar": re.compile(r"العميلة|هل تريد"),
}


def texts(value):
    return list(value.values()) if isinstance(value, dict) else [value]


def tokens(value):
    return sorted({t for text in texts(value) for t in TOKEN.findall(text)})


def check(path):
    problems = []
    with open(path, encoding="utf-8") as handle:
        draft = json.load(handle)
    languages = draft["languages"]
    if set(languages) != set(lib.AUTHORED):
        problems.append(f"languages {languages} are not the authored set")
    for row in draft["strings"]:
        key, values = row[0], row[2:]
        if len(values) != len(languages):
            problems.append(f"{key}: {len(values)} values for {len(languages)} languages")
            continue
        master = dict(zip(languages, values))
        want = tokens(master["en"])
        for language, value in master.items():
            if isinstance(master["en"], dict) != isinstance(value, dict):
                problems.append(f"{key} [{language}]: plural and plain mixed")
                continue
            if isinstance(value, dict) and "*" not in value:
                missing = lib.plural_required(language) - set(value)
                if language != "pt-BR" and missing:
                    problems.append(f"{key} [{language}]: plural categories missing {sorted(missing)}")
            if not all(isinstance(t, str) and t.strip() for t in texts(value)):
                problems.append(f"{key} [{language}]: empty value")
                continue
            got = tokens(value)
            # a category that says "once" or "yesterday" may drop the number; a token the English lacks is never fine
            if not set(got) <= set(want) or (not isinstance(value, dict) and got != want):
                problems.append(f"{key} [{language}]: placeholders {got} differ from en {want}")
            if isinstance(value, dict) and set(want) - set(got):
                problems.append(f"{key} [{language}]: plural never shows {sorted(set(want) - set(got))}")
            rule = GENDERED.get(language)
            if rule and any(rule.search(t) for t in texts(value)):
                problems.append(f"{key} [{language}]: LANG-01 form")
    return problems


def main():
    paths = sys.argv[1:] or sorted(glob.glob("docs/plans/strings-drafts/*.json"))
    failed = 0
    for path in paths:
        problems = check(path)
        print(f"{os.path.basename(path)}: {'ok' if not problems else str(len(problems)) + ' problem(s)'}")
        for problem in problems:
            print("  " + problem)
        failed += len(problems)
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
