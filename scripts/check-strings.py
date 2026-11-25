#!/usr/bin/env python3
"""Usage: scripts/check-strings.py [--final]

Fails (exit 1) on: a key missing from any of the fourteen localizations, an empty value, a missing plural
category (all six for ar), a placeholder mismatch, a hard-coded text literal in Screens/, a key used in code
that is absent from the catalog, or a derived localization (es-419, en-GB) that is out of date.
It also fails on the style rules of docs/07-LOCALIZATION.md that a script can see (S11): one address per
audience (the app speaks to the professional as du / tu / kamu / siz; the messages and rules a client reads keep
the polite form), regional vocabulary from docs/strings/glossary.csv (pt-PT never says "você" or "agendamento", es
never "celular"...), no gender slashes or stars, Arabic punctuation, American spelling in en and British in en-GB.
Always prints a coverage table (languages x translated x needs review).
With --final (stage S11 and later) it also fails on any `needs_review` string whose language is not in
the allowed list in docs/PROGRESS.md section "Strings awaiting reviewers" (every non-English localization stays
listed there until a human promotes it; D41).
"""
import os
import re
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import stringslib as lib  # noqa: E402

KEY_RE = re.compile(r"^[a-z][A-Za-z0-9]*(\.[A-Za-z0-9]+)+$")
SOURCE_DIRS = ["BelloHub"]
# Call sites whose first string argument is a localization key.
KEY_CALLS = re.compile(
    r"""(?:Text|LocalizedStringKey|LocalizedStringResource|String\(localized:|Label|Button|Toggle|Section|
        navigationTitle|accessibilityLabel|accessibilityHint)\(\s*(?:localized:\s*)?"([^"\\]+)"|
        (?:title|label|message|actionTitle|prompt|subtitle|closeLabel|placeholder|text)\s*:\s*"([^"\\]+)"
    """, re.VERBOSE)
HARD_CODED_TEXT = re.compile(r'\bText\(\s*"([^"\\]*)"\s*\)')

# Strings a client reads (messages she sends, rules on the booking page, the QR card and share texts). They keep
# the polite address (de Sie, id Anda, tr siz) while the app speaks to the professional informally.
CLIENT_FACING = re.compile(r"^(policy\.rule\.|quickReplies\.default\.\w+\.text(\.v[12])?$|appointment\.message\.|"
                           r"clientMessage\.(birthday|general)$|shareLink\.(card\.|instagram\.text$|whatsapp\.text$|message$)|"
                           r"waitlist\.offerMessage$|clientText\.)")
# COPY-01 / COPY-02 values still waiting for the copy pass because another slice was editing their batch file when the
# rules arrived (docs/agent-notes/flow-copy2.md lists them). Empty this set as they are rewritten; never add new keys.
COPY_PENDING = {
    "account.delete.confirm.title", "account.delete.done.appleRevocation", "account.delete.error",
    "account.error.nameEmpty", "account.error.save", "aiSettings.fields.detail", "aiSettings.review.detail",
    "alerts.mailbox.unopened.message", "bk11.keepLink", "bk6.help.spam", "cl3.guestsUnavailable",
    "cl3.offerUnavailable", "clientProfile.record.export", "export.delivery.subtitle", "export.error",
    "exportRecord.audience.doctorHint", "exportRecord.error.export", "exportRecord.error.load", "exportRecord.intro",
    "exportRecord.ready.message", "exportRecord.title", "help.section.person", "help.topic.bookingLink.answer",
    "help.topic.deleteClient.answer", "ics.page", "incident.error.load", "incident.error.save",
    "incident.needsSymptom", "incident.save", "incident.saved.message", "incident.saved.title",
    "integrations.instagram.subtitle", "languageRegion.error.save", "notificationSettings.error.save",
    "notificationSettings.subtitle", "plan.buy.choose", "plan.error.unavailable", "plan.notice.failed",
    "plan.section.choose", "recordHistory.correction.reasonMissing", "recordHistory.error.load",
    "recordHistory.error.retry", "recordHistory.error.save", "recordHistory.error.title", "recordHistory.loading",
    "recordHistory.missing.message", "recordHistory.title",
}
# LANG-01 / LANG-02 values waiting for the language pass because another slice was editing their file (flow-lang,
# 2026-11-25; the exact before/after is in docs/agent-notes/flow-lang.md and flow-lang-pending.json). Empty it as they
# are rewritten; never add new keys.
LANG_PENDING = {
    "account.delete.confirm.message", "account.delete.done.deviceOnly", "account.delete.done.server",
    "account.delete.offer.message", "account.delete.subtitle", "account.signOut.subtitle", "aiSettings.ai.detail",
    "aiSettings.cloud.detail", "aiSettings.fields.title", "alerts.mailbox.imported.message",
    "alerts.mailbox.request.message", "alerts.mailbox.unmatched.message", "alerts.mailbox.unopened.message",
    "alerts.section.fromClients", "br.confirm", "cl4.keyId", "clientProfile.record.export",
    "clientProfile.record.title", "export.csv.client", "export.footer", "export.include.clients",
    "export.include.photos.subtitle", "export.pdf.counts", "exportRecord.audience.client",
    "exportRecord.audience.clientHint", "exportRecord.audience.doctorHint", "exportRecord.doc.fileSuffix",
    "exportRecord.doc.title", "exportRecord.error.load", "exportRecord.footer", "exportRecord.intro",
    "exportRecord.notes.clientCopy", "exportRecord.photos.detail", "exportRecord.ready.message", "exportRecord.title",
    "help.topic.bookingLink.answer", "help.topic.bookingLink.question", "help.topic.deleteClient.answer",
    "help.topic.deleteClient.question", "help.topic.export.question", "help.topic.freeRegistrations.answer",
    "help.topic.freeRegistrations.question", "help.topic.whereData.question", "incident.action.advisedClient",
    "incident.client", "incident.error.load", "incident.followUp", "incident.followUp.detail", "incident.intro",
    "incident.save", "incident.saved.message", "incident.saved.title", "integrations.section.clients",
    "integrations.subtitle", "languageRegion.clientTerm", "languageRegion.section.currency.subtitle",
    "languageRegion.section.language.subtitle", "languageRegion.section.messages",
    "languageRegion.section.pageLanguages.subtitle", "languageRegion.subtitle", "notificationSettings.birthdays",
    "notificationSettings.checkIns", "notificationSettings.checkIns.subtitle",
    "notificationSettings.followUps.subtitle", "notificationSettings.permission.ask.message",
    "notificationSettings.permission.denied.message", "notificationSettings.quietHours.urgent",
    "notificationSettings.reminders", "notificationSettings.section.forClients", "notificationSettings.subtitle",
    "plan.feature.records", "plan.status.none.subtitle", "plan.subtitle", "privacy.clientData.note",
    "privacy.hideNames.subtitle", "privacy.perClient", "privacy.perClient.subtitle", "privacy.retention.subtitle",
    "privacy.section.clientData", "privacy.subtitle", "privacy.where.analytics.subtitle",
    "products.chip.hint.private", "products.delete.message", "products.empty.message", "products.subtitle",
    "recordHistory.empty.message", "recordHistory.error.load", "recordHistory.error.title", "recordHistory.loading",
    "recordHistory.missing.message", "recordHistory.missing.title", "recordHistory.photo.noConsent",
    "recordHistory.photos.private", "recordHistory.title", "services.aftercare.prompt", "services.empty.message",
    "services.link.products.subtitle", "team.footer", "team.section.plans",
}
# Dictated-note examples quote one real person, so a gendered pronoun is part of the example (LANG-01 exemption).
LANG_EXAMPLES = {"treatmentFlow.register.example.text"}
# Strings that speak to the professional and quote what a client reads, so both addresses appear in them.
MIXED_ADDRESS = {"clientEdit.stop.hint"}
# (localization, pattern, why). Applied to every value of the localization; `app` rules skip client-facing keys,
# `client` rules apply only to them.
STYLE_RULES = [
    ("pt-PT", "all", r"\b(você|vocês|celular|agendamentos?|tela|usuári[oa]s?|contatos?|equipe|aplicativo|câmera|"
                     r"registros?|salvar|salvo|excluir|excluíd[oa]s?|Oi)\b", "pt-BR word in pt-PT (glossary)"),
    ("pt-PT", "all", r"ligação de marcação", "pt-PT says link de marcação (glossary)"),
    ("pt-BR", "all", r"\b(telemóvel|marcaç(ão|ões)|registos?|ficheiros?|ecrã|utilizador(es|a|as)?|contactos?|"
                     r"equipa|desmarc\w*)\b", "pt-PT word in pt-BR (glossary)"),
    ("es", "all", r"\b(celular(es)?|computadora|costo)\b", "Latin American word in es (Spain)"),
    ("es-MX", "all", r"\b(móvil(es)?|ordenador|coste|vosotr\w+|vuestr\w+)\b", "Spain word in es-MX"),
    ("de", "app", r"\b\w+en Sie\b|(?<=[a-zäöüß,] )(Ihnen|Ihr|Ihre|Ihren|Ihrem|Ihrer|Ihres)\b",
     "the app says du to the professional"),
    ("de", "client", r"\b(du|dich|dir|dein\w*)\b", "client texts say Sie"),
    ("de", "all", r"\w[*:_/]in(nen)?\b|\bKund(e|en|in|innen)\b", "gender-neutral German: Kundschaft or Person"),
    ("fr", "all", r"\b(tu|ton|ta|tes|toi)\b", "French says vous everywhere"),
    ("fr", "all", r"\bvous seule?\b", "neutral French: visible par vous uniquement"),
    ("tr", "app", r"\b(sen|senin|sana|seni|sende)\b|\b(dene|kontrol et|aç|seç|yaz|dokun|gir)[.!]",
     "the app says siz to the professional"),
    ("id", "app", r"\bAnda\b", "the app says kamu to the professional"),
    ("id", "client", r"\bkamu\b", "client texts say Anda"),
    ("hi", "all", r"तुम|तेरा|तेरी", "Hindi uses आप"),
    ("ar", "all", r"[?;]|(?<=[\u0600-\u06FF]),", "Arabic punctuation: ؟ ؛ ،"),
    # COPY-01 (docs/07 §1, glossary): Arabic speaks to nobody by gender. Commands and second-person verbs, masculine or
    # feminine, become a verbal noun, "يُرجى" / "يمكن" / "يلزم" + verbal noun, or a passive (buttons: "حفظ", "إعادة المحاولة").
    ("ar", "all", r"(?<![\u0621-\u0652])[وف]?[\u064B-\u0652]*(ح[\u064B-\u0652]*ا[\u064B-\u0652]*و[\u064B-\u0652]*ل|ح[\u064B-\u0652]*ا[\u064B-\u0652]*و[\u064B-\u0652]*ل[\u064B-\u0652]*ي|ا[\u064B-\u0652]*خ[\u064B-\u0652]*ت[\u064B-\u0652]*ر|ا[\u064B-\u0652]*خ[\u064B-\u0652]*ت[\u064B-\u0652]*ا[\u064B-\u0652]*ر[\u064B-\u0652]*ي|أ[\u064B-\u0652]*ض[\u064B-\u0652]*ف|أ[\u064B-\u0652]*ض[\u064B-\u0652]*ي[\u064B-\u0652]*ف[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ض[\u064B-\u0652]*غ[\u064B-\u0652]*ط|ا[\u064B-\u0652]*ض[\u064B-\u0652]*غ[\u064B-\u0652]*ط[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ف[\u064B-\u0652]*ت[\u064B-\u0652]*ح|ا[\u064B-\u0652]*ف[\u064B-\u0652]*ت[\u064B-\u0652]*ح[\u064B-\u0652]*ي|أ[\u064B-\u0652]*د[\u064B-\u0652]*خ[\u064B-\u0652]*ل[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ب[\u064B-\u0652]*د[\u064B-\u0652]*أ|ا[\u064B-\u0652]*ب[\u064B-\u0652]*د[\u064B-\u0652]*ئ[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ح[\u064B-\u0652]*ف[\u064B-\u0652]*ظ|ا[\u064B-\u0652]*ح[\u064B-\u0652]*ف[\u064B-\u0652]*ظ[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ك[\u064B-\u0652]*ت[\u064B-\u0652]*ب|ا[\u064B-\u0652]*ك[\u064B-\u0652]*ت[\u064B-\u0652]*ب[\u064B-\u0652]*ي|ت[\u064B-\u0652]*أ[\u064B-\u0652]*ك[\u064B-\u0652]*د|ت[\u064B-\u0652]*أ[\u064B-\u0652]*ك[\u064B-\u0652]*د[\u064B-\u0652]*ي|ت[\u064B-\u0652]*ح[\u064B-\u0652]*ق[\u064B-\u0652]*ق|ت[\u064B-\u0652]*ح[\u064B-\u0652]*ق[\u064B-\u0652]*ق[\u064B-\u0652]*ي|ا[\u064B-\u0652]*م[\u064B-\u0652]*ل[\u064B-\u0652]*أ|ا[\u064B-\u0652]*م[\u064B-\u0652]*ل[\u064B-\u0652]*ئ[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ر[\u064B-\u0652]*ج[\u064B-\u0652]*ع|ا[\u064B-\u0652]*ر[\u064B-\u0652]*ج[\u064B-\u0652]*ع[\u064B-\u0652]*ي|أ[\u064B-\u0652]*ع[\u064B-\u0652]*ي[\u064B-\u0652]*د[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ب[\u064B-\u0652]*ح[\u064B-\u0652]*ث|ا[\u064B-\u0652]*ب[\u064B-\u0652]*ح[\u064B-\u0652]*ث[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ط[\u064B-\u0652]*ل[\u064B-\u0652]*ب|ا[\u064B-\u0652]*ط[\u064B-\u0652]*ل[\u064B-\u0652]*ب[\u064B-\u0652]*ي|ا[\u064B-\u0652]*س[\u064B-\u0652]*ت[\u064B-\u0652]*خ[\u064B-\u0652]*د[\u064B-\u0652]*م[\u064B-\u0652]*ي|ا[\u064B-\u0652]*ح[\u064B-\u0652]*ج[\u064B-\u0652]*ز|ا[\u064B-\u0652]*ح[\u064B-\u0652]*ج[\u064B-\u0652]*ز[\u064B-\u0652]*ي|ش[\u064B-\u0652]*ا[\u064B-\u0652]*ر[\u064B-\u0652]*ك[\u064B-\u0652]*ي|ر[\u064B-\u0652]*ا[\u064B-\u0652]*ج[\u064B-\u0652]*ع[\u064B-\u0652]*ي|س[\u064B-\u0652]*ج[\u064B-\u0652]*ل[\u064B-\u0652]*ي|ج[\u064B-\u0652]*ر[\u064B-\u0652]*ب|ج[\u064B-\u0652]*ر[\u064B-\u0652]*ب[\u064B-\u0652]*ي|ض[\u064B-\u0652]*ع[\u064B-\u0652]*ي|ت[\u064B-\u0652]*ر[\u064B-\u0652]*ي[\u064B-\u0652]*د[\u064B-\u0652]*ي[\u064B-\u0652]*ن|ت[\u064B-\u0652]*ح[\u064B-\u0652]*ت[\u064B-\u0652]*ا[\u064B-\u0652]*ج[\u064B-\u0652]*ي[\u064B-\u0652]*ن|ت[\u064B-\u0652]*ك[\u064B-\u0652]*و[\u064B-\u0652]*ن[\u064B-\u0652]*ي[\u064B-\u0652]*ن|ت[\u064B-\u0652]*س[\u064B-\u0652]*ت[\u064B-\u0652]*ط[\u064B-\u0652]*ي[\u064B-\u0652]*ع[\u064B-\u0652]*ي[\u064B-\u0652]*ن|س[\u064B-\u0652]*ت[\u064B-\u0652]*ر[\u064B-\u0652]*ا[\u064B-\u0652]*ج[\u064B-\u0652]*ع[\u064B-\u0652]*ي[\u064B-\u0652]*ن)[\u064B-\u0652]*(?![\u0621-\u0652])", "COPY-01 neutral Arabic: verbal noun or يُرجى/يمكن + verbal noun, no gendered command"),
    # COPY-02 (glossary "client record" / "treatment record"): pt-BR ficha is the client's whole record, registro one
    # visit's record or a log entry; never the clinical "prontuário"; sealed is "selado".
    ("pt-BR", "all", r"\bprontuários?\b", "COPY-02 pt-BR: the client record is ficha, never prontuário"),
    ("pt-BR", "all", r"\bregistros? d[aoe]s? (minhas |suas )?clientes?\b", "COPY-02 pt-BR: the client's record is ficha"),
    ("pt-BR", "all", r"\bfichas? (privadas? )?(de atendimento|d[eo]st[ae] (atendimento|visita))\b",
     "COPY-02 pt-BR: a visit's record is registro"),
    ("pt-BR", "all", r"\blacrad[oa]s?\b", "COPY-02 pt-BR: sealed is selado (glossary)"),
    # LANG-01 (docs/07 §4.3): no text assumes the gender of the professional or of the client. The client is the
    # grammatical generic (pt/es/it "o/el/il cliente", fr "le client", hi masculine plural, ar العميل), never a feminine
    # form; the professional is never described with a feminine adjective or noun.
    ("pt-BR", "all", r"(?i)\b(a|da|na|à|pela|uma|esta|essa|sua|outra|nova|nenhuma) cliente\b|\b(as|das|nas|às|pelas|suas|novas|outras) clientes\b",
     "LANG-01 pt-BR: the client is o cliente / os clientes"),
    ("pt-PT", "all", r"(?i)\b(a|da|na|à|pela|uma|esta|essa|sua|outra|nova|nenhuma) cliente\b|\b(as|das|nas|às|pelas|suas|novas|outras) clientes\b",
     "LANG-01 pt-PT: the client is o cliente / os clientes"),
    ("pt-BR", "all", r"\b(você mesma|eu mesma|estiver conectada|é a dona)\b", "LANG-01 pt-BR: neutral to the professional"),
    ("pt-PT", "all", r"\b(eu mesma|é a dona|É a dona)\b", "LANG-01 pt-PT: neutral to the professional"),
    ("es", "all", r"(?i)\bclientas?\b|\b(tú|ti) misma\b|\bla dueña\b", "LANG-01 es: el cliente / los clientes, neutral to the professional"),
    ("es-MX", "all", r"(?i)\bclientas?\b|\b(tú|ti) misma\b|\bla dueña\b", "LANG-01 es-MX: el cliente / los clientes, neutral to the professional"),
    ("it", "all", r"(?i)\b(la|della|alla|dalla|sulla|nella|una|questa|nessuna) cliente\b|\b(le|delle|alle|dalle|sulle|nelle|tue|mie) clienti\b|\b(la titolare|te stessa)\b",
     "LANG-01 it: il cliente / i clienti, neutral to the professional"),
    ("fr", "all", r"\b[Cc]lientes?\b|\bla propriétaire\b", "LANG-01 fr: le client / les clients, neutral to the professional"),
    ("hi", "all", r"(सकती|चाहती|करती|देखती|चुनती|कहलाती) हैं|ी हूँ|(करेंगी|देखेंगी|जाँचेंगी|लेंगी|छोड़ेंगी|सकेंगी)",
     "LANG-01 hi: आप and the client take the masculine plural (सकते हैं), the app never says रही हूँ"),
    ("ar", "all", r"عميلة|عميلات|العميلة|العميلات", "LANG-01 ar: the client is العميل / العملاء"),
    ("en", "all", r"\b([Ss]he|her|hers|herself)\b", "LANG-01 en: they / the client, never she"),
    # LANG-02 (docs/07 §4.4, glossary "client record" / "treatment record"): one word for the client's whole record and
    # another for one visit's record, in every language.
    ("es", "all", r"(?i)\bexpedientes?\b|\bCampos de la ficha\b|\bficha de reserva\b", "LANG-02 es: ficha (client) / registro (visit), never expediente"),
    ("es-MX", "all", r"(?i)\bexpedientes?\b|\bCampos de la ficha\b|\bficha de reserva\b", "LANG-02 es-MX: ficha (client) / registro (visit), never expediente"),
    ("pt-PT", "all", r"\b[Cc]ampos da ficha\b|\bficha de marcação\b", "LANG-02 pt-PT: ficha (client) / registo (visit)"),
    ("pt-BR", "all", r"\bficha de agendamento\b", "LANG-02 pt-BR: a form is formulário"),
    ("it", "all", r"\bscheda del trattamento\b|\b[Cc]ampi della scheda\b(?! trattamento)|\bscheda di prenotazione\b",
     "LANG-02 it: scheda cliente (client) / scheda trattamento (visit)"),
    ("fr", "all", r"(?i)\bfiches? (gratuites?|clients?)\b|\b(nouvelle|modifier la|archiver la|restaurer la) fiche\b(?! santé| de soin)|\bclé de (la )?fiche\b",
     "LANG-02 fr: dossier (client) / fiche de soin (visit) / formulaire (form)"),
    ("de", "all", r"\bFelder der Akte\b|\bdiese Akte ist gesperrt\b", "LANG-02 de: Akte (client) / Eintrag (visit)"),
    ("id", "all", r"\b[Rr]ekam\b", "LANG-02 id: berkas klien (client) / catatan perawatan (visit)"),
    ("hi", "all", r"उपचार रिकॉर्ड", "LANG-02 hi: ट्रीटमेंट रिकॉर्ड (glossary)"),
    ("en", "all", r"\b(colour\w*|organis\w*|authoris\w*|recognis\w*|customis\w*|personalis\w*|prioritis\w*|"
                  r"summaris\w*|synchronis\w*|analys(e|ed|es|ing)|favourite\w*|centre\w*|tick|ticked|whilst|programme)\b",
     "en is American English"),
    ("en-GB", "all", r"\b(color\w*|\w+iz(e|ed|es|ing)\b|favorite|center|waitlist|vacation|toward)\b",
     "en-GB is British English"),
    ("*", "all", r"^\s|\s$|  |\.\.\.", "no stray spaces; use … for an ellipsis"),
    ("*", "all", r"\w/(a|as|o|os|e|es|in|innen)\b|\((a|as|o|os|e|es|in|innen)\)", "no gender slashes or brackets"),
]


def swift_files(*roots):
    for root in roots:
        for folder, _, names in os.walk(os.path.join(lib.ROOT, root)):
            for name in names:
                if name.endswith(".swift"):
                    yield os.path.join(folder, name)


def normalize(text):
    return sorted(re.sub(r"%\d+\$", "%", p) for p in lib.placeholders(text))


def check_catalog(catalog, label, errors):
    strings = catalog.get("strings", {})
    for key, entry in sorted(strings.items()):
        localizations = entry.get("localizations", {})
        source = localizations.get(lib.SOURCE_LANGUAGE)
        source_values = lib.entry_values(source)
        source_is_plural = None not in source_values and bool(source_values)
        for language in lib.LOCALIZATIONS:
            localization = localizations.get(language)
            if localization is None:
                errors.append(f"{label}: {key} is missing in {language}")
                continue
            values = lib.entry_values(localization)
            is_plural = None not in values and bool(values)
            if is_plural != source_is_plural:
                errors.append(f"{label}: {key} in {language} is {'plural' if is_plural else 'plain'}, "
                              f"the source is {'plural' if source_is_plural else 'plain'}")
                continue
            if any(not text.strip() for text in values.values()):
                errors.append(f"{label}: {key} has an empty value in {language}")
            if is_plural:
                missing = lib.plural_required(language) - set(values)
                if missing:
                    errors.append(f"{label}: {key} in {language} lacks plural categories {sorted(missing)}")
            reference = source_values.get("other") if source_is_plural else source_values.get(None)
            for category, text in values.items():
                expected = normalize(reference or "")
                found = normalize(text)
                if is_plural and category != "other":
                    if not set(found) <= set(expected):
                        errors.append(f"{label}: {key} [{language}/{category}] has placeholders {found}, "
                                      f"allowed {expected}")
                elif found != expected:
                    errors.append(f"{label}: {key} [{language}] has placeholders {found}, expected {expected}")


def check_code(catalog, errors):
    keys = set(catalog.get("strings", {}))
    for path in swift_files(*SOURCE_DIRS):
        relative = os.path.relpath(path, lib.ROOT)
        with open(path, encoding="utf-8") as handle:
            text = handle.read()
        if "/Screens/" in path:
            for match in HARD_CODED_TEXT.finditer(text):
                literal = match.group(1)
                if not KEY_RE.match(literal):
                    errors.append(f"{relative}: hard-coded text \"{literal}\"; use a catalog key or Text(verbatim:)")
        for match in KEY_CALLS.finditer(text):
            literal = match.group(1) or match.group(2)
            # accessibility identifiers and catalog keys share a shape; only literals that are
            # already catalog namespaces are checked, so identifiers are never mistaken for keys.
            if literal and KEY_RE.match(literal) and literal.split(".")[0] in namespaces(keys) and literal not in keys:
                errors.append(f"{relative}: key \"{literal}\" is not in the catalog")


def check_style(catalog, errors):
    for key, entry in sorted(catalog.get("strings", {}).items()):
        client = bool(CLIENT_FACING.match(key))
        for language, scope, pattern, why in STYLE_RULES:
            if scope == "app" and client or scope == "client" and not client:
                continue
            if scope != "all" and key in MIXED_ADDRESS:
                continue
            if key in COPY_PENDING and why.startswith(("COPY-01", "COPY-02")):
                continue
            if (key in LANG_PENDING or key in LANG_EXAMPLES) and why.startswith("LANG-"):
                continue
            languages = lib.LOCALIZATIONS if language == "*" else [language]
            for code in languages:
                for text in lib.entry_values(entry.get("localizations", {}).get(code)).values():
                    match = re.search(pattern, text)
                    if match:
                        errors.append(f"style: {key} [{code}] \"{match.group(0)}\": {why}")


def awaiting_reviewers():
    """Localizations listed in docs/PROGRESS.md under "Strings awaiting reviewers" (a line of backticked ids)."""
    path = os.path.join(lib.ROOT, "docs", "PROGRESS.md")
    with open(path, encoding="utf-8") as handle:
        text = handle.read()
    match = re.search(r"## Strings awaiting reviewers\n(.*?)(\n## |\Z)", text, re.S)
    return set(re.findall(r"`([a-zA-Z0-9-]+)`", match.group(1))) if match else set()


def check_final(catalog, errors):
    allowed = awaiting_reviewers()
    pending = {}
    for key, entry in catalog.get("strings", {}).items():
        for language in lib.LOCALIZATIONS:
            if lib.entry_state(entry.get("localizations", {}).get(language)) == "needs_review":
                pending.setdefault(language, []).append(key)
    for language, keys in sorted(pending.items()):
        if language not in allowed:
            errors.append(f"final: {len(keys)} strings in {language} need review but {language} is not listed under "
                          f"'Strings awaiting reviewers' in docs/PROGRESS.md")
    print("awaiting reviewers: " + ", ".join(f"{language} {len(keys)}" for language, keys in sorted(pending.items())))


def check_web_style(errors):
    """The booking pages (web/src/i18n) follow the same rules; every web string is read by a client, so the client
    address applies (de Sie, id Anda, tr siz, pt-PT without você, fr vous)."""
    import json
    folder = os.path.join(lib.ROOT, "web", "src", "i18n")
    client_address = [("de", r"\b(du|dich|dir|dein\w*)\b"), ("id", r"\bkamu\b"), ("tr", r"\b(sen|senin|sana|seni)\b")]
    rules = [(language, pattern, why) for language, scope, pattern, why in STYLE_RULES if scope != "app"]
    rules += [(language, pattern, "client texts use the polite address") for language, pattern in client_address]
    for code in lib.LOCALIZATIONS:
        path = os.path.join(folder, code + ".json")
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as handle:
            values = json.load(handle)
        texts = []
        for key, value in values.items():
            texts += [(key, text) for text in (value.values() if isinstance(value, dict) else [value])
                      if isinstance(text, str)]
        for language, pattern, why in rules:
            if language not in ("*", code):
                continue
            for key, text in texts:
                if key in COPY_PENDING and why.startswith(("COPY-01", "COPY-02")):
                    continue
                if (key in LANG_PENDING or key in LANG_EXAMPLES) and why.startswith("LANG-"):
                    continue
                match = re.search(pattern, text)
                if match:
                    errors.append(f"web style: {key} [{code}] \"{match.group(0)}\": {why}")


def check_docs_strings(errors):
    """docs/strings: the glossary has a term in every localization, and the message templates have every kind in
    every localization with the same placeholders as English (docs/07-LOCALIZATION.md sections 4 and 6)."""
    import csv
    import json
    folder = os.path.join(lib.ROOT, "docs", "strings")
    with open(os.path.join(folder, "glossary.csv"), encoding="utf-8") as handle:
        for row in csv.DictReader(handle):
            for language in lib.LOCALIZATIONS:
                if not (row.get(language) or "").strip():
                    errors.append(f"glossary: '{row['key']}' has no {language} term")
    with open(os.path.join(folder, "message-templates.json"), encoding="utf-8") as handle:
        locales = json.load(handle)["locales"]
    english = locales.get(lib.SOURCE_LANGUAGE, {}).get("messages", {})
    for language in lib.LOCALIZATIONS:
        messages = locales.get(language, {}).get("messages")
        if messages is None:
            errors.append(f"message-templates: {language} is missing")
            continue
        for kind, text in english.items():
            if kind not in messages:
                errors.append(f"message-templates: {language} has no '{kind}'")
            elif sorted(set(re.findall(r"\{\w+\}", messages[kind]))) != sorted(set(re.findall(r"\{\w+\}", text))):
                errors.append(f"message-templates: {language} '{kind}' placeholders differ from English")


def check_navigation_titles(errors):
    """Every `.navigationTitle` key in Screens/ is measured by BelloHubTests NavigationTitleFitTests, in the list of its
    display mode (inline when an `.inline` display mode follows within three lines, large otherwise)."""
    test = os.path.join(lib.ROOT, "BelloHubTests", "Models", "Locale", "NavigationTitleFitTests.swift")
    with open(test, encoding="utf-8") as handle:
        text = handle.read()
    listed = {}
    for name, mode in (("largeTitleKeys", "large"), ("inlineTitleKeys", "inline")):
        block = re.search(name + r" = \[(.*?)\]", text, re.S)
        for key in re.findall(r'"([^"]+)"', block.group(1) if block else ""):
            listed[key] = mode
    for path in swift_files("BelloHub/Screens"):
        with open(path, encoding="utf-8") as handle:
            lines = handle.read().split("\n")
        for index, line in enumerate(lines):
            if ".navigationTitle(" not in line:
                continue
            keys = re.findall(r'"([a-z][A-Za-z]*\.[A-Za-z.]+)"', " ".join(lines[index:index + 2]))
            mode = "inline" if "(.inline)" in "\n".join(lines[index:index + 4]) else "large"
            for key in keys:
                if listed.get(key) != mode:
                    errors.append(f"{os.path.relpath(path, lib.ROOT)}: title {key} is {mode}; list it under "
                                  f"{'inlineTitleKeys' if mode == 'inline' else 'largeTitleKeys'} in "
                                  "NavigationTitleFitTests")


def namespaces(keys):
    return {key.split(".")[0] for key in keys}


def coverage(catalog):
    strings = catalog.get("strings", {})
    print(f"{'localization':<8} {'present':>8} {'translated':>11} {'needs review':>13}")
    for language in lib.LOCALIZATIONS:
        present = translated = review = 0
        for entry in strings.values():
            localization = entry.get("localizations", {}).get(language)
            if localization is None:
                continue
            present += 1
            if lib.entry_state(localization) == "translated":
                translated += 1
            else:
                review += 1
        total = len(strings) or 1
        print(f"{language:<8} {present * 100 // total:>7}% {translated * 100 // total:>10}% {review * 100 // total:>12}%")
    print(f"{len(strings)} keys")


def main():
    errors = []
    catalog = lib.load_catalog()
    check_catalog(catalog, "Localizable", errors)
    if os.path.exists(lib.INFOPLIST_CATALOG):
        check_catalog(lib.load_catalog(lib.INFOPLIST_CATALOG), "InfoPlist", errors)
    check_code(catalog, errors)
    check_style(catalog, errors)
    check_docs_strings(errors)
    check_web_style(errors)
    check_navigation_titles(errors)
    if os.path.exists(lib.INFOPLIST_CATALOG):
        check_style(lib.load_catalog(lib.INFOPLIST_CATALOG), errors)
    if "--final" in sys.argv:
        check_final(catalog, errors)
    derived = subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), "derive-locales.py"),
                              "--check"], capture_output=True, text=True)
    errors.extend(line.removeprefix("error: ") for line in derived.stderr.splitlines() if line.strip())
    coverage(catalog)
    if errors:
        shown = errors[:60]
        print("\n".join(f"error: {line}" for line in shown), file=sys.stderr)
        if len(errors) > len(shown):
            print(f"error: ... and {len(errors) - len(shown)} more", file=sys.stderr)
        sys.exit(1)
    print("Strings check passed")


if __name__ == "__main__":
    main()
