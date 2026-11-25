#!/usr/bin/env python3
"""Usage: python3 scripts/check-client-texts.py < texts.json

Checks client texts that live outside the string catalog and the booking pages (today the transactional e-mails of
firebase/functions/src/messaging/emailTemplates.ts, sent by firebase/functions/test/unit/emailLanguage.test.ts) with the
same rules: the client-text STYLE_RULES of scripts/check-strings.py (loaded from that file, one owner: COPY-01 Arabic
address, LANG-01 gender, regional vocabulary, en American and en-GB British spelling...) plus the polite client address
of its check_web_style (de Sie, id Anda, tr siz).

Input: {"<localization>": {"<id>": "<text>", ...}, ...}. Prints one line per problem and exits 1 when there is any.
"""
import importlib.util
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
# The same three patterns as check_web_style in scripts/check-strings.py; move them to one constant there after wave 3.
CLIENT_ADDRESS = [("de", r"\b(du|dich|dir|dein\w*)\b"), ("id", r"\bkamu\b"), ("tr", r"\b(sen|senin|sana|seni)\b")]
# COPY-01 masculine commands the verb list of check-strings.py does not have yet (it lists their feminine forms, or neither):
# استخدم, احتفظ بـ and the questions هل تحتاج / هل تريد. Not تجاهل (unvoweled it is also the verbal noun the buttons use),
# not "احتفظ به {name}" (the past: "that {name} held") and not "استخدم {name}" (the past).
# Move into the COPY-01 rule of check-strings.py after wave 3 (docs/agent-notes/w3-lang.md), then delete this list.
ARABIC = "ء-ْ"  # hamza to sukun: the letters and harakat, so a match is a whole word
COPY01_MASCULINE = [("ar", rf"(?<![{ARABIC}])[وف]?(استخدم(?![{ARABIC}])(?!\s*\{{)|احتفظ(?=\s+ب(هذ|ال)))"
                           rf"|هل\s+(تحتاج|تريد)(?![{ARABIC}])",
                     "COPY-01 neutral Arabic: verbal noun or يُرجى/يمكن + verbal noun, no masculine command")]


def rules():
    spec = importlib.util.spec_from_file_location("check_strings", os.path.join(ROOT, "scripts", "check-strings.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    found = [(loc, pattern, why) for loc, scope, pattern, why in module.STYLE_RULES if scope != "app"]
    found += [(loc, pattern, "client texts use the polite address") for loc, pattern in CLIENT_ADDRESS]
    return found + COPY01_MASCULINE


def main():
    texts = json.load(sys.stdin)
    problems = []
    for loc, pattern, why in rules():
        for code, entries in sorted(texts.items()):
            if loc not in ("*", code):
                continue
            for key, text in sorted(entries.items()):
                match = re.search(pattern, text)
                if match:
                    problems.append(f"{key} [{code}] \"{match.group(0)}\": {why}")
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
