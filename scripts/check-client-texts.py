#!/usr/bin/env python3
"""Usage: python3 scripts/check-client-texts.py < texts.json

Checks client texts that live outside the string catalog and the booking pages (today the transactional e-mails of
firebase/functions/src/messaging/emailTemplates.ts, sent by firebase/functions/test/unit/emailLanguage.test.ts) with the
same rules: the client-text STYLE_RULES of scripts/check-strings.py (loaded from that file, one owner: COPY-01 Arabic
address with its masculine commands, LANG-01 gender, LANG-03 trade words, LANG-04 Apple Account, regional vocabulary,
en American and en-GB British spelling...) plus its CLIENT_ADDRESS, the polite client address (de Sie, id Anda, tr siz).

Input: {"<localization>": {"<id>": "<text>", ...}, ...}. Prints one line per problem and exits 1 when there is any.
"""
import importlib.util
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def rules():
    spec = importlib.util.spec_from_file_location("check_strings", os.path.join(ROOT, "scripts", "check-strings.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    found = [(loc, pattern, why) for loc, scope, pattern, why in module.STYLE_RULES if scope != "app"]
    found += [(loc, pattern, "client texts use the polite address") for loc, pattern in module.CLIENT_ADDRESS]
    return found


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
