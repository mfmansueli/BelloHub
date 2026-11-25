#!/usr/bin/env python3
"""Usage: scripts/derive-locales.py [--check]

Rewrites the derived localizations (es-419 from es-MX, en-GB from en) in both catalogs (Localizable and
InfoPlist) from their parents
plus the small override files in Config/Locale/overrides/<id>.json. A key missing from the override file
means "same as the parent". Every derived value is stored as `needs_review`.
en-GB also gets British spelling for the words in Config/Locale/en-GB-spelling.json (canceled -> cancelled ...), the one
list the booking pages and the e-mails use too, so en stays American (D65) without an override per key.
With --check it changes nothing and exits 1 when a derived localization is out of date
(scripts/check-strings.sh uses this).

An override file maps a key to a string, or to a {category: string} object for a plural.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import json  # noqa: E402
import re  # noqa: E402

import stringslib as lib  # noqa: E402

SPELLING_PATH = os.path.join(lib.ROOT, "Config", "Locale", "en-GB-spelling.json")


def load_spelling():
    """American -> British whole words for en-GB (docs/07 section 4.7, LANG-05)."""
    with open(SPELLING_PATH, encoding="utf-8") as handle:
        return json.load(handle)["words"]


def respell(text, words):
    """Rewrites each American word to its British form, keeping the case of the first letter."""
    def swap(match):
        word = match.group(0)
        british = words[word.lower()]
        return british[0].upper() + british[1:] if word[0].isupper() else british
    pattern = r"\b(" + "|".join(sorted(words, key=len, reverse=True)) + r")\b"
    return re.sub(pattern, swap, text, flags=re.IGNORECASE)


def derived_entry(parent_localization, override, spell=lambda text: text):
    """The derived localization: the override if present, otherwise a copy of the parent, as needs_review."""
    if override is not None:
        if isinstance(override, str):
            override = spell(override)
        return lib.localization_entry(override, "needs_review")
    if parent_localization is None:
        return None
    if "stringUnit" in parent_localization:
        return lib.unit(spell(parent_localization["stringUnit"]["value"]), "needs_review")
    plural = parent_localization["variations"]["plural"]
    return {"variations": {"plural": {cat: lib.unit(spell(sub["stringUnit"]["value"]), "needs_review")
                                      for cat, sub in plural.items()}}}


def derive(catalog):
    stale = []
    words = load_spelling()
    for derived, parent in lib.DERIVED.items():
        overrides = lib.load_overrides(derived)
        spell = (lambda text: respell(text, words)) if derived == "en-GB" else (lambda text: text)
        for key, entry in catalog["strings"].items():
            localizations = entry.setdefault("localizations", {})
            wanted = derived_entry(localizations.get(parent), overrides.get(key), spell)
            if wanted is None:
                continue
            if localizations.get(derived) != wanted:
                stale.append((derived, key))
                localizations[derived] = wanted
    return stale


def main():
    check_only = "--check" in sys.argv
    stale_total = 0
    for path in (lib.CATALOG, lib.INFOPLIST_CATALOG):
        if not os.path.exists(path):
            continue
        catalog = lib.load_catalog(path)
        stale = derive(catalog)
        stale_total += len(stale)
        if check_only:
            for language, key in stale:
                print(f"error: {language} is out of date for {key} in {os.path.basename(path)}; "
                      "run scripts/derive-locales.py", file=sys.stderr)
        else:
            lib.save_catalog(catalog, path)
    if check_only:
        sys.exit(1 if stale_total else 0)
    print(f"Derived es-419 and en-GB ({stale_total} entries updated)")


if __name__ == "__main__":
    main()
