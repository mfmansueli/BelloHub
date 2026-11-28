#!/usr/bin/env python3
"""Fails when a layout-round fix is undone anywhere in the app (owner, 2026-11-28: every improvement covers every
screen). Each rule names the shared piece to use instead. Run by check-warnings.sh; run alone with
scripts/check-ui-patterns.sh."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "BelloHub"


def blocks(text, opener):
    """The body of each `opener ... {` block, with the line it starts on."""
    for match in re.finditer(opener, text):
        start, depth, i = match.end(), 1, match.end()
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        yield text.count("\n", 0, match.start()) + 1, text[start:i]


def check(path, text):
    rel = path.relative_to(ROOT)
    # 1. A destructive swipe without its own tint takes the tab bar's tint: white on near-white in dark mode.
    for line, body in blocks(text, r"\.swipeActions\([^)]*\)\s*\{"):
        if "role: .destructive" in body and "SwipePalette" not in body:
            yield f"{rel}:{line}: destructive swipe without .tint(SwipePalette.destructive)"
    # 2. Focus shows on the field's own border (.fieldBorder), never a second ring outside it.
    for match in re.finditer(r"\.padding\(-3\)", text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: focus ring outside the field; use .fieldBorder"
    # 3. A photo in a circle goes through Avatar, which clips after framing (a photo clipped first spilled out).
    if "DesignSystem/Components/Avatar.swift" not in str(rel):
        for match in re.finditer(r"scaledToFill\(\)[^\n]*clipShape\(Circle\(\)\)", text):
            yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: photo clipped before its frame; use Avatar"


problems = []
for path in sorted(APP.rglob("*.swift")):
    problems.extend(check(path, path.read_text(encoding="utf-8")))
for problem in problems:
    print(f"error: {problem}")
sys.exit(1 if problems else 0)
