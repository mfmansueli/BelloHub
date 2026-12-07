#!/usr/bin/env python3
"""Usage: scripts/check-form-templates.py

Checks the profession templates of her own forms (D122, docs/plans/forms-contract.md) in
BelloHub/Resources/FormTemplates: the structure file formtemplates.json is well formed (unique keys, known answer
types and professions, at least two answers per choice, yes/no only with "yes"/"no" values, whole values from 0,
range starts from 0 and rising; photo requests with a purpose (before, progress, after) and 1 to 4 photos, file
requests with 1 to 3 files, at most 10 items per template, no photo request in a waxing template), and each of the fourteen localizations has a words file with exactly the same
templates, questions, answers and indicators, every text filled and not absurdly long, and three neutral range
names. Only the wording may differ between languages; a translation can never change behavior.
"""
import json
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DIR = os.path.join(ROOT, "BelloHub", "Resources", "FormTemplates")
LOCALIZATIONS = ["pt-BR", "pt-PT", "es-MX", "es-419", "es", "en", "en-GB", "it", "fr", "de", "tr", "id", "hi", "ar"]
PROFESSIONS = {"esthetician", "hair", "lash", "nail", "makeup", "tattoo", "barber", "massage", "waxing", "braids",
               "injectables", "footcare", "other"}
KINDS = {"text", "single", "multiple", "number", "yesNo", "photo", "file"}
# Photo and file requests (D188, FormRequestRules): the purposes a photo lands with, how many each asks for, and the
# items one form may ask for in all. The app, the server and the page hold the same numbers.
PURPOSES = {"before", "progress", "after"}
COUNTS = {"photo": range(1, 5), "file": range(1, 4)}
MAX_ITEMS = 10
KEY = re.compile(r"^[a-z][A-Za-z0-9]*$")
LIMITS = {"title": 80, "details": 400, "question": 240, "option": 120, "indicator": 40, "range": 60}
errors = []


def fail(message):
    errors.append(message)


def load(name):
    path = os.path.join(DIR, name)
    if not os.path.exists(path):
        return None
    try:
        with open(path, encoding="utf-8") as handle:
            return json.load(handle)
    except json.JSONDecodeError as error:
        fail(f"{name}: not valid JSON ({error})")
        return None


def check_structure(data):
    templates = data.get("templates") or []
    if not templates:
        fail("formtemplates.json: no templates")
    seen = set()
    for template in templates:
        key = template.get("key", "")
        where = f"formtemplates.json {key or '?'}"
        if not KEY.match(key) or key in seen:
            fail(f"{where}: missing, badly formed or repeated key")
        seen.add(key)
        for profession in template.get("professions", []):
            if profession not in PROFESSIONS:
                fail(f"{where}: unknown profession {profession}")
        # Forms plan section 10 item 4: the waxing areas are intimate, so no waxing template ever asks for photos.
        if "waxing" in template.get("professions", []) and any(
                question.get("kind") == "photo" for question in template.get("questions", [])):
            fail(f"{where}: a waxing template never asks for photos")
        items = sum(question.get("count", 1) for question in template.get("questions", [])
                    if question.get("kind") in COUNTS)
        if items > MAX_ITEMS:
            fail(f"{where}: asks for {items} photos and files; a form asks for at most {MAX_ITEMS}")
        indicators = {item["key"] for item in template.get("indicators", [])}
        if template.get("scoresPoints") and not indicators:
            fail(f"{where}: scores points with no indicator")
        for indicator in template.get("indicators", []):
            starts = indicator.get("starts", [])
            if not starts or starts[0] != 0 or any(b <= a for a, b in zip(starts, starts[1:])):
                fail(f"{where}: indicator {indicator.get('key')} ranges must start at 0 and rise")
        question_keys = set()
        for question in template.get("questions", []):
            qkey = question.get("key", "")
            if not KEY.match(qkey) or qkey in question_keys:
                fail(f"{where}.{qkey}: missing, badly formed or repeated question key")
            question_keys.add(qkey)
            kind = question.get("kind")
            if kind not in KINDS:
                fail(f"{where}.{qkey}: unknown kind {kind}")
            options = question.get("options", [])
            option_keys = [option.get("key") for option in options]
            if len(set(option_keys)) != len(option_keys):
                fail(f"{where}.{qkey}: repeated answer key")
            if kind in ("single", "multiple") and len(options) < 2:
                fail(f"{where}.{qkey}: a choice needs at least two answers")
            if kind in ("text", "number", "photo", "file") and options:
                fail(f"{where}.{qkey}: {kind} has no answers")
            if kind in COUNTS:
                if question.get("count", 1) not in COUNTS[kind]:
                    fail(f"{where}.{qkey}: a {kind} request asks for {COUNTS[kind].start} to {COUNTS[kind].stop - 1}")
                if kind == "photo" and question.get("purpose", "before") not in PURPOSES:
                    fail(f"{where}.{qkey}: purpose is one of {sorted(PURPOSES)}")
                if kind == "file" and ("purpose" in question or "showsTips" in question):
                    fail(f"{where}.{qkey}: a file request has no purpose or tips")
            elif any(field in question for field in ("purpose", "count", "showsTips")):
                fail(f"{where}.{qkey}: purpose, count and tips belong to photo and file requests")
            if kind == "yesNo" and not set(option_keys) <= {"yes", "no"}:
                fail(f"{where}.{qkey}: yes/no answers are only yes and no")
            for option in options:
                for indicator, points in (option.get("values") or {}).items():
                    if indicator not in indicators:
                        fail(f"{where}.{qkey}.{option.get('key')}: value for unknown indicator {indicator}")
                    if not isinstance(points, int) or points < 0 or points > 999:
                        fail(f"{where}.{qkey}.{option.get('key')}: values are whole numbers from 0 to 999")
    return templates


def text_ok(where, value, limit):
    if not isinstance(value, str) or not value.strip():
        fail(f"{where}: empty")
    elif len(value) > limit:
        fail(f"{where}: longer than {limit} characters")


def check_words(code, templates, words):
    name = f"formtemplates-{code}.json"
    if words.get("localization") != code:
        fail(f"{name}: localization must be {code}")
    names = words.get("rangeNames") or []
    if len(names) != 3:
        fail(f"{name}: rangeNames must be the three neutral names (D122)")
    for index, value in enumerate(names):
        text_ok(f"{name} rangeNames[{index}]", value, LIMITS["range"])
    texts = words.get("templates") or {}
    if set(texts) != {template["key"] for template in templates}:
        fail(f"{name}: templates differ from formtemplates.json")
    for template in templates:
        key = template["key"]
        entry = texts.get(key)
        if entry is None:
            continue
        text_ok(f"{name} {key}.title", entry.get("title"), LIMITS["title"])
        text_ok(f"{name} {key}.details", entry.get("details"), LIMITS["details"])
        indicators = {item["key"] for item in template.get("indicators", [])}
        if set(entry.get("indicators") or {}) != indicators:
            fail(f"{name} {key}: indicators differ from formtemplates.json")
        for indicator, value in (entry.get("indicators") or {}).items():
            text_ok(f"{name} {key}.indicators.{indicator}", value, LIMITS["indicator"])
        questions = entry.get("questions") or {}
        if set(questions) != {question["key"] for question in template["questions"]}:
            fail(f"{name} {key}: questions differ from formtemplates.json")
        for question in template["questions"]:
            words_q = questions.get(question["key"]) or {}
            where = f"{name} {key}.{question['key']}"
            text_ok(f"{where}.text", words_q.get("text"), LIMITS["question"])
            expected = set()
            if question["kind"] in ("single", "multiple"):
                expected = {option["key"] for option in question.get("options", [])}
            if set(words_q.get("options") or {}) != expected:
                fail(f"{where}: answers differ from formtemplates.json")
            for option, value in (words_q.get("options") or {}).items():
                text_ok(f"{where}.options.{option}", value, LIMITS["option"])


def main():
    structure = load("formtemplates.json")
    if structure is None:
        fail("formtemplates.json: missing")
    else:
        templates = check_structure(structure)
        for code in LOCALIZATIONS:
            words = load(f"formtemplates-{code}.json")
            if words is None:
                fail(f"formtemplates-{code}.json: missing")
                continue
            check_words(code, templates, words)
    if errors:
        print("check-form-templates: " + str(len(errors)) + " problem(s)", file=sys.stderr)
        for error in errors:
            print("  " + error, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
