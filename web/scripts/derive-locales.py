#!/usr/bin/env python3
"""Derives the two localizations nobody writes by hand, exactly like the iOS catalog does (docs/07 section 2.3).

    python3 scripts/derive-locales.py            rewrites src/i18n/es-419.json and src/i18n/en-GB.json
    python3 scripts/derive-locales.py --check    fails when either is out of date

`es-419` is `es-MX` plus the overrides of src/i18n/overrides/es-419.json; `en-GB` is `en` plus
src/i18n/overrides/en-GB.json. Each part loaded on demand (src/i18n/parts/<part>/) is derived the same way from its own
overrides/ folder. A key missing from an override file means "same as the parent". Keep the override
files small. en-GB also gets British spelling for the words in ../Config/Locale/en-GB-spelling.json (canceled ->
cancelled ...), the list the app catalog and the e-mails share. Standard library only (Python 3.9+).
"""
from __future__ import annotations

import json
import re
import sys
from pathlib import Path

I18N = Path(__file__).resolve().parent.parent / "src" / "i18n"
SPELLING = Path(__file__).resolve().parents[2] / "Config" / "Locale" / "en-GB-spelling.json"
DERIVED = {"es-419": "es-MX", "en-GB": "en"}


def respell(value, words: dict):
    """American -> British whole words, first-letter case kept; plural objects are respelled per category."""
    if isinstance(value, dict):
        return {key: respell(item, words) for key, item in value.items()}
    if not isinstance(value, str):
        return value

    def swap(match: re.Match) -> str:
        word = match.group(0)
        british = words[word.lower()]
        return british[0].upper() + british[1:] if word[0].isupper() else british

    pattern = r"\b(" + "|".join(sorted(words, key=len, reverse=True)) + r")\b"
    return re.sub(pattern, swap, value, flags=re.IGNORECASE)


def load(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def derive(child: str, parent: str, folder: Path = I18N) -> dict:
    base = load(folder / f"{parent}.json")
    overrides_path = folder / "overrides" / f"{child}.json"
    overrides = load(overrides_path) if overrides_path.exists() else {}
    unknown = sorted(set(overrides) - set(base))
    if unknown:
        raise SystemExit(f"error: {overrides_path.name} overrides keys the parent {parent} does not have: {', '.join(unknown)}")
    merged = {key: overrides.get(key, value) for key, value in base.items()}
    if child == "en-GB":
        words = load(SPELLING)["words"]
        merged = {key: respell(value, words) for key, value in merged.items()}
    return merged


def render(document: dict) -> str:
    return json.dumps(document, ensure_ascii=False, indent=2) + "\n"


def main(argv: list[str]) -> int:
    check = "--check" in argv
    stale: list[str] = []
    # The language files, then each part loaded on demand (src/i18n/parts/<part>/, with its own overrides/).
    folders = [I18N] + sorted(path for path in (I18N / "parts").iterdir() if path.is_dir())
    for folder in folders:
        for child, parent in DERIVED.items():
            expected = derive(child, parent, folder)
            target = folder / f"{child}.json"
            current = load(target) if target.exists() else None
            if current != expected:
                name = str(target.relative_to(I18N))
                stale.append(name)
                if not check:
                    target.write_text(render(expected), encoding="utf-8")
    if check and stale:
        print(f"error: derived localization out of date: {', '.join(stale)}. Run: python3 scripts/derive-locales.py", file=sys.stderr)
        return 1
    print("derived localizations are up to date" if check or not stale else f"rewrote {', '.join(stale)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
