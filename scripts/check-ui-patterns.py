#!/usr/bin/env python3
"""Fails when a layout-round fix is undone anywhere in the app (owner, 2026-11-28: every improvement covers every
screen). Each rule names the shared piece to use instead. Run by check-warnings.sh; run alone with
scripts/check-ui-patterns.sh."""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
APP = ROOT / "BelloHub"
# The shared row components own their own HStacks (rule 5).
SHARED_ROWS = ("DesignSystem/Components/ListRowContent.swift", "DesignSystem/Components/LabelValueLayout.swift")
# What counts as a word at the end of a row: a text, a status chip, a button or link with words.
WORD_AFTER = r"\bText\(|Chip\(|\.belloLink|\.belloChip"
# The one segmented control, which measures its words (rule 6).
SEGMENTED_OWNER = "Screens/Shared/Choice/SegmentedChoiceRow.swift"
SEGMENTED = r"\.pickerStyle\(\s*(?:\.segmented|SegmentedPickerStyle\(\))\s*\)"


def blocks(text, opener):
    """The body of each `opener ... {` block, with the line it starts on."""
    for match in re.finditer(opener, text):
        start, depth, i = match.end(), 1, match.end()
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        yield text.count("\n", 0, match.start()) + 1, text[start:i]


def functions(text):
    """Each `func name(...) { ... }` of the file by name: a swipe often builds its buttons in a function of its own."""
    found = {}
    for match in re.finditer(r"\bfunc\s+(\w+)\s*(?:<[^>]*>)?\(", text):
        brace = text.find("{", match.end())
        if brace < 0:
            continue
        depth, i = 1, brace + 1
        while i < len(text) and depth:
            depth += {"{": 1, "}": -1}.get(text[i], 0)
            i += 1
        found.setdefault(match.group(1), text[brace:i])
    return found


# A destructive button whose action only sets what to delete: the dialog that state presents asks first.
ASKING_DESTRUCTIVE = re.compile(r"role:\s*\.destructive\s*\)\s*\{\s*[\w.]+\s*=(?!=)")


def check(path, text):
    rel = path.relative_to(ROOT)
    # 1. A destructive swipe without its own tint takes the tab bar's tint: white on near-white in dark mode.
    for line, body in blocks(text, r"\.swipeActions\([^)]*\)\s*\{"):
        if "role: .destructive" in body and "SwipePalette" not in body:
            yield f"{rel}:{line}: destructive swipe without .tint(SwipePalette.destructive)"
    # 7. A swipe Delete that asks first is SwipeDeleteButton, with no destructive role: with the role the system list
    #    drops the row before her answer, so a Cancel left a row the data still had off the list and the list's next
    #    update stopped the app (0ca7f207, DeleteSwipeCancelUITests). A delete that removes at once may keep the role.
    funcs = functions(text)
    for line, body in blocks(text, r"\.swipeActions(?:\([^)]*\))?\s*\{"):
        called = [funcs[name] for name in re.findall(r"\b(\w+)\(", body) if name in funcs]
        if any(ASKING_DESTRUCTIVE.search(part) for part in [body] + called):
            yield f"{rel}:{line}: a swipe Delete that asks first has the destructive role; use SwipeDeleteButton"
    # 2. Focus shows on the field's own border (.fieldBorder), never a second ring outside it.
    for match in re.finditer(r"\.padding\(-3\)", text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: focus ring outside the field; use .fieldBorder"
    # 3. A photo in a circle goes through Avatar, which clips after framing (a photo clipped first spilled out).
    if "DesignSystem/Components/Avatar.swift" not in str(rel):
        for match in re.finditer(r"scaledToFill\(\)[^\n]*clipShape\(Circle\(\)\)", text):
            yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: photo clipped before its frame; use Avatar"
    # 4. A menu is the shared MenuRow: the system picker's capsule beside a label wrapped both into a narrow column and
    #    the card cut the label's second line ("Fuso horário do negócio", ROW-1).
    for match in re.finditer(r"\.pickerStyle\(\.menu\)", text):
        yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: menu picker beside its label; use MenuRow"
    # 5. A word after a Spacer beside other text is squeezed letter by letter ("Pri / mei / ra", ROW-1): a row's words
    #    go under its title (ListRowContent), a label and its value share a line only while both fit (LabelValueLayout).
    if not any(name in str(rel) for name in SHARED_ROWS):
        for line, body in blocks(text, r"\bHStack(?:\([^)]*\))?\s*\{"):
            before, spacer, after = body.partition("Spacer(")
            if spacer and re.search(r"\bText\(", before) and re.search(WORD_AFTER, after):
                yield f"{rel}:{line}: a word beside text after a Spacer; use ListRowContent or LabelValueLayout"
    # 6. A segmented control is the shared SegmentedChoiceRow: the system segment cuts a word that does not fit
    #    ("Wochen…", "Seman…") at the default size; the shared row measures every word and becomes the menu row when
    #    one would not fit whole (SEG-1).
    if SEGMENTED_OWNER not in str(rel):
        for match in re.finditer(SEGMENTED, text):
            yield f"{rel}:{text.count(chr(10), 0, match.start()) + 1}: segmented picker; use SegmentedChoiceRow"


problems = []
for path in sorted(APP.rglob("*.swift")):
    problems.extend(check(path, path.read_text(encoding="utf-8")))
for problem in problems:
    print(f"error: {problem}")
sys.exit(1 if problems else 0)
