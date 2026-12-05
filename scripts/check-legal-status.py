#!/usr/bin/env python3
"""Usage: scripts/check-legal-status.py [--write]

Checks the legal drafts under legal/ and prints a status table. Fails (exit 1) when a document or a localization is
missing, a header field is absent, a placeholder is unknown, or a text makes a claim `docs/06-PRIVACY-SECURITY.md`
section 12 forbids (absolute security, legal compliance). With --write it also rewrites the table in legal/STATUS.md.

It also applies the language rules of docs/07-LOCALIZATION.md section 4.6 to the newest version of the documents in use:
the client-text style rules of scripts/check-strings.py (one owner of those rules) and the legal register (LEGAL-REG: the
address every legal text uses in its language).

A kind may exist in some localizations only (ONLY_IN: the German and Austrian Impressum is written in German); such a kind
is checked in those, and its own rules (MUST_CARRY, KIND_FORBIDDEN) say what it must and must never state.

It also fails when Config/Legal/operator.json (the one source of the operator, read by the web build) lacks a value or
differs from BelloHub/Models/Legal/LegalOperator.swift. That comparison is here, not in a unit test, because the
simulator may not read the checkout (macOS privacy protection of Desktop and Documents denies it), and test.sh runs this
script before every test run.
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LEGAL = os.path.join(ROOT, "legal")
DOCUMENTS = ["terms-dpa", "privacy-policy", "client-notice", "consent-health", "consent-photo", "consent-guardian",
             "data-requests", "accessibility-statement", "impressum"]
LOCALIZATIONS = ["pt-BR", "pt-PT", "es-MX", "es-419", "es", "en", "en-GB", "it", "fr", "de", "tr", "id", "hi", "ar"]
# The kinds written for some localizations only; every other kind exists in all fourteen. The Impressum is the German and
# Austrian provider notice (DDG section 5, ECG section 5, MedienG section 25, wave 5 w5-imp, D105), written in German only:
# the app offers it in the de localization and the web footer links it where the text exists.
ONLY_IN = {"impressum": ["de"]}
# Per kind, the placeholders the text must carry (LEGAL-FACT: the Impressum names who operates, where and how to write).
MUST_CARRY = {"impressum": {"OPERATOR_NAME", "OPERATOR_ADDRESS", "OPERATOR_EMAIL"}}
# Per kind, what a text must never state (kind, pattern, why).
KIND_FORBIDDEN = [
    ("impressum", r"(?i)USt-?Id|Umsatzsteuer|Steuernummer|Handelsregister|Registergericht|Firmenbuch|\bUID\b|partita IVA",
     "LEGAL-FACT: the operator has no VAT id or register entry on file (D105); never invent one, the owner gives it"),
    ("impressum", r"(?i)representative|Vertreter", "D81: no UK or EU representative is named or implied"),
]
REQUIRED = ["document", "localization", "region", "version", "status", "framework"]
PLACEHOLDERS = {"OPERATOR_NAME", "OPERATOR_EMAIL", "OPERATOR_ADDRESS", "WEB_BASE_URL", "EFFECTIVE_DATE",
                "PROFESSIONAL_NAME"}
# Claims the copy rules forbid (docs/06-PRIVACY-SECURITY.md section 12), in English; local equivalents are caught by review.
FORBIDDEN = ["unhackable", "impossible to intercept", "100% secure", "military-grade", "fully compliant",
             "gdpr compliant", "gdpr-compliant", "lgpd compliant", "guaranteed secure"]
BEGIN, END = "<!-- table:start -->", "<!-- table:end -->"
# The documents still produced (D55); the language rules below apply to their newest version only, because older versions
# are history that a professional may have accepted and are never rewritten.
IN_USE = ["terms-dpa", "privacy-policy", "client-notice", "data-requests", "accessibility-statement", "impressum"]
# LEGAL-REG (docs/07 section 4.6): every legal text, the terms for the professional included, uses the address the
# language uses with clients, which is also the register of a contract there. German and Indonesian therefore say Sie and
# Anda even though the app says du and kamu to the professional; everywhere else the app and the legal texts agree.
# (localization, pattern, why)
LEGAL_STYLE = [
    ("de", r"\b([Dd]u|[Dd]ich|[Dd]ir|[Dd]ein(e|en|em|er|es)?)\b", "LEGAL-REG de: legal texts say Sie"),
    ("id", r"\b[Kk]amu\b|\b[Kk]au\b", "LEGAL-REG id: legal texts say Anda"),
    ("tr", r"\b([Ss]en|[Ss]enin|[Ss]ana|[Ss]eni|[Ss]ende|[Ss]enden)\b", "LEGAL-REG tr: legal texts say siz"),
    ("tr", r"\}\}['’]", "LEGAL-REG tr: no case suffix on a placeholder (its vowel harmony depends on the name); "
                         "use tarafından, ile, kendi or a noun that carries the suffix"),
    ("fr", r"\b([Tt]u|[Tt]on|[Tt]es|[Tt]oi)\b", "LEGAL-REG fr: vous"),
    ("pt-PT", r"\b([Vv]ocês?|[Tt]u|[Tt]eus?|[Tt]uas?)\b", "LEGAL-REG pt-PT: no você and no tu; the verb and o seu"),
    ("es", r"\b[Uu]sted(es)?\b", "LEGAL-REG es: tú, as on the client pages"),
    ("es-MX", r"\b[Uu]sted(es)?\b", "LEGAL-REG es-MX: tú, as on the client pages"),
    ("es-419", r"\b[Uu]sted(es)?\b", "LEGAL-REG es-419: tú, as on the client pages"),
    ("hi", r"तुम|तेरा|तेरी|तेरे", "LEGAL-REG hi: आप"),
    ("hi", r"उपचार", "LANG-02 hi: the trade says ट्रीटमेंट; उपचार is the clinical word"),
    ("tr", r"(?i)\bprofesyonel", "LANG-03 tr: the professional is uzman (glossary), never profesyonel"),
    # LEGAL-FACT (legal/README.md facts sheet, item 5): for a minor the parent or guardian answers the whole health form
    # and adds the young person's name (web/src/routes/form/payload.ts); the form never asks "only the name".
    ("*", r"(?i)asks only the young person|pede então apenas o nome|pide entonces solo el nombre|chiede allora solo il "
          r"nome|ne demande alors que|fragt dann nur nach|yalnızca o kişinin adını sorar|hanya menanyakan nama|केवल "
          r"नाबालिग का नाम|لا يطلب النموذج الصحي إلا", "LEGAL-FACT: the guardian fills in the health form for a minor"),
    # LEGAL-FACT (D53, PRIV-05): v1 records no audio (voice notes deferred); the record keeps photos, never recordings.
    ("*", r"(?i)photos and recordings|(fotos|fotografias) e gravações|fotos y grabaciones|foto e registrazioni|"
          r"photos et enregistrements|Behandlungsfotos und Aufnahmen|ses kayıtları|foto dan rekaman|फ़ोटो और रिकॉर्डिंग|وتسجيلاتها",
     "LEGAL-FACT: v1 makes no recordings (D53)"),
    ("*", r"(?i)\b(clínic|clinic|cliniq|klini[ks])\w*|क्लिनिकल|سريري", "organizer, not clinician: no clinical words"),
]
# LEGAL-FACT (terms-dpa section 7.3): the localizations that follow the US master's processor clause (the European ones
# carry the GDPR article 28 wording instead) keep its "retain or use it outside providing the service".
LEGAL_REQUIRED = {
    ("terms-dpa", "en"): r"retain or use it outside providing the service",
    ("terms-dpa", "pt-BR"): r"não os guardamos nem os usamos para nada além de prestar o serviço",
    ("terms-dpa", "es-MX"): r"no los conservamos ni los usamos fuera de la prestación del servicio",
    ("terms-dpa", "es-419"): r"no los conservamos ni los usamos fuera de la prestación del servicio",
    ("terms-dpa", "tr"): r"hizmeti sunmak dışında saklamayız veya kullanmayız",
    ("terms-dpa", "id"): r"tidak menyimpan atau menggunakannya di luar penyediaan layanan",
    ("terms-dpa", "hi"): r"न सेवा देने के अलावा किसी और काम के लिए रखते या इस्तेमाल करते हैं",
    ("terms-dpa", "ar"): r"ولا نحتفظ بها ولا نستخدمها إلا لتقديم الخدمة",
}
# Phrases a style rule of scripts/check-strings.py would flag but that are correct in a legal text.
# The published versions keep the older word for the health form; each text's next version says the LANG-33 word, and
# then its line here goes.
LEGAL_EXEMPT = {
    "pt-BR": [r"(?i)\bfichas? de saúde\b"],
    # "salvo se a lei o exigir": the legal "unless", not the pt-BR "saved".
    "pt-PT": [r"\bsalvo se\b", r"(?i)\bfichas? de saúde\b"],
    # Version 2026-12 is published, so its words stay; the next version says "porfolio" (LANG-30).
    "es": [r"\bportafolio\b", r"(?i)\bfichas? de salud\b"],
    "es-MX": [r"(?i)\bfichas? de salud\b"],
    "it": [r"(?i)\bsched[ae] sanitari[ae]\b"],
    "fr": [r"(?i)\bfiches? santé\b"],
    "de": [r"(?i)\bgesundheitsb[oö]gen"],
    # The accessibility statement 2026-11 was written before LANG-31; its next version says सेटिंग.
    "hi": [r"सेटिंग्स"],
    # دولة: in law a State, not the country of a phone number (LANG-40).
    "ar": [r"النموذج الصحي|نموذجك الصحي|النماذج الصحية", r"[وبل]?(ال|لل)?دولة"],
}
OPERATOR_JSON = os.path.join(ROOT, "Config", "Legal", "operator.json")
OPERATOR_SWIFT = os.path.join(ROOT, "BelloHub", "Models", "Legal", "LegalOperator.swift")


# The European set (docs/16-MARKETS.md section 2): a common GDPR core plus a national annex. From version 2026-10-2
# the terms and the privacy policy of these localizations say so in their header and carry both parts.
EUROPEAN = {"pt-PT": "PT", "es": "ES", "it": "IT", "fr": "FR", "de": "DE", "en-GB": "UK"}
CORE_DOCUMENTS = ["terms-dpa", "privacy-policy"]


def version_key(name):
    """2026-10 < 2026-10-2 < 2026-10-10: compared as numbers, the way the app and the page pick the newest."""
    return [int(part) for part in re.findall(r"\d+", name)]


def parse(path):
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    match = re.match(r"---\n(.*?)\n---\n(.*)", text, re.S)
    if not match:
        return None, text
    header = {}
    for line in match.group(1).splitlines():
        key, _, value = line.partition(":")
        header[key.strip()] = value.strip()
    return header, match.group(2)


def check_operator(errors):
    """operator.json has the three values and LegalOperator.swift holds exactly the same ones."""
    import json
    try:
        with open(OPERATOR_JSON, encoding="utf-8") as handle:
            source = json.load(handle)
    except (OSError, ValueError) as error:
        errors.append(f"Config/Legal/operator.json: unreadable ({error})")
        return
    with open(OPERATOR_SWIFT, encoding="utf-8") as handle:
        swift = handle.read()
    for key in ("name", "email", "address"):
        value = source.get(key)
        if not isinstance(value, str) or not value.strip():
            errors.append(f"Config/Legal/operator.json: '{key}' is missing")
            continue
        match = re.search(r'static let ' + key + r' = "((?:[^"\\]|\\.)*)"', swift)
        found = json.loads(f'"{match.group(1)}"') if match else None
        if found != value:
            errors.append(f"LegalOperator.{key} is {found!r}, Config/Legal/operator.json says {value!r}: copy the JSON value")


def client_style_rules():
    """The client-text rules of scripts/check-strings.py (scope all or client), loaded from that file so they have one owner."""
    import importlib.util
    spec = importlib.util.spec_from_file_location("check_strings", os.path.join(ROOT, "scripts", "check-strings.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return [(loc, pattern, why) for loc, scope, pattern, why in module.STYLE_RULES if scope != "app"]


def check_language(rel, localization, body, rules, errors):
    """Applies the client-text style rules and LEGAL-REG to one legal text, line by line."""
    for number, line in enumerate(body.splitlines(), start=1):
        for exempt in LEGAL_EXEMPT.get(localization, []):
            line = re.sub(exempt, lambda m: "_" * len(m.group(0)), line)
        for loc, pattern, why in rules + LEGAL_STYLE:
            if loc not in (localization, "*"):
                continue
            match = re.search(pattern, line)
            if match:
                errors.append(f"{rel}: body line {number}: '{match.group(0)}' ({why})")


def main():
    errors, rows = [], []
    check_operator(errors)
    rules = client_style_rules()
    for document in DOCUMENTS:
        for localization in ONLY_IN.get(document, LOCALIZATIONS):
            folder = os.path.join(LEGAL, document, localization)
            versions = sorted((f for f in os.listdir(folder) if f.endswith(".md")), key=version_key) \
                if os.path.isdir(folder) else []
            if not versions:
                errors.append(f"missing: legal/{document}/{localization}/")
                continue
            path = os.path.join(folder, versions[-1])
            header, body = parse(path)
            rel = os.path.relpath(path, ROOT)
            if header is None:
                errors.append(f"{rel}: no header")
                continue
            for field in REQUIRED:
                if not header.get(field):
                    errors.append(f"{rel}: header field '{field}' is missing")
            if header.get("document") != document or header.get("localization") != localization:
                errors.append(f"{rel}: header does not match its folder")
            if header.get("version") != versions[-1][:-3]:
                errors.append(f"{rel}: header version differs from the file name")
            carried = set(re.findall(r"\{\{([A-Z_]+)\}\}", body))
            for name in carried - PLACEHOLDERS:
                errors.append(f"{rel}: unknown placeholder {{{{{name}}}}}")
            for name in sorted(MUST_CARRY.get(document, set()) - carried):
                errors.append(f"{rel}: lost {{{{{name}}}}} (LEGAL-FACT: the {document} must carry it)")
            for kind, pattern, why in KIND_FORBIDDEN:
                found = re.search(pattern, body) if kind == document else None
                if found:
                    errors.append(f"{rel}: '{found.group(0)}' ({why})")
            lowered = body.lower()
            for phrase in FORBIDDEN:
                if phrase in lowered:
                    errors.append(f"{rel}: forbidden claim '{phrase}'")
            if document in CORE_DOCUMENTS and localization in EUROPEAN and version_key(versions[-1]) >= [2026, 10, 2]:
                annex = EUROPEAN[localization]
                if not header.get("structure", "").startswith("gdpr-core") or annex not in header.get("structure", ""):
                    errors.append(f"{rel}: header 'structure' must name the GDPR core and the {annex} annex")
                if body.count("\n# ") < 2:
                    errors.append(f"{rel}: needs Part A (common core) and Part B (national annex) headings")
            if document in IN_USE:
                check_language(rel, localization, body, rules, errors)
                required = LEGAL_REQUIRED.get((document, localization))
                if required and not re.search(required, body):
                    errors.append(f"{rel}: lost the clause '{required}' (LEGAL-FACT, terms-dpa section 7.3)")
            if len(body.split()) < 40:
                errors.append(f"{rel}: suspiciously short")
            rows.append((document, localization, header.get("region", ""), header.get("version", ""),
                         header.get("status", ""), header.get("framework", "")))
    table = "| Document | Localization | Region set | Version | Status | Framework |\n|---|---|---|---|---|---|\n"
    table += "\n".join("| " + " | ".join(row) + " |" for row in rows)
    print(table)
    if "--write" in sys.argv:
        status_path = os.path.join(LEGAL, "STATUS.md")
        with open(status_path, encoding="utf-8") as handle:
            text = handle.read()
        block = f"{BEGIN}\n{table}\n{END}"
        if BEGIN in text:
            text = re.sub(re.escape(BEGIN) + ".*?" + re.escape(END), lambda _: block, text, flags=re.S)
        else:
            text = text.rstrip() + "\n\n" + block + "\n"
        with open(status_path, "w", encoding="utf-8") as handle:
            handle.write(text)
    if errors:
        print("\n".join(f"error: {e}" for e in errors), file=sys.stderr)
        sys.exit(1)
    print(f"\n{len(rows)} documents, {len(DOCUMENTS)} kinds, each in its localizations: all present", file=sys.stderr)


if __name__ == "__main__":
    main()
