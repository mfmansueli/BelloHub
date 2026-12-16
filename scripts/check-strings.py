#!/usr/bin/env python3
"""Usage: scripts/check-strings.py [--final]

Fails (exit 1) on: a key missing from any of the fourteen localizations, an empty value, a missing plural
category (all six for ar), a placeholder mismatch, a hard-coded text literal in Screens/, a key used in code
that is absent from the catalog, a Swift `defaultValue` that differs from the catalog's English (CP-01), or a derived
localization (es-419, en-GB) that is out of date. `--self-test` proves the defaultValue reader on samples.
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
    r"""(?:Text|ScreenIntro|LocalizedStringKey|LocalizedStringResource|String\(localized:|Label|Button|Toggle|Section|
        navigationTitle|accessibilityLabel|accessibilityHint)\(\s*(?:localized:\s*)?"([^"\\]+)"|
        (?:title|label|message|actionTitle|prompt|subtitle|closeLabel|placeholder|text)\s*:\s*"([^"\\]+)"
    """, re.VERBOSE)
HARD_CODED_TEXT = re.compile(r'\bText\(\s*"([^"\\]*)"\s*\)')

# Strings a client reads (messages she sends, rules on the booking page, the QR card and share texts). They keep
# the polite address (de Sie, id Anda, tr siz) while the app speaks to the professional informally.
CLIENT_FACING = re.compile(r"^(policy\.rule\.|quickReplies\.default\.\w+\.text(\.v[12])?$|appointment\.message\.|"
                           r"clientMessage\.(birthday|general|healthForm|bookingLink)$|shareLink\.(card\.|instagram\.text$|whatsapp\.text$|message$)|"
                           r"waitlist\.offerMessage$|formLink\.message\.|bookingRequest\.suggest\.shareMessage$|clientText\.|"
                           r"sendQueue\.message\.(noShow|cancelled|birthdayBelated|formReminder|consentReminder|followUpPhotos)$|"
                           # The welcome loop's sample booking page and her follow-up quote what a client reads (D194).
                           r"onb\.welcome\.loop\.sample\.(chooseTime|question|signHint|followUpMessage)$|"
                           # Client mode (forms P4): the screens the client holds on her iPhone; her own (chooser, Hand back,
                           # Face ID, locked, toast) stay informal (LANG-55).
                           r"clientMode\.(finish|continue|saveFailed|part|problem\.signature|item\.failed|camera\.unavailable|"
                           r"selfie\.(signatureReady|title|why|take|thumbnail)|photo\.(preparing|number)|"
                           r"signature\.(hint|pad|pad\.(signed|empty|hint)|failed|typeName|draw|cantDraw|clear|done|withSelfie|"
                           r"title|tapWithSelfie|tap|thumbnail)|fullName(\.prompt)?|file\.(photo|choose|types|preparing|number|"
                           r"remove|removeNamed)|redo(\.(photo|signature|selfie))?|header|agree|imageUse|sign|"
                           r"missing(\.(agreement|initials|name|signature|selfie))?|initial(led)?(\.page)?|"
                           r"done\.(title|signed|answered|handBack|faceID))$)")
# COPY-01 / COPY-02 values still waiting for the copy pass because another slice was editing their batch file when the
# rules arrived (docs/agent-notes/flow-copy2.md lists them). Empty this set as they are rewritten; never add new keys.
COPY_PENDING: set[str] = set()
# LANG values waiting for the language pass because another slice was editing their file (the agent note of that pass
# lists the exact before/after). Empty it as they are rewritten; never add new keys.
LANG_PENDING: set[str] = set()
# Dictated-note examples quote one real person, so a gendered pronoun is part of the example (LANG-01 exemption).
LANG_EXAMPLES: set[str] = set()
# Strings that speak to the professional and quote what a client reads, so both addresses appear in them.
# The pause sheet's live line quotes the page's pause notice word for word (MR-B5, D286).
MIXED_ADDRESS: set[str] = {"bookingSettings.pause.live", "bookingSettings.pause.liveNoDate"}
# The polite address of every client text (the booking pages, the e-mails and the CLIENT_FACING keys): one owner, used
# by check_web_style and scripts/check-client-texts.py.
CLIENT_ADDRESS = [("de", r"\b(du|dich|dir|dein\w*)\b"), ("id", r"\bkamu\b"), ("tr", r"\b(sen|senin|sana|seni)\b")]
ARABIC = "ء-ْ"  # hamza to sukun: the letters and harakat, so a match is a whole word
H = "[ً-ْ]*"  # any harakat (shadda included) between two letters
COPY01_MASCULINE = (rf"(?<![{ARABIC}])[وف]?(استخدم(?![{ARABIC}])(?!\s*(\{{|%))|احذفي?(?![{ARABIC}])|احتفظ(?=\s+ب(هذ|ال)))"
                    rf"|هل\s+(تحتاج|تريد)(?![{ARABIC}])"
                    # w5-left (docs/07 §4.7): "Before you start" is قبل البدء; the client "if you are late" is عند التأخر.
                    rf"|قبل\s+أن\s+تبدأ(?![{ARABIC}])|إذا\s+تأخرت(?![{ARABIC}])"
                    # LANG-31: the command "turn it on" (with its shadda; the verbal noun تفعيلها is right).
                    rf"|(?<![{ARABIC}])[وف]?فعّله?ا?(?![{ARABIC}])")
# COPY-01, what the two patterns below miss (COPY-1 found them in records and help): the feminine past with a kasra
# before a pronoun suffix (قلتِه, كتبتِه), the feminine command قولي, a command with a pronoun suffix (احفظيه, أنهيه)
# and the masculine احصل. The kasra only: an unvoweled تـ ending is also the first person (أحلتُ is written with a damma),
# and not after an alef: the voweled legal texts write the plural ـاتِ with its case ending.
COPY01_FEMININE = (rf"[ء-ي](?<!ا)تِ(ه|ها|هم|هن|ك|ني|نا)?(?![{ARABIC}])"
                   rf"|(?<![{ARABIC}])[وف]?(ت?قولي|احصل|تراجعيه|تملئين|أنهيه|احفظيه|شاركيه|غيّ?ريه)(?![{ARABIC}])"
                   # w5-left: the feminine commands that were in the catalog (تذكّري, احتفظي, دوّني, اسمحي, قرّري), with or
                   # without shadda and harakat, so they cannot come back.
                   rf"|(?<![{ARABIC}])[وف]?(تذك{H}ر{H}ي|احتفظ{H}ي|دو{H}ن{H}ي|اسمح{H}ي|قر{H}ر{H}ي)(?![{ARABIC}])")
# (localization, pattern, why). Applied to every value of the localization; `app` rules skip client-facing keys,
# `client` rules apply only to them.
# LANG-01 pt: a feminine word that agrees with "cliente(s)" meaning the client in general: an article or determiner
# before it ("das minhas clientes", "Suas 10 primeiras clientes", "a próxima cliente") or a participle or adjective
# right after it ("Clientes excluídas", "Cliente não encontrada"). The generic is o cliente / os clientes (D66).
PT_FEMININE_CLIENT = (
    r"(?i)\b(a|da|na|à|pela|uma|numa|duma|esta|essa|aquela|desta|dessa|daquela|nesta|nessa|sua|tua|minha|outra|nova|"
    r"nenhuma|alguma|própria|mesma|próxima|primeira|última) cliente\b"
    r"|\b(as|das|nas|às|pelas|numas|estas|essas|aquelas|destas|dessas|nestas|nessas|suas|tuas|minhas|nossas|novas|outras|"
    r"algumas|muitas|poucas|todas|próprias|mesmas|próximas|primeiras|últimas)( \d+)? clientes\b"
    r"|\bclientes? (não )?(encontrad|excluíd|eliminad|apagad|removid|cadastrad|registad|registrad|arquivad|importad|"
    r"selecionad|vinculad|associad|atendid|unid|nov|antig|primeir|últim)as?\b"
)
# LANG-36: a Spanish article right before a time. An old default is kept letter for letter, because a reply nobody
# edited is recognized by it (QuickReplyUpgrade), so the rule skips it.
ES_HOUR = r"(?i)\blas? (%(\d+\$)?@|\{(time|end)\})"
OLD_DEFAULT = re.compile(r"^quickReplies\.default\.\w+\.text\.v\d$")
VISIT_VERB_KEYS = (r"^(clientRecord\.(register|action\.register|pending\.fill)|home\.(quick\.registerVisit|records\.register)"
                   r"|visitForm\.navTitle|beforeVisit\.noteThatDay|appointment\.register\.now)$")
BEFORE_AFTER_KEYS = (r"^(beforeAfter\.(before|after|spoken|title)|formRemember\.after|formReview\.(before|compare\.spoken)"
                     r"|treatmentFlow\.photos\.(before|after|title))$")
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
    # COPY-01, the masculine commands the list above has only in the feminine (or not at all): استخدم, احتفظ بـ and the
    # questions هل تحتاج / هل تريد. Not تجاهل (unvoweled it is also the verbal noun the buttons use), not "احتفظ به %@"
    # and not "استخدم {name}" / "استخدم %@" (the past: "that {name} used / held").
    ("ar", "all", COPY01_MASCULINE, "COPY-01 neutral Arabic: verbal noun or يُرجى/يمكن + verbal noun, no masculine command"),
    ("ar", "all", COPY01_FEMININE, "COPY-01 neutral Arabic: a passive or a verbal noun, no feminine past or command"),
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
    ("pt-BR", "all", PT_FEMININE_CLIENT, "LANG-01 pt-BR: the client is o cliente / os clientes"),
    ("pt-PT", "all", PT_FEMININE_CLIENT, "LANG-01 pt-PT: the client is o cliente / os clientes"),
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
    # en-GB is derived from en, but an override (Config/Locale/overrides/en-GB.json) is written by hand.
    ("en-GB", "all", r"\b([Ss]he|her|hers|herself)\b", "LANG-01 en-GB: they / the client, never she"),
    # LANG-02 (docs/07 §4.4, glossary "client record" / "treatment record"): one word for the client's whole record and
    # another for one visit's record, in every language.
    ("es", "all", r"(?i)\bexpedientes?\b|\bCampos de la ficha\b|\bficha de reserva\b", "LANG-02 es: ficha (client) / registro (visit), never expediente"),
    ("es-MX", "all", r"(?i)\bexpedientes?\b|\bCampos de la ficha\b|\bficha de reserva\b", "LANG-02 es-MX: ficha (client) / registro (visit), never expediente"),
    ("pt-PT", "all", r"\b[Cc]ampos da ficha\b|\bficha de marcação\b", "LANG-02 pt-PT: ficha (client) / registo (visit)"),
    ("pt-BR", "all", r"\bficha de agendamento\b", "LANG-02 pt-BR: a form is formulário"),
    ("pt-BR", "all", r"(?i)\bfichas? de saúde\b", "LANG-02 pt-BR: the health form is formulário de saúde (glossary)"),
    # LANG-33 (docs/07 §4.13, glossary "health form"): one word in the app and on the client's page.
    ("pt-PT", "all", r"(?i)\bfichas? de saúde\b", "LANG-33 pt-PT: the health form is questionário de saúde"),
    ("es", "all", r"(?i)\bfichas? de salud\b", "LANG-33 es: the health form is cuestionario de salud"),
    ("es-MX", "all", r"(?i)\bfichas? de salud\b", "LANG-33 es-MX: the health form is cuestionario de salud"),
    ("it", "all", r"(?i)\bsched[ae] sanitari[ae]\b", "LANG-33 it: the health form is questionario salute"),
    ("fr", "all", r"(?i)\bfiches? (de )?santé\b|\bquestionnaires? de santé\b", "LANG-33 fr: the health form is questionnaire santé"),
    ("de", "all", r"(?i)\bgesundheits(frage)?b[oö]gen", "LANG-33 de: the health form is Anamnesebogen"),
    ("ar", "all", r"النموذج الصحي|نموذجك الصحي|النماذج الصحية", "LANG-33 ar: the health form is الاستمارة الصحية"),
    ("it", "all", r"\bscheda del trattamento\b|\b[Cc]ampi della scheda\b(?! trattamento)|\bscheda di prenotazione\b",
     "LANG-02 it: scheda cliente (client) / scheda trattamento (visit)"),
    ("fr", "all", r"(?i)\bfiches? (gratuites?|clients?)\b|\b(nouvelle|modifier la|archiver la|restaurer la) fiche\b(?! santé| de soin)|\bclé de (la )?fiche\b",
     "LANG-02 fr: dossier (client) / fiche de soin (visit) / formulaire (form)"),
    ("de", "all", r"\bFelder der Akte\b|\bdiese Akte ist gesperrt\b", "LANG-02 de: Akte (client) / Eintrag (visit)"),
    ("id", "all", r"\b[Rr]ekam\b", "LANG-02 id: berkas klien (client) / catatan perawatan (visit)"),
    # LANG-03 (docs/07 §4.5, glossary "professional" / "aftercare"): the trade's own word. tr uzman, never profesyonel;
    # hi ट्रीटमेंट (also in ट्रीटमेंट रिकॉर्ड), never the clinical उपचार.
    ("tr", "all", r"(?i)\bprofesyonel", "LANG-03 tr: the professional is uzman (glossary)"),
    ("hi", "all", r"उपचार", "LANG-03 hi: ट्रीटमेंट, never उपचार (glossary)"),
    ("hi", "all", r"आपकी क्लाइंट", "LANG-01 hi: आपके क्लाइंट (masculine generic)"),
    # LANG-04 (glossary "Apple Account"): Apple's own name since iOS 18, in every localization.
    ("*", "all", r"Apple ?IDs?\b|ID (de )?Apple|Apple-ID|identifiant Apple|Apple Kimli|معرّ?ف Apple",
     "LANG-04: Apple Account (glossary), never Apple ID"),
    # LANG-05 (D65): en is American; en-GB is derived with Config/Locale/en-GB-spelling.json and says cancelled.
    ("en", "all", r"\b[Cc]ancell(ed|ing)\b", "LANG-05: en is American (canceled, canceling)"),
    # LANG-06 (glossary "email"): one spelling of the word per localization. en, en-GB, it, id email; pt-BR, pt-PT, fr
    # e-mail; de E-Mail; es, es-MX correo; tr e-posta; hi ईमेल; ar البريد الإلكتروني. A {email} placeholder is not a word.
    *[(code, "all", r"(?i)\be-mails?\b", f"LANG-06 {code}: email, not e-mail (glossary)") for code in ("en", "en-GB", "it", "id")],
    *[(code, "all", r"(?<![{\w])[Ee]mails?\b(?!\})", f"LANG-06 {code}: e-mail (glossary)") for code in ("pt-BR", "pt-PT", "fr")],
    ("de", "all", r"(?<![{\w-])([Ee]mail|e-[Mm]ail|E-mail)(?![}\w])", "LANG-06 de: E-Mail (glossary)"),
    *[(code, "all", r"(?i)(?<![{\w])e-?mails?\b(?!\})|ई-मेल", f"LANG-06 {code}: the localization's own word (glossary)")
      for code in ("es", "es-MX", "tr", "hi", "ar")],
    # LANG-07 (glossary "treatment plan"): fr programme de soins; plan de soins is the nursing care plan in France.
    ("fr", "all", r"(?i)\bplans? de soins?\b", "LANG-07 fr: a treatment plan is programme de soins (glossary)"),
    # LANG-08 (glossary "quick replies" / "quick answers"): the ready-made messages are called what WhatsApp Business
    # calls them, and nothing else carries that name.
    ("tr", "all", r"(?i)\bhazır yanıt", "LANG-08 tr: quick replies are Hızlı yanıtlar, field answers Önerilen yanıtlar"),
    ("hi", "all", r"त्वरित उत्तर|झटपट जवाब", "LANG-08 hi: quick replies are त्वरित जवाब, field answers सुझाए गए जवाब"),
    # LANG-09 (glossary "save"): hi सहेजें / सहेजा गया, as iOS says it; never सेव करें (सेवा, service, is not matched).
    ("hi", "all", r"सेव(?!ा)", "LANG-09 hi: save is सहेजें (glossary), never सेव"),
    # LANG-10 (glossary "new (client badge)"): it prima visita is the medical first consultation; ar أول زيارة.
    ("it", "all", r"\b[Pp]rima visita\b", "LANG-10 it: Prima volta / primo appuntamento, never prima visita"),
    ("ar", "all", r"زيارة أولى", "LANG-10 ar: أول زيارة (glossary)"),
    # LANG-11 (glossary "check-in"): what a client sends after a visit has one name per localization, and never the
    # follow-up's name (es Seguimiento, ar متابعة). pt-BR, es-MX (es-419), it and en keep the loanword check-in; the
    # others write their own word (pt-PT notícias, es respuesta tras la visita, fr nouvelles, de Rückmeldung,
    # tr durum bildirimi, id kabar, hi हालचाल, ar رد بعد الزيارة). The follow-up collision is a CONTEXT_RULES rule.
    *[(code, "all", r"(?i)\bcheck-?ins?\b|चेक-इन", f"LANG-11 {code}: a check-in is the localization's own word (glossary)")
      for code in ("pt-PT", "es", "fr", "de", "tr", "id", "hi", "ar")],
    # LANG-12 (glossary "free registration"): the ten free clients are counted as registrations everywhere.
    ("it", "all", r"(?i)\bclienti gratuiti\b", "LANG-12 it: registrazioni gratuite (glossary)"),
    ("hi", "app", r"मुफ़्त पंजीकरण", "LANG-12 hi: मुफ़्त रजिस्ट्रेशन in the app (glossary); पंजीकरण stays for a licence and in legal texts"),
    ("es", "all", r"(?i)\bregistros? gratis\b", "LANG-12 es: registros gratuitos in Spain (glossary); gratis is es-MX's word"),
    # LANG-24 (translator w5-plancard): the free word goes with the registration, never with the clients ("clientes
    # grátis" reads as clients who are free), and auto-renewal is said with automatically ("se renueva solo" also reads
    # "only renews at the price", "renova sozinho" is too loose for App Review's renewal statement).
    *[(code, "all", r"(?i)\bclientes (grátis|gratis|gratuitos)\b", f"LANG-24 {code}: registros/cadastros grátis de clientes")
      for code in ("pt-BR", "pt-PT", "es-MX", "es")],
    ("fr", "all", r"(?i)\bclients gratuits\b", "LANG-24 fr: dossiers clients gratuits (the free word goes with the dossier)"),
    *[(code, "all", r"(?i)\bse renuevan? solos?\b", f"LANG-24 {code}: se renueva automáticamente") for code in ("es-MX", "es")],
    *[(code, "all", r"(?i)\brenova(m)? sozinh", f"LANG-24 {code}: renova(-se) automaticamente") for code in ("pt-BR", "pt-PT")],
    # LANG-25 (translator w5-snap): no word wider than its line at accessibility3, and one term for each idea. de a
    # booking request is Terminanfrage, a guardian sorgeberechtigt (the word of the guardian consent text).
    ("de", "all", r"(?i)buchungsanfrage", "LANG-25 de: a booking request is Terminanfrage (glossary)"),
    ("de", "all", r"(?i)erziehungsberechtigt", "LANG-25 de: a guardian is sorgeberechtigt (glossary)"),
    # LANG-26 (translator w5-left, glossary "booking request"): one term for a client's request from the booking page,
    # in the Inbox card, the request screen, Home, the Alerts empty state and the push alike.
    ("pt-BR", "all", r"(?i)\bpedidos? de reserva\b", "LANG-26 pt-BR: a booking request is pedido de agendamento (glossary)"),
    *[(code, "all", r"(?i)\bsolicitud(es)? de reserva\b", f"LANG-26 {code}: a booking request is solicitud de cita (glossary)")
      for code in ("es-MX", "es")],
    ("it", "all", r"(?i)\brichiest[ae] di appuntament[oi]\b", "LANG-26 it: a booking request is richiesta di prenotazione (glossary)"),
    ("fr", "all", r"(?i)\bdemandes? de rendez-vous\b", "LANG-26 fr: a booking request is demande de réservation (glossary)"),
    ("tr", "all", r"(?i)\brandevu iste[kğ]", "LANG-26 tr: a booking request is randevu talebi (glossary)"),
    ("id", "all", r"(?i)\bpermintaan (janji temu|pemesanan)\b", "LANG-26 id: a booking request is permintaan booking (glossary)"),
    ("hi", "all", r"अपॉइंटमेंट (अनुरोध|रिक्वेस्ट)", "LANG-26 hi: a booking request is बुकिंग अनुरोध (glossary)"),
    ("ar", "all", r"طلبات مواعيد", "LANG-26 ar: booking requests are طلبات الحجز / طلبات حجز (glossary)"),
    # LANG-15 (glossary "booking link" / "booking page", copywriter 2026-11-26): the link carries the page's word.
    ("id", "all", r"(?i)\btautan janji temu", "LANG-15 id: tautan pemesanan (glossary)"),
    # On the client pages "halaman janji temu" is the client's own appointment page (Bk-9), another page.
    ("id", "app", r"(?i)\bhalaman janji temu", "LANG-15 id: the booking page is halaman pemesanan (glossary)"),
    ("hi", "all", r"अपॉइंटमेंट (लिंक|पेज)", "LANG-15 hi: बुकिंग लिंक / बुकिंग पेज (glossary)"),
    ("ar", "all", r"(رابط|صفحة) المواعيد", "LANG-15 ar: رابط الحجز / صفحة الحجز (glossary)"),
    # LANG-16 (translator, 2026-11-26): an iOS setting is named as iOS 26 names it in that language (checked against
    # the strings of iOS's AccessibilitySettings bundle), and iOS 26 renamed Button Shapes to Show Borders.
    ("*", "all", r"Button Shapes|Formas d(os|e) [Bb]ot(ões|ones)|Forme pulsanti|Formes des boutons|Tastenformen|"
                 r"Düğme Şekilleri|Bentuk Tombol|बटन आकृतियाँ|أشكال الأزرار",
     "LANG-16: iOS 26 calls Button Shapes Show Borders (Mostrar Bordas, Rahmen einblenden, Sınırları Göster ...)"),
    ("tr", "all", r"Karşıtlığı Artır|Anahtar Denetimi", "LANG-16 tr: iOS says Kontrastı Artır and Anahtarla Denetim"),
    ("id", "all", r"Tingkatkan Kontras|Kontrol Alih\b", "LANG-16 id: iOS says Tambah Kontras and Kontrol Pengalihan"),
    ("ar", "all", r"التحكم الصوتي|التمييز بدون لون", "LANG-16 ar: iOS says التحكم بالصوت and التمييز دون لون"),
    # hi accessibility is ऐक्सेसिबिलिटी, the word of iOS's own Settings; सुलभता reads as "being easy to get".
    ("hi", "all", r"सुलभता|मोशन कम करें", "LANG-16 hi: ऐक्सेसिबिलिटी and गति घटाएँ, as iOS says them"),
    # LANG-17 (translator w5-t7a, 2026-11-27): one "Mark as" verb per language, the one iOS Mail and Podcasts use:
    # hi "<state> के रूप में चिह्नित (करें)", never मार्क; ar تمييز كـ, never تعليم / وضع علامة / تحديد كـ.
    ("hi", "all", r"मार्क(?=\s|$|[,।])", "LANG-17 hi: mark as is <state> के रूप में चिह्नित करें (iOS), never मार्क"),
    ("ar", "all", r"(?:ال)?تعليم\b|وضع علامة|(?:ال)?تحديد ?كم|معلَّم",
     "LANG-17 ar: mark as is تمييز كـ (iOS: تمييز كمقروءة), never تعليم / وضع علامة / تحديد كـ"),
    # LANG-18 (translator w5-t7a): hi the waitlist is प्रतीक्षा सूची (iOS's word, the screen title, the booking pages).
    ("hi", "all", r"वेटलिस्ट", "LANG-18 hi: the waitlist is प्रतीक्षा सूची (glossary)"),
    # LANG-20 (translator w5-t7a): de never starts a failure without its subject ("Konnte nicht ..."); it names the
    # object ("Foto konnte nicht gespeichert werden") or says "<Vorgang> fehlgeschlagen", as iOS does.
    ("de", "all", r"^Konnte nicht|· konnte nicht",
     "LANG-20 de: name the object (Foto konnte nicht ...) or write <Vorgang> fehlgeschlagen; never a bare Konnte nicht"),
    # LANG-14 (docs/07 §4.5): Turkish question particles and case suffixes follow the vowel of the word before them,
    # so they never sit right after a name placeholder (Ayşe mi, Burcu mu): "için mi", "adına mı", "adlı müşteri".
    ("tr", "all", r"(%(\d+\$)?@|\{\w+\}) m[iıuü]\b", "LANG-14 tr: no question particle right after a placeholder"),
    ("en", "all", r"\b(colour\w*|organis\w*|authoris\w*|recognis\w*|customis\w*|personalis\w*|prioritis\w*|"
                  r"summaris\w*|synchronis\w*|analys(e|ed|es|ing)|favourite\w*|centre\w*|tick|ticked|whilst|programme)\b",
     "en is American English"),
    ("en-GB", "all", r"\b(color\w*|\w{3,}iz(e|ed|es|ing)\b|favorite|center|waitlist|vacation|toward)\b",
     "en-GB is British English"),
    ("*", "all", r"^\s|\s$|  |\.\.\.", "no stray spaces; use … for an ellipsis"),
    ("*", "all", r"\w/(a|as|o|os|e|es|in|innen)\b|\((a|as|o|os|e|es|in|innen)\)", "no gender slashes or brackets"),
    # LANG-30 (docs/07 §4.10, glossary "portfolio"): one word in the app and on the client's page.
    ("es", "all", r"(?i)\bport(a|)folio\b", "LANG-30 es: porfolio (glossary)"),
    ("tr", "all", r"(?i)portföy", "LANG-30 tr: portfolyo (glossary)"),
    # LANG-31 (docs/07 §4.11, glossary "Settings (iPhone app)"): hi has one word for settings, the one iOS uses.
    ("hi", "all", r"सेटिंग्", "LANG-31 hi: settings are सेटिंग (iOS), never सेटिंग्स or सेटिंग्ज़"),
    ("fr", "all", r"Ouvrir les Réglages", "LANG-31 fr: Ouvrir Réglages, as iOS writes it"),
    ("pt-PT", "all", r"(?i)\bcarateres\b", "LANG-31 pt-PT: caracteres"),
    # LANG-36 (docs/07 §4.13): one o'clock is "la 1:00", so in Spanish no article stands before a time.
    ("es", "all", ES_HOUR, "LANG-36 es: no article before a time (la 1:00, las 2:00): (%@), límite: %@, fin: %@"),
    ("es-MX", "all", ES_HOUR, "LANG-36 es-MX: no article before a time (la 1:00, las 2:00): (%@), límite: %@, fin: %@"),
    # LANG-37 (docs/07 §4.13, glossary "version"): iOS's word.
    ("hi", "all", r"वर्ज़?न|वर्शन", "LANG-37 hi: version is संस्करण (glossary)"),
    # LANG-40 (docs/07 §4.14, glossary "country"): one word for country.
    ("ar", "all", r"(?<![ء-ي])[وبل]?(ال|لل)?دولة(?![ء-ي])", "LANG-40 ar: country is البلد (glossary), code رمز البلد"),
    # LANG-43 (docs/07 §4.14, glossary "appointment"): hi अपॉइंटमेंट is feminine.
    ("hi", "all", r"नया अपॉइंटमेंट", "LANG-43 hi: अपॉइंटमेंट is feminine: नई अपॉइंटमेंट"),
    # LANG-52 (docs/07 §4.21, glossary "device"): pt-BR her iPhone or iPad is an aparelho in the app; the booking pages
    # (Esquecer este dispositivo) and the legal texts keep dispositivo.
    ("pt-BR", "app", r"(?i)\bdispositivos?\b", "LANG-52 pt-BR: a device is aparelho in the app (glossary)"),
]


# Rules that need the English source to know what a word refers to: (localizations, English must match, English must
# not match or None, the localization must not match, why). Same exemptions as STYLE_RULES.
CONTEXT_RULES = [
    # LANG-02 (§4.4): a text about a form, and not about a record, never calls it by the client record's word.
    (("pt-BR",), r"(?i)\bforms?\b", r"(?i)\brecords?\b", r"(?i)\bfichas?\b",
     "LANG-02 pt-BR: a form is formulário, the health form formulário de saúde; ficha is the client record"),
    (("pt-PT",), r"(?i)\bforms?\b", r"(?i)\brecords?\b", r"(?i)\bfichas?\b",
     "LANG-02 pt-PT: a form is formulário, the health form questionário de saúde; ficha is the client record"),
    (("es", "es-MX"), r"(?i)\bforms?\b", r"(?i)\brecords?\b", r"(?i)\bfichas?\b",
     "LANG-02 es: a form is formulario, the health form cuestionario de salud; ficha is the client record"),
    (("it",), r"(?i)\bforms?\b", r"(?i)\brecords?\b", r"(?i)\bsched[ae]\b(?! client[ei]| trattamento)",
     "LANG-02 it: a form is modulo, the health form questionario salute; bare scheda is the client record"),
    # LANG-11: a check-in is not a follow-up.
    (("es", "es-MX"), r"(?i)\bcheck-?ins?\b", r"(?i)follow-?ups?|returns? due", r"(?i)\bseguimientos?\b",
     "LANG-11 es: a check-in is not a seguimiento (the follow-up, glossary)"),
    (("ar",), r"(?i)\bcheck-?ins?\b", r"(?i)follow-?ups?|returns? due", r"متابع",
     "LANG-11 ar: a check-in is رد بعد الزيارة, not متابعة (the follow-up, glossary)"),
    # LANG-13 (glossary "consent"): tr consent is onam; onay is a booking's approval or confirmation.
    (("tr",), r"\b[Cc]onsents?\b", None, r"(?i)\bonay", "LANG-13 tr: consent is onam (glossary), onay is approval"),
    # LANG-16 hi (glossary "share"): a control that opens the share sheet says शेयर करें, iOS's own Share; साझा stays
    # for what the client can see in Bello Hub ("क्लाइंट के साथ साझा") and for data that is never shared.
    (("hi",), r"^(Share\b|Shared\.$|Save or share\b)", r"(?i)\bwith (the )?clients?\b|\bwith anyone\b", r"साझा",
     "LANG-16 hi: a share-sheet action is शेयर करें (iOS); साझा is for what the client can see"),
    # LANG-19 (translator w5-t7a, glossary "archive"): hi archive is आर्काइव, iOS's word; संग्रहित is iOS's "stored".
    (("hi",), r"(?i)\barchiv", None, r"संग्रह(ि|ी)त", "LANG-19 hi: archive is आर्काइव (iOS); संग्रहित means stored"),
    # LANG-31 (glossary "Settings (iPhone app)"): the iPhone's Settings app is Configuración in Latin America.
    (("es-MX", "es-419"), r"\b([Oo]pen|[Ii]n) Settings\b", None, r"(?i)\bajustes\b",
     "LANG-31 es-MX: the iPhone's Settings app is Configuración"),
]

# LANG-56 (docs/07 §4.24): the key families of forms P3 to P7 that the native pass covers.
LANG56_KEYS = (r"^(consentEditor|consentNewVersion|consentVersions|consentPages|clientMode|linkStatus|"
               r"sendQueue\.(kind|message|line)\.(form|consent)|visitForm\.signHere|healthFormNext)")

# LANG-58 (docs/07 §4.26): the key families of forms P8 and P9 that the native pass covers.
LANG58_KEYS = (r"^(beforeVisit\.(care|health|consent|signHere|send)|consentCopy\.(print|imageUse|initials|footer\.inPerson)|"
               r"formSend\.batch|formLink\.message\.(several|item)|formPage\.suggestedIn|services?\.suggested|"
               r"visitForm\.next\.followUpPhotos|toast\.visitForm\.photosPlanned|sendQueue\.(kind|line|message)\.followUpPhotos)")

# LANG-61 (docs/07 §4.29): every key of the forms fix batch (w10-forms-fix) that the native pass covers.
LANG61_KEYS = r"^(" + "|".join(re.escape(key) for key in (
    "consent.which", "consent.which.none", "consent.which.note", "formSend.batch.messageNote", "formSend.all.mixed",
    "formSend.all.consents", "clientMode.header.short", "clientMode.choose.health.detail", "formsStart.ownForm.detail",
)) + r")$"

# LANG-60 (docs/07 §4.28): every key of the services build batches (w10-services-booking, w10-services-editor,
# services-onboarding) that the native pass covers.
LANG60_KEYS = r"^(" + "|".join(re.escape(key) for key in (
    "valueMissing.chip", "goOnline.missing.name", "goOnline.missing.link", "goOnline.missing.prices",
    "goOnline.missing.services", "goOnline.missing.hours", "goOnline.missing.address", "goOnline.missing.area",
    "bookingSettings.live.needs", "bookingSettings.live.noValue", "bookingSettings.live.allOff",
    "bookingSettings.live.noTime", "bookingSettings.live.noServices", "goOnline.seeMissing",
    "bookingSettings.missingLine", "bookingSettings.link.notOnlineMissing", "publish.blocked.noBookable",
    "publish.status.cantBook", "readiness.name", "readiness.name.hint", "readiness.services.review",
    "readiness.services.pricesNext", "readiness.services.setPrices", "readiness.services.none",
    "readiness.services.allOff", "readiness.services.noTime", "home.pageOffline.setPrices",
    "home.pageOffline.missing", "setPrices.open", "setPrices.title", "setPrices.save", "setPrices.next",
    "setPrices.intro", "setPrices.footnote", "setPrices.empty", "setPrices.error.load", "toast.setPrices.saved",
    "services.priceCard.price", "services.priceCard.priceJustForYou", "services.priceCard.onPage",
    "services.priceCard.lowestOption", "services.priceCard.sees", "services.priceCard.appearsWhenTyped",
    "services.priceCard.offUntilValue", "services.priceCard.onRequest", "services.priceCard.noPrice",
    "services.priceCard.mode.show", "services.priceCard.mode.startingFrom", "services.priceCard.mode.onRequest",
    "services.priceCard.mode.hide", "services.editor.saveAction", "services.editor.addTo",
    "services.editor.addTo.optionsDetail", "services.editor.addTo.extraTimeDetail", "services.reminders.title",
    "services.contra.summaryMore", "services.timing.title", "services.timing.remove", "services.options.remove",
    "services.delete.switchOff", "services.package.note", "addOns.editor.price", "addOns.editor.onPage",
    "addOns.row.with", "addOns.row.withEvery", "addOns.row.off", "services.row.off", "services.add.addOn.detail",
    "services.reorder", "services.blockMenu.newService", "services.blockMenu.label", "services.invitation.title",
    "services.invitation.message", "services.invitation.setPrices", "onb.services.laterNote", "onb.service.laterNote",
)) + r")$"

# LANG-65 (docs/07 §4.33): the keys of the W3 to W5 native pass.
LANG65_KEYS = r"^(" + "|".join(re.escape(key) for key in (
    "beforeVisit.markFailed", "note.appearsIn.visit", "note.appearsIn.importantToKnow", "note.appearsIn.appointmentDay",
    "newAppointment.note.live", "clientRecord.documents.remind", "more.row.quickReplies.count", "more.row.tags.count",
    "bookingSettings.fullPreview.failed", "privacy.where.sealedFact", "forms.detail.usage.toUpdate",
    "checkin.reaction.past", "newAppointment.hint.pickClient", "newAppointment.message.notNow", "profession.needOne",
    "privacy.where.photosFact", "bookingSettings.thumbnail.training", "bookingSettings.linked.inAvailability",
    "reschedule.title", "reschedule.done.title", "reschedule.error.save", "newAppointment.blockInstead",
)) + r")$"

# LANG-65: every "Shows in" line (docs/07 §4.33).
SHOWS_IN_KEYS = (r"^(note\.appearsIn\.|newAppointment\.note\.live$|fieldEditor\.showsIn$|(keepOnRecord|healthAnswer\.note|"
                 r"clientProfile\.important|recordHistory\.correction|sessionPlan\.note)\.live$|incident\.live(\.visit)?$)")

# LANG-65: every key that names her tags (glossary tag).
TAG_KEYS = r"^((onb\.)?tags\.|clientForm\.tags|more\.row\.tags|toast\.(tags|clients\.tagFailed)|clientPicker\.search$|export\.(csv\.tags|include\.clients\.subtitle)$)"

# LANG-69 (docs/07 §4.37): the keys of the W10 native pass.
LANG69_KEYS = r"^(" + "|".join(re.escape(key) for key in (
    "alerts.mailbox.checkin.delete.title", "alerts.mailbox.dismiss.message", "alerts.mailbox.dismiss.title",
    "alerts.mailbox.unmatched.chooseMessage", "alerts.mailbox.unmatched.message",
    "bookingRequest.decline.confirmTitle", "choice.action.edit", "clientEdit.deleteData.dialogMessage",
    "clientEdit.deleteData.dialogTitle", "clientMerge.confirmMessage", "clientMerge.confirmTitle",
    "clientMode.handBack.ask.title", "clientRecord.about.fieldOff", "clientRecord.about.fieldOff.hint",
    "common.add", "credentials.title", "deviceAccess.newKey.confirm.message", "deviceAccess.newKey.confirm.title",
    "devices.remove.confirm.message", "devices.remove.confirm.title", "fieldEditor.delete.message",
    "fieldEditor.inUse.hint", "followUpQueue.delivery.markedSent", "followUpQueue.delivery.opened",
    "followUpQueue.reason.reminder", "formIndicator.delete.confirm", "forms.delete.message", "forms.delete.title",
    "itemState.switchOff", "itemState.switchOn", "otherWorkspace.erase.confirmMessage",
    "otherWorkspace.erase.confirmTitle", "privacy.inboxKey.replace.confirm.message",
    "privacy.inboxKey.replace.confirm.title", "publish.stop.confirmMessage", "publish.stop.confirmTitle",
    "recordField.delete.client.message", "recordField.services.footer", "recordField.services.none",
    "recordTemplate.offNote", "recordTemplate.section.off", "recordTemplate.switchOff", "toast.recordField.off",
    "toast.recordField.on", "visitDetail.linkBooking", "visitDetail.setDay", "visitForm.deleteDraft.message",
    "visitForm.deleteDraft.title", "visitForm.missing.notice",
)) + r")$"

# LANG-69: every text that names her switch on a list item, the field sheet's service switches included.
SWITCH_KEYS = (r"^(itemState\.switch(Off|On)|recordTemplate\.(switchOff|section\.off|offNote)|"
               r"formTemplates\.(section\.off|offNote|orderNote)|fieldEditor\.(inUse\.hint|"
               r"delete\.message)|toast\.recordField\.(off|on)|clientRecord\.about\.fieldOff(\.hint)?|"
               r"recordField\.(delete\.client\.message|services\.(none|footer))|services\.delete\.switchOff)$")

# LANG-69: the confirmations that say "for good" in the title (D365) say it with one phrase per localization.
FOR_GOOD_KEYS = (r"^(alerts\.mailbox\.dismiss\.title|forms\.delete\.title|alerts\.mailbox\.checkin\.delete\.title|"
                 r"visitForm\.deleteDraft\.title|clientEdit\.deleteData\.dialogTitle|otherWorkspace\.erase\.confirmTitle)$")
FOR_GOOD = {"en": "for good", "en-GB": "for good", "pt-BR": "de vez", "pt-PT": "de vez", "es-MX": "para siempre",
            "es-419": "para siempre", "es": "para siempre", "it": "definitivamente", "fr": "définitivement",
            "de": "endgültig", "tr": "kalıcı olarak", "id": "secara permanen", "hi": "हमेशा के लिए", "ar": "نهائيًا"}

# LANG-70 (docs/07 §4.38): the W11 health form keys (D364).
LANG70_KEYS = r"^formTemplates\.(askHelp|orderNote|offNote|section\.off|versionNote|own\.deleteMessage)$"
# LANG-70: the word for one of the app's own health questions (glossary "ready-made question").
READY_MADE = {"en": "ready-made", "en-GB": "ready-made", "pt-BR": "pronta", "pt-PT": "predefinida",
              "es-MX": "predefinida", "es-419": "predefinida", "es": "predefinida", "it": "predefinita",
              "fr": "prédéfinie", "de": "vorgegebene", "tr": "Hazır", "id": "bawaan", "hi": "पहले से तैयार", "ar": "جاهز"}
# LANG-70: filled-in health forms in the version footnote keep the health form's word (LANG-33).
FILLED_HEALTH_FORMS = {"pt-PT": "questionários", "es-MX": "cuestionarios", "es-419": "cuestionarios",
                       "es": "cuestionarios", "it": "questionari", "fr": "questionnaires", "de": "Anamnesebögen"}
# LANG-70: "Switched off" over the questions agrees with them (feminine plural; ar the non-human plural).
SWITCHED_OFF_QUESTIONS = {"pt-BR": "Desativadas", "pt-PT": "Desativadas", "es-MX": "Desactivadas",
                          "es-419": "Desactivadas", "es": "Desactivadas", "it": "Disattivate", "fr": "Désactivées",
                          "ar": "غير مفعّلة"}

# Rules for one family of keys: (key pattern, localizations, pattern, must the text match it, why).
KEY_RULES = [
    # LANG-16 fr and LANG-21 it (translator w5-t7a): the app's apostrophe is the typographic one, as iOS writes it;
    # the toasts are checked because the whole family was written after the rule.
    (r"^toast\.", ("fr", "it"), r"'", False, "LANG-16/LANG-21: the app writes the typographic apostrophe ’"),
    # LANG-22 (translator w5-t7a): a treatment-plan toast stands alone, so where the bare word is also the
    # subscription (toast.plan.active) it says the glossary's full term.
    (r"^toast\.(plan\.(saved|saveFailed|finished|stopped|resumed)|visitForm\.planLinkFailed)$", ("hi",),
     r"ट्रीटमेंट प्लान", True, "LANG-22 hi: a treatment-plan toast says ट्रीटमेंट प्लान (glossary)"),
    (r"^toast\.(plan\.(saved|saveFailed|finished|stopped|resumed)|visitForm\.planLinkFailed)$", ("tr",),
     r"[Ss]eans plan", True, "LANG-22 tr: a treatment-plan toast says Seans planı (glossary)"),
    (r"^toast\.(plan\.(saved|saveFailed|finished|stopped|resumed)|visitForm\.planLinkFailed)$", ("ar",),
     r"خطة الجلسات", True, "LANG-22 ar: a treatment-plan toast says خطة الجلسات (glossary)"),
    # LANG-23 (translator w5-empty): a tr button built on the chosen term never starts with the lowercase term and
    # never leaves the plural term as a bare object, which would need the accusative after the placeholder (LANG-14).
    (r"^clients\.(addClient|importClients)$", ("tr",), r"^%(\d+\$)?@", False,
     "LANG-23 tr: write Yeni %@ ekle / İçe aktar: %@ (no lowercase start, no suffix after the term)"),
    # LANG-24 (translator w5-plancard): the ring's word sits under any count from 0 to 10 with no plural variants, so
    # it is the invariant grátis / gratis, never an adjective that agrees with one number (gratuito, gratuits, kostenlose).
    (r"^plan\.ring\.free$", ("pt-BR", "pt-PT", "es-MX", "es", "it", "fr", "de"), r"(?i)gratuit|kostenlos", False,
     "LANG-24: the ring word is the invariant grátis / gratis"),
    # LANG-24 de: the Plan and paywall link row must fit one line; "Nutzungsbedingungen" does not, AGB is the label
    # German buyers expect there (the opened document keeps its title).
    (r"^plan\.legal\.terms$", ("de",), r"^AGB$", True, "LANG-24 de: the Terms link in the Plan row is AGB"),
    # LANG-27 (translator w5-forms-a; pt-BR per D131 and the approved prototype's words table): Required on a question
    # agrees with pergunta / pregunta / domanda (feminine); pt-BR says Necessária (the owner's word list: "Necessária"
    # in place of "Obrigatória"), the others the trade's word; never the masculine Obrigatório / Obligatorio.
    (r"^(formBuilder\.question|formQuestion|formPreview)\.required$", ("pt-BR",),
     r"^(?i:necessária)$", True, "LANG-27 pt-BR: Required is Necessária (prototype words table, D131)"),
    (r"^(formBuilder\.question|formQuestion|formPreview)\.required$", ("pt-PT", "es-MX", "es", "it"),
     r"^(?i:obrigatória|obligatoria|obbligatoria)$", True, "LANG-27: Required agrees with the question (Obrigatória)"),
    # D135a (owner 2026-11-30): in Portuguese the completion state of an appointment or a plan session is
    # concluído / concluída, never feito / feita ("O que foi feito" and "agendamentos já feitos" are other keys).
    (r"^(appointment\.action\.(complete|undoComplete)|toast\.visit\.(markedCompleted|completed)|visitForm\.next\.markDone\..*"
     r"|appointment\.status\.completed|appointment\.plan\.finished|sessionPlan\..*|clientProfile\.plans?\..*"
     r"|exportRecord\.doc\.plan\..*)$", ("pt-BR", "pt-PT"), r"(?i)\bfeit[oa]s?\b", False,
     "D135a: a completed appointment or session is concluído/concluída, never feito/feita"),
    # LANG-31 (docs/07 §4.11): these languages do not use the bare @ as a noun; they say username.
    (r"^(photoPost\.handle\.add|socialHandle\.title)$", ("tr", "id", "hi", "ar"), r"@", False,
     "LANG-31: tr, id, hi and ar say username (kullanıcı adı, nama pengguna, यूज़रनेम, اسم المستخدم)"),
    # LANG-34 (docs/07 §4.13): "To see" never uses the word of the New-client filter beside it.
    (r"^(formAnswers\.toSee(\.count)?|clients\.filter\.toReview|clientRecord\.timeline\.(toSee|toReview)|forms\.row\.toSee)$",
     ("de", "tr", "ar"), r"(?i)\bneu|\byeni|جديد", False, "LANG-34: To see is Ungelesen / Okunmamış / للاطلاع, not new"),
    # LANG-34: the About place of a client is Infos in fr (À propos reads as "about this app").
    (r"^(clientRecord\.(section\.about|about\.title)|formRemember\.about|toast\.clientRecord\.savedInAbout)$", ("fr",),
     r"À propos", False, "LANG-34 fr: the About place is Infos / Infos sur %@"),
    # LANG-34: in ar everything a client sends through a form is إجابة; رد is the check-in or her own reply.
    (r"^forms?(Answers|Builder|Indicator|Links?|Question|Remember|Review|Send|Test)?\.", ("ar",),
     r"(?<![ء-ي])(ال|لل)?(رد|ردّ|ردود|ردّان|ردًّا)(?![ء-ي])", False, "LANG-34 ar: a client's answer is إجابة"),
    # LANG-34: in tr bağlantı is the link on these screens, so the connection is internet.
    (r"^form(Link|Send)\.", ("tr",), r"(?i)bağlantı (yok|bekleniyor)", False,
     "LANG-34 tr: the connection is internet where bağlantı is the link"),
    # LANG-29 (docs/07 §4.9, glossary "before and after"): the pair of words, photos and changed values alike.
    (BEFORE_AFTER_KEYS, ("tr",), r"\b(Önce|Sonra)\b", False, "LANG-29 tr: Öncesi / Sonrası, never Önce / Sonra"),
    (BEFORE_AFTER_KEYS, ("hi",), r"बाद में", False, "LANG-29 hi: After is बाद; बाद में is Later"),
    # LANG-38 (docs/07 §4.13): the sentence that goes with a link never starts a line with a mark; a closed link and the
    # source of an answer have their own words.
    (r"^(formLink\.message\.|shareLink\.message$|bookingRequest\.suggest\.shareMessage$)", ("fr",), r" [:?!;»]|« ", False,
     "LANG-38 fr: a no-break space (U+00A0) before : ? ! ; » and after «"),
    (r"^formLink\.step\.closed$", ("de", "fr", "it"), r"(?i)aktiv|acti[fv]|attiv", False,
     "LANG-38: a closed link is not the word of a link she turned off"),
    (r"^formRemember\.source$", ("de", "id"), r"Herkunft|Asal", False, "LANG-38: Quelle / Sumber, not the client's origin"),
    # LANG-39 (docs/07 §4.13): a change in the History.
    (r"^clientRecord\.timeline\.change\.", ("fr",), r" [:?!;»]|« ", False,
     "LANG-39 fr: a no-break space (U+00A0) before : ? ! ; » and after «"),
    (r"^clientRecord\.timeline\.change\.", ("hi",), r"खाली से|एक जवाब", False, "LANG-39 hi: पहले खाली, फिर and जवाब से"),
    (r"^clientRecord\.timeline\.change\.", ("ar",), r"من فارغ", False, "LANG-39 ar: من حقل فارغ إلى"),
    # LANG-40 (docs/07 §4.14): in these languages "the phone" is the device, so the import names the number.
    (r"^import\.issue\.phone(ExtraText|Spreadsheet|NotChecked)$", ("it", "fr", "de", "tr", "id", "hi", "ar"),
     r"(?i)num|nomor|नंबर|رقم", True, "LANG-40: the import names the phone number, not the phone"),
    # LANG-41 (docs/07 §4.14): what she left with Finish later is not a moved or canceled appointment.
    (r"^home\.today\.unfinished$", ("de", "id", "ar"), r"(?i)aufgehoben|verschoben|ditunda|مؤج", False,
     "LANG-41: left for later is not a moved or canceled appointment"),
    # LANG-41 es: "cerrar una cita" is to arrange one.
    (r"^(toClose\.title|home\.toSort\.visitToClose)$", ("es", "es-MX"), r"(?i)\bcitas?\b", False,
     "LANG-41 es: Visita por cerrar (cerrar una cita means to arrange it)"),
    # LANG-42 (docs/07 §4.14, glossary "register (a visit)"): one verb for registering a visit.
    (VISIT_VERB_KEYS, ("fr",), r"(?i)\b(not(er|ez|ée?)|remplir|complét)", False,
     "LANG-42 fr: a visit is enregistrée; noter beside a client reads as rating"),
    (VISIT_VERB_KEYS, ("de",), r"(?i)ein(zu|ge)?trag(en|t)|ausfüll|notier", False,
     "LANG-42 de: a visit is erfasst; eintragen is for a value or a booking made by hand"),
    (VISIT_VERB_KEYS, ("pt-BR", "pt-PT"), r"(?i)anot|preench|complet", False,
     "LANG-42 pt: registrar / registar a visit; preencher is for a field, anotar for a note"),
    (r"^clientRecord\.visit\.writtenThatDay$", ("pt-BR", "pt-PT"), r"(?i)anot", False,
     "LANG-42 pt: registrado / registado, never anotado, for a visit"),
    # LANG-44: a visit with no day of its own was registered, not written, in every language.
    (r"^clientRecord\.visit\.written(On|ThatDay)$", tuple(lib.LOCALIZATIONS),
     r"(?i)\bwritten|\bescrit|\bscritt|\bécrit|\bgeschrieben|yazıldı|\bditulis|लिखा गया|كُتب", False,
     "LANG-44: a visit is registered (LANG-42), not written"),
    # LANG-44 id: "Pesan" is the word of Message beside it.
    (r"^(clientRecord|followUpQueue)\.action\.book$", ("id",), r"^Pesan$", False,
     "LANG-44 id: Booking or Buat janji (Pesan is Message)"),
    # LANG-44 hi: देय is an amount to pay.
    (r"^(health\.review\.wasDueOn|clientRecord\.documents\.reviewDue)$", ("hi",), r"देय", False,
     "LANG-44 hi: a review होनी थी; देय is an amount to pay"),
    # LANG-45 (docs/07 §4.15): in pt-PT a reaction is anotada; registar is for a visit only.
    (r"^(alerts\.mailbox\.checkin\.logReaction|clientProfile\.record\.incident|incident\.(title|saved\.title)"
     r"|visitDetail\.incidents\.add|clientRecord\.visit\.incidents|toast\.visitForm\.reactionFailed"
     r"|treatmentFlow\.saved\.reaction\.message|preVisit\.patch\.reaction|scheduling\.warning\.patchReaction\.title)$",
     ("pt-PT",), r"(?i)regist", False, "LANG-45 pt-PT: a reaction is anotada; registar is for a visit"),
    # LANG-45: the form reads a product's amount back by its last word, so a unit is one word.
    (r"^productUnit\.", tuple(lib.LOCALIZATIONS), r"\s", False, "LANG-45: a product's unit is one word"),
    # LANG-46 (docs/07 §4.16): the answer, the client record and the link have one word on the form screens.
    (r"^forms?(Answers|Builder|Indicator|Links?|Question|Remember|Review|Send|Test)?\.", ("tr",), r"(?i)cevap", False,
     "LANG-46 tr: a client's answer is yanıt (glossary)"),
    (r"^formReview\.inRecord$", ("fr", "de", "tr", "id"), r"(?i)fiche|kartei|kayıt|catatan", False,
     "LANG-46: the client record is dossier / Akte / dosya / berkas (glossary)"),
    (r"^formLink\.(menu|expired\.)", ("pt-PT",), r"(?i)ligaç", False,
     "LANG-46 pt-PT: the link is link; ligação is the connection"),
    # LANG-47 (docs/07 §4.16): ما تغيّر alone also says "did not change".
    (r"^formReview\.filter\.changed", ("ar",), r"(^|\s)ما\s", False, "LANG-47 ar: the filter is التغييرات, never ما تغيّر"),
    # LANG-52 (docs/07 §4.21): "Keep both" agrees with "copies" (duplicates.confirm.title) where "both" has a gender.
    (r"^duplicates\.keep$", ("pt-BR", "pt-PT"), r"\bas duas\b", True, "LANG-52 pt: Keep both agrees with as cópias"),
    (r"^duplicates\.keep$", ("es", "es-MX", "es-419"), r"\blas dos\b", True, "LANG-52 es: Keep both agrees with las copias"),
    (r"^duplicates\.keep$", ("it",), r"\bentrambe\b", True, "LANG-52 it: Keep both agrees with le copie"),
    (r"^duplicates\.keep$", ("ar",), r"النسختين", True, "LANG-52 ar: Keep both names the two copies (النسختين)"),
    # LANG-53 (docs/07 §4.22): the paper she brings and the scan of it.
    (r"(?i)scan", ("ar",), r"^(?!.*ضوئي).*(^|\s)(ال)?مسح", False, "LANG-53 ar: a scan is مسح ضوئي; bare مسح is erase (§4.7)"),
    (r"^(formImport|consentScan|paper|ai\.menu)\.", ("it",), r"(?i)\b(sulla|dalla|della|la) carta\b", False,
     "LANG-53 it: the paper is il foglio; sulla carta also means in theory"),
    (r"^(formSend\.who\.|formImport\.review\.source|consentScan\.check$|forms\.empty\.)", ("fr",), r" [:?!;»]|« ", False,
     "LANG-53 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (r"^forms\.detail\.usage\.expired$", ("pt-BR", "pt-PT", "fr", "it", "id", "hi"), r"(?i)vencid|समय", False,
     "LANG-53: an expired link's count says the link's own word (Link expirado / scaduto / समाप्त)"),
    # LANG-56 (docs/07 §4.24): the native pass over forms P3 to P7 (consents, versions, client mode, link states).
    (LANG56_KEYS, ("fr", "it"), r"'", False, "LANG-56: the app writes the typographic apostrophe ’ (LANG-16, LANG-21)"),
    (LANG56_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-56 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (LANG56_KEYS, ("tr",), r"%(\d\$)?lld\.?['’]", False,
     "LANG-56 tr: no case suffix on a number placeholder (1'i, 2'yi): say Sürüm %lld olarak, or put the number after"),
    (LANG56_KEYS, ("ar",), r"الـiPhone", False, "LANG-56 ar: الـ iPhone with a space, as the rest of the app (§4.21)"),
    (LANG56_KEYS, ("hi",), r"क्लाइंट(?! (के|को))[^।]*(ता है|ेगा)", False,
     "LANG-56 hi: the client takes masculine plural verbs (देते हैं, करेंगे), LANG-01"),
    (LANG56_KEYS, ("pt-PT",), r"(?i)(^|[^\w])fotos?([^\w]|$)", False, "LANG-56 pt-PT: fotografia, the catalog's word (not foto)"),
    (r"^(clientMode|consentEditor|consentNewVersion|consentVersions)\.", ("it", "fr"), r"(?i)\bscheda\b(?! (di|cliente))|\bfiche\b", False,
     "LANG-56: scheda (but the client's: scheda di, scheda cliente) and fiche never name a card here (LANG-02)"),
    # LANG-58 (docs/07 §4.26): the native pass over forms P8 and P9 keeps the LANG-56 rules on its own families.
    (LANG58_KEYS, ("fr", "it"), r"'", False, "LANG-58: the app writes the typographic apostrophe ’ (LANG-16, LANG-21)"),
    (LANG58_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-58 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (LANG58_KEYS, ("tr",), r"%(\d\$)?lld\.?['’]", False, "LANG-58 tr: no case suffix on a number placeholder (LANG-56)"),
    (LANG58_KEYS, ("ar",), r"الـiPhone", False, "LANG-58 ar: الـ iPhone with a space, as the rest of the app (§4.21)"),
    (LANG58_KEYS, ("hi",), r"क्लाइंट(?! (के|को))[^।]*(ता है|ेगा)", False,
     "LANG-58 hi: the client takes masculine plural verbs (भेजते हैं, करते हैं), LANG-01"),
    (r"(?i)followUpPhotos", ("it",), r"(?i)controllo|follow-up", False,
     "LANG-58 it: follow-up photos are foto del risultato; controllo is the check visit and the check-in"),
    (r"(?i)followUpPhotos", ("de",), r"(?i)verlauf|nachher", False,
     "LANG-57 de: Fotos nach dem Termin (Verlauf is banned, Nachher is the camera's After kind)"),
    (r"^(beforeVisit\.signHere|beforeVisit\.health\.updateHere|clientMode\.fillHere)$", ("tr",), r"t( |:|$)", True,
     "LANG-58 tr: her buttons that hand the iPhone over are causative (imzalat, güncellet, doldurt)"),
    (r"^formLink\.message\.item\.form$", ("tr",), r"doldur", True, "LANG-58 tr: a form is filled (doldurmanız için), LANG-53"),
    # LANG-60 (docs/07 §4.28): the native pass over the services build.
    (LANG60_KEYS, ("fr", "it"), r"'", False, "LANG-60: the app writes the typographic apostrophe ’ (LANG-21)"),
    (LANG60_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-60 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (LANG60_KEYS, ("es-MX", "es-419"), r"(?i)\bagend(ar|e|es|en|an)\b", False,
     "LANG-60 es-MX: clients reservan (glossary booking), never agendan"),
    (r"^services\.(switchOff|delete\.switchOff|editor\.offeredHint)$", ("ar",), r"إيقاف", False,
     "LANG-60 ar: switching a service off is إلغاء التفعيل (pairs with تفعيل and غير مفعّلة, §4.7), never إيقاف"),
    (r"^services\.delete\.message$", ("ar",), r"إيقاف تشغيل", False, "LANG-60 ar: the switch is إلغاء تفعيلها"),
    # LANG-61 (docs/07 §4.29): the native pass over the forms fix batch.
    (LANG61_KEYS, ("fr", "it"), r"'", False, "LANG-61: the app writes the typographic apostrophe ’ (LANG-21)"),
    (LANG61_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-61 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (r"^formSend\.batch\.messageNote$", ("pt-BR", "pt-PT", "es-MX", "es-419", "es"), r"\beditar\b", True,
     "LANG-61: the message is edited with the Quick replies verb (editar)"),
    (r"^formSend\.batch\.messageNote$", ("de",), r"Bearbeiten", True, "LANG-61 de: Nachrichten bearbeiten, as Quick replies"),
    (r"^formSend\.batch\.messageNote$", ("tr",), r"düzenle", True, "LANG-61 tr: mesaj düzenlenir, as Quick replies"),
    (r"^consent\.which\.note$", ("id",), r"^Dianggap", True, "LANG-61 id: counts as is dianggap, never dihitung"),
    # LANG-65 (docs/07 §4.33): the native pass over the W3 to W5 keys.
    (LANG65_KEYS, ("fr", "it"), r"'", False, "LANG-65: the app writes the typographic apostrophe ’ (LANG-16, LANG-21)"),
    (LANG65_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-65 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (TAG_KEYS, ("de",), r"\bTags?\b|Etikett", False, "LANG-65 de: a tag is a Markierung (Tag is a day; glossary tag)"),
    (TAG_KEYS, ("ar",), r"وسم|وسوم", False, "LANG-65 ar: a tag is تصنيف (glossary tag)"),
    (TAG_KEYS, ("id",), r"(?i)\btag\b", False, "LANG-65 id: a tag is label (glossary tag)"),
    (SHOWS_IN_KEYS, ("hi",), r"^इनमें दिखता है", True, "LANG-65 hi: every Shows in line opens with इनमें दिखता है"),
    (SHOWS_IN_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-65 fr: a no-break space (U+00A0) before : and inside « » (LANG-38)"),
    # LANG-67 (docs/07 §4.35): the strongest reaction chip is her own everyday word, never a clinical grade.
    (r"^incident\.severity\.severe$", ("pt-BR", "pt-PT", "es-MX", "es", "it", "fr", "de", "hi"),
     r"(?i)grave|sévère|schwer|गंभीर", False, "LANG-67: the strongest reaction chip is Forte / Fuerte / Stark / तेज़"),
    (r"^reschedule\.(title|done\.title|error\.save)$", ("tr",), r"(?i)ertel", False,
     "LANG-65 tr: a visit moved is taşındı (it can move earlier); ertelemek is to postpone"),
    (r"^clientRecord\.documents\.remind$", ("it",), r"^Sollecita$", True,
     "LANG-65 it: Remind is Sollecita; Ricorda is Remember (rememberAlways.remember)"),
    (r"^more\.row\.quickReplies\.count$", ("de",), r"Schnellantwort", True,
     "LANG-65 de: the count says the row title's noun (Schnellantwort), never fertige Antwort"),
    # LANG-68 (docs/07 §4.36): her "From" price has the booking page's words (price.from), because the W9 picker hint
    # quotes it; tr needs no suffix after the amount, and hi agrees with the feminine अपॉइंटमेंट.
    (r"^services\.price\.from$", ("tr",), r"^%@ ve üzeri$", True, "LANG-68 tr: From is %@ ve üzeri, as the page writes it"),
    (r"^services\.price\.from$", ("id",), r"^Mulai dari %@$", True, "LANG-68 id: From is Mulai dari %@, as the page writes it"),
    (r"^newAppointment\.booked\.title$", ("hi",), r"गई", True, "LANG-68 hi: अपॉइंटमेंट is feminine (बुक हो गई)"),
    # LANG-69 (docs/07 §4.37): the W10 native pass. One switch verb per language on every list item: pt never
    # (des)ligar (Ligar is also Call), ar the root of إلغاء التفعيل (LANG-63), never إيقاف or تشغيل but for a pause.
    (LANG69_KEYS, ("fr", "it"), r"'", False, "LANG-69: the app writes the typographic apostrophe ’ (LANG-16, LANG-21)"),
    (LANG69_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-69 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
    (SWITCH_KEYS, ("pt-BR", "pt-PT"), r"(?i)\b(des)?lig", False,
     "LANG-69 pt: a list item is ativado / desativado (Ativar, Desativar), never ligado: Ligar is also Call"),
    (r"^visitDetail\.linkBooking$", ("pt-PT",), r"(?i)\bligar", False, "LANG-69 pt-PT: Associar, never Ligar (also Call)"),
    (SWITCH_KEYS, ("ar",), r"إيقاف(?!ه? ?(ال)?مؤقت)|تشغيل", False,
     "LANG-69 ar: the switch is إلغاء التفعيل / تفعيل (LANG-63); إيقاف only for a pause (إيقاف مؤقت)"),
    # LANG-70 (docs/07 §4.38): the W11 health form keys.
    (LANG70_KEYS, ("fr", "it"), r"'", False, "LANG-70: the app writes the typographic apostrophe ’ (LANG-16, LANG-21)"),
    (LANG70_KEYS, ("fr",), r" [:?!;»]|« ", False, "LANG-70 fr: a no-break space (U+00A0) before : ? ! ; » and after « (LANG-38)"),
]
KEY_RULES += [(FOR_GOOD_KEYS, (code,), re.escape(words), True,
               f"LANG-69 {code}: \"for good\" in a confirmation title is {words}, as in the others (D365)")
              for code, words in FOR_GOOD.items()]
KEY_RULES += [(r"^formTemplates\.orderNote$", (code,), re.escape(words), True,
               f"LANG-70 {code}: one of the app's own health questions is {words} (glossary ready-made question)")
              for code, words in READY_MADE.items()]
KEY_RULES += [(r"^formTemplates\.versionNote$", (code,), re.escape(words), True,
               f"LANG-70 {code}: filled-in health forms are {words}, the health form's word (LANG-33)")
              for code, words in FILLED_HEALTH_FORMS.items()]
KEY_RULES += [(r"^formTemplates\.section\.off$", (code,), "^" + re.escape(words) + "$", True,
               f"LANG-70 {code}: Switched off over the questions agrees with them: {words}")
              for code, words in SWITCHED_OFF_QUESTIONS.items()]

# LANG-45, LANG-47: keys that say the same thing, so every localization has the same words in both.
SAME_WORDS = [("visitForm.row.needed", "fieldEditor.required"),
              ("clientRecord.about.readOnly", "forms.row.readOnly"),
              ("alerts.mailbox.imported.done", "deletedElsewhere.done"),
              ("credentials.title", "bookingSettings.thumbnail.training")]

# LANG-52 (docs/07 §4.21, D208, D211): one verb, the client merge screen's, so every localization has the first key's
# words inside each of the others (case aside).
# LANG-60 (docs/07 §4.28): the on-request option is the same words in her list, Set prices and what clients see;
# Set prices' intro quotes the No price chip.
SAME_VERB = [("duplicates.merge", ("clientMerge.title", "clients.doubled.message")),
             ("services.priceCard.mode.onRequest",
              ("services.price.onRequest", "services.priceCard.onRequest", "setPrices.footnote")),
             ("valueMissing.chip", ("setPrices.intro",))]

# LANG-64 (docs/07 §4.32, W7 copy pass): the spare key never takes the word iOS uses for Apple's own Recovery Key (the
# Passwords app labels such entries, and the Apple Account Recovery Key is also a 28-character code).
APPLE_RECOVERY_KEY = {"en": "recovery key", "en-GB": "recovery key", "pt-BR": "chave reserva",
                      "pt-PT": "chave de recuperação", "es-MX": "clave de recuperación",
                      "es-419": "clave de recuperación", "es": "clave de recuperación", "it": "chiave di recupero",
                      "fr": "clé de secours", "de": "wiederherstellungsschlüssel", "tr": "kurtarma anahtar",
                      "id": "kunci pemulihan", "hi": "रिकवरी[- ]की", "ar": "مفتاح الاسترداد"}
SPARE_KEY_KEYS = re.compile(r"^(recoveryKey\.|deviceAccess\.approve\.useRecoveryKey$|account\.delete\.done\..*Key)")
# K7 quotes K20's button letter for letter (W7 copy pass): the quote in deviceApproval.expired is the button's words.
QUOTED_BUTTONS = [("deviceAccess.expired.newNumber", "deviceApproval.expired")]


def check_spare_key(catalog, errors):
    for key, entry in sorted(catalog.get("strings", {}).items()):
        if not SPARE_KEY_KEYS.match(key):
            continue
        for code, word in APPLE_RECOVERY_KEY.items():
            for text in lib.entry_values(entry.get("localizations", {}).get(code)).values():
                if re.search(word, text.casefold()):
                    errors.append(f"style: {key} [{code}] uses Apple's Recovery Key word; say the spare key (LANG-64)")


def check_quoted_buttons(catalog, errors):
    def text(key, code):
        entry = catalog.get("strings", {}).get(key, {}).get("localizations", {}).get(code)
        return next(iter(lib.entry_values(entry).values()), "")

    for button, sentence in QUOTED_BUTTONS:
        for code in lib.LOCALIZATIONS:
            label, quoting = text(button, code), text(sentence, code)
            quoted = [part.strip() for part in re.findall(r"[“„«]([^”“»]+)[”“»]", quoting)]
            if label and quoting and label not in quoted:
                errors.append(f"style: {sentence} [{code}] must quote {button} letter for letter (LANG-64)")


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


# A catalog key next to its English draft in Swift: LocalizedStringResource("key", defaultValue: "…"), String(localized:
# "key", defaultValue: "…"), or a helper that takes both positionally (PreVisitLines' text("key", "…")).
DEFAULT_VALUE_PAIR = re.compile(r'"([a-z][A-Za-z0-9]*(?:\.[A-Za-z0-9]+)+)"\s*,\s*(defaultValue:\s*)?(?=")')
CATALOG_PLACEHOLDER = re.compile(r"%%|%(\d+\$)?(?:l{0,2}[dDuUxX]|@|[fFeEgG]|\.\d+f)")


def swift_literal(text, start):
    """The raw body of the Swift string literal that opens at text[start] and the index after it. Multi-line literals
    lose the closing delimiter's indentation on every line, as the compiler does."""
    multi = text.startswith('"""', start)
    index = text.index("\n", start) + 1 if multi else start + 1
    body = index
    while True:
        char = text[index]
        if char == "\\" and text[index + 1] == "(":
            index = skip_interpolation(text, index + 2)
        elif char == "\\":
            index += 2
        elif multi and text.startswith('"""', index):
            line_start = text.rfind("\n", 0, index) + 1
            indent = text[line_start:index]
            lines = text[body:line_start].split("\n")[:-1]
            return "\n".join(line[len(indent):] if line.startswith(indent) else line.lstrip() for line in lines), index + 3
        elif not multi and char == '"':
            return text[body:index], index + 1
        elif not multi and char == "\n":
            raise ValueError("unterminated string literal")
        else:
            index += 1


def skip_interpolation(text, index):
    """Index just after the ")" that closes an interpolation whose expression starts at text[index]."""
    depth = 1
    while depth:
        char = text[index]
        if char == '"':
            _, index = swift_literal(text, index)
            continue
        depth += {"(": 1, ")": -1}.get(char, 0)
        index += 1
    return index


def swift_pattern(raw):
    """A literal's text with its escapes resolved and the n-th interpolation written %n$ (the catalog's argument)."""
    out, index, argument = [], 0, 0
    escapes = {"n": "\n", "t": "\t", "0": "\0", "\\": "\\", '"': '"', "'": "'", "\n": ""}
    while index < len(raw):
        char = raw[index]
        if char == "\\" and raw[index + 1] == "(":
            argument += 1
            out.append(f"%{argument}$")
            index = skip_interpolation(raw, index + 2)
        elif char == "\\" and raw[index + 1] == "u":
            close = raw.index("}", index)
            out.append(chr(int(raw[index + 3:close], 16)))
            index = close + 1
        elif char == "\\":
            # A backslash at the end of a multi-line literal's line joins it to the next one.
            out.append(escapes.get(raw[index + 1], raw[index + 1]))
            index += 2
        else:
            out.append(char)
            index += 1
    return "".join(out)


def catalog_pattern(text):
    """A catalog value with each printf placeholder written %n$ (its argument) and %% as a plain %."""
    counter = iter(range(1, 100))

    def argument(match):
        if match.group(0) == "%%":
            return "%"
        return f"%{match.group(1)}" if match.group(1) else f"%{next(counter)}$"
    return CATALOG_PLACEHOLDER.sub(argument, text)


def default_value_problems(relative, text, english):
    """Swift defaultValues that differ from the catalog's English. The catalog wins at run time, so a stale draft only
    misleads the next reader; the copywriter's English lives in the batch files, and the Swift copy follows it."""
    found = []
    for match in DEFAULT_VALUE_PAIR.finditer(text):
        key, labelled = match.group(1), bool(match.group(2))
        if key not in english:
            continue
        raw, _ = swift_literal(text, match.end())
        value = swift_pattern(raw)
        if not labelled and KEY_RE.match(value):
            continue  # two keys in a list, not a key and its draft
        expected = catalog_pattern(english[key])
        if value != expected:
            line = text.count("\n", 0, match.start()) + 1
            found.append(f"{relative}:{line}: defaultValue of {key} is \"{value}\"; the catalog en is \"{expected}\" "
                         "(%n$ is the n-th interpolation)")
    return found


def english_values(catalog):
    english = {}
    for key, entry in catalog.get("strings", {}).items():
        values = lib.entry_values(entry.get("localizations", {}).get(lib.SOURCE_LANGUAGE))
        if values:
            english[key] = values.get(None, values.get("other", ""))
    return english


def check_default_values(catalog, errors):
    english = english_values(catalog)
    for path in swift_files(*SOURCE_DIRS):
        with open(path, encoding="utf-8") as handle:
            errors.extend(default_value_problems(os.path.relpath(path, lib.ROOT), handle.read(), english))


def self_test():
    """Proves the defaultValue comparison reads Swift literals the way the compiler does."""
    english = {"a.one": "Hi %@, %lld left", "a.two": "On the form: %2$@. For %1$@.", "a.three": "Save %lld%%",
               "a.four": "One line and the next."}
    good = ('LocalizedStringResource("a.one", defaultValue: "Hi \\(name(of: "x")), \\(count) left")\n'
            'text("a.three", "Save \\(percent)%")\n'
            'String(localized: "a.four", defaultValue: """\n    One line \\\n    and the next.\n    """)\n'
            '["a.one", "a.two"]')
    stale = 'LocalizedStringResource("a.two", defaultValue: "For \\(service). On the form: \\(list).")'
    if default_value_problems("Sample.swift", good, english):
        print("self-test: a matching defaultValue was reported: " + "; ".join(
            default_value_problems("Sample.swift", good, english)), file=sys.stderr)
        return 1
    if not default_value_problems("Sample.swift", stale, english):
        print("self-test: a stale defaultValue was not reported", file=sys.stderr)
        return 1
    if not button_case_problems("formReview.update.confirm", [("de", "aktualisieren")]) or button_case_problems(
            "formReview.update.confirm", [("de", "Feld aktualisieren"), ("tr", "iPhone'u kullan")]):
        print("self-test: the button capital rule read a sample wrong", file=sys.stderr)
        return 1
    print("strings check self-test: ok")
    return 0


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
            if pattern == ES_HOUR and OLD_DEFAULT.match(key):
                continue
            languages = lib.LOCALIZATIONS if language == "*" else [language]
            for code in languages:
                for text in lib.entry_values(entry.get("localizations", {}).get(code)).values():
                    match = re.search(pattern, text)
                    if match:
                        errors.append(f"style: {key} [{code}] \"{match.group(0)}\": {why}")
        if key in LANG_PENDING or key in LANG_EXAMPLES:
            continue
        english = " ".join(lib.entry_values(entry.get("localizations", {}).get(lib.SOURCE_LANGUAGE)).values())
        for codes, about, unless, pattern, why in CONTEXT_RULES:
            if not re.search(about, english) or unless and re.search(unless, english):
                continue
            for code in codes:
                for text in lib.entry_values(entry.get("localizations", {}).get(code)).values():
                    match = re.search(pattern, text)
                    if match:
                        errors.append(f"style: {key} [{code}] \"{match.group(0)}\": {why}")
        for family, codes, pattern, must, why in KEY_RULES:
            if not re.search(family, key):
                continue
            for code in codes:
                for text in lib.entry_values(entry.get("localizations", {}).get(code)).values():
                    match = re.search(pattern, text)
                    if bool(match) != must:
                        found = match.group(0) if match else text
                        errors.append(f"style: {key} [{code}] \"{found}\": {why}")
    for first, second in SAME_WORDS:
        for code in lib.LOCALIZATIONS:
            words = [lib.entry_values(catalog["strings"].get(key, {}).get("localizations", {}).get(code))
                     for key in (first, second)]
            if words[0] != words[1]:
                errors.append(f"style: {second} [{code}] must have the words of {first} (LANG-45)")
    for source, targets in SAME_VERB:
        for code in lib.LOCALIZATIONS:
            verb = " ".join(lib.entry_values(catalog["strings"].get(source, {}).get("localizations", {}).get(code))
                            .values()).casefold()
            for target in targets:
                text = " ".join(lib.entry_values(catalog["strings"].get(target, {}).get("localizations", {}).get(code))
                                .values()).casefold()
                if verb and text and verb not in text:
                    errors.append(f"style: {target} [{code}] must say the verb of {source} (LANG-52)")


# LANG-30 (docs/07 §4.10): a text that quotes a label quotes it letter for letter, in that language's quotation marks,
# and the sentence about who sees the photos is the same in its two places (it opens the second one).
QUOTE_MARKS = {"de": "„{}“", "fr": "« {} »", "ar": "«{}»"}
QUOTED_LABELS = {"exportRecord.photos.detail": [f"treatmentFlow.photos.visibility.{name}"
                                               for name in ("client", "portfolio", "private")]}
PHOTO_SENTENCE = "recordHistory.photos.private"
PHOTO_SENTENCE_OPENS = ("clientRecord.photos.privateNote",)


def check_quoted_labels(catalog, errors):
    def text(key, code):
        entry = catalog.get("strings", {}).get(key, {}).get("localizations", {}).get(code)
        return next(iter(lib.entry_values(entry).values()), "")

    for code in lib.LOCALIZATIONS:
        for key, labels in QUOTED_LABELS.items():
            for label in labels:
                quoted = QUOTE_MARKS.get(code, "“{}”").format(text(label, code))
                if quoted not in text(key, code):
                    errors.append(f"quoted label: {key} [{code}] does not say {quoted} ({label})")
        for key in PHOTO_SENTENCE_OPENS:
            if not text(key, code).startswith(text(PHOTO_SENTENCE, code) + " "):
                errors.append(f"same sentence: {key} [{code}] does not open with {PHOTO_SENTENCE}")


# A button's label starts with a capital in every language that capitalizes sentences (owner, 2026-11-30: German
# "aktualisieren" on Form review's primary button, D139g). Button keys are named by what they do; a label may start
# with a brand written in lowercase (iPhone, iCloud) or a placeholder (a name, which brings its own capital).
BUTTON_KEY = re.compile(r"(?:\.|^)(?:button|confirm|save|cancel|done|add|edit|delete|retry|action|cta|continue|close|send|"
                        r"book|restore|change|clear|choose|open|share|start|next|back|skip|undo|remove|archive|reveal|"
                        r"update|accept|decline|allow|create|import|export)$|(?:Button|Action|CTA)$")
BUTTON_CASE_LANGUAGES = ("de", "fr", "es", "es-MX", "es-419", "it", "pt-BR", "pt-PT", "tr", "id", "en", "en-GB")
LOWERCASE_BRAND = re.compile(r"^i(?:Phone|Cloud|Message|Pad)")


def button_case_problems(key, values):
    """The languages whose label for a button key starts with a lowercase letter."""
    if not BUTTON_KEY.search(key):
        return []
    return [f"button: {key} [{code}] \"{text}\" starts lowercase; a button label starts with a capital"
            for code, text in values if text[:1].islower() and not LOWERCASE_BRAND.match(text)]


def check_button_case(catalog, errors):
    for key, entry in sorted(catalog.get("strings", {}).items()):
        localizations = entry.get("localizations", {})
        values = [(code, text) for code in BUTTON_CASE_LANGUAGES
                  for text in lib.entry_values(localizations.get(code)).values()]
        errors.extend(button_case_problems(key, values))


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
    rules = [(language, pattern, why) for language, scope, pattern, why in STYLE_RULES if scope != "app"]
    rules += [(language, pattern, "client texts use the polite address") for language, pattern in CLIENT_ADDRESS]
    # The lazy chunks (web/src/i18n/parts/<part>/<code>.json) are read by clients too (LANG-58: the hi copy page said
    # सेव करें because only the main file was checked).
    parts = sorted(os.path.join(folder, "parts", name) for name in os.listdir(os.path.join(folder, "parts"))
                   if os.path.isdir(os.path.join(folder, "parts", name)))
    for code in lib.LOCALIZATIONS:
        path = os.path.join(folder, code + ".json")
        if not os.path.exists(path):
            continue
        with open(path, encoding="utf-8") as handle:
            values = json.load(handle)
        for part in parts:
            part_path = os.path.join(part, code + ".json")
            if os.path.exists(part_path):
                with open(part_path, encoding="utf-8") as handle:
                    values = {**values, **json.load(handle)}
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
            elif language.startswith("es") and re.search(ES_HOUR, messages[kind]):
                errors.append(f"message-templates: {language} '{kind}' has an article before a time (LANG-36)")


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


SECONDARY_KEY = re.compile(r'"([a-z][A-Za-z0-9]*(?:\.[A-Za-z0-9]+)+)"')


def secondary_text_keys():
    """The keys of every screen intro and section subtitle in Screens/ (COPY-1, DESIGN.md "Secondary text"): the
    argument of `ScreenIntro(`, the `subtitle:` of a `SettingsSection(` or an `OnboardingStepLayout(`, and the
    `intro:` of a `ChangeConfirmSheet(`, which it draws as a ScreenIntro (within the three lines a call takes at
    most)."""
    found = {}
    for path in swift_files("BelloHub/Screens"):
        with open(path, encoding="utf-8") as handle:
            lines = handle.read().split("\n")
        for index, line in enumerate(lines):
            segments = []
            if "ScreenIntro(" in line:
                segments.append(line.split("ScreenIntro(", 1)[1])
            if "SettingsSection(" in line or "OnboardingStepLayout(" in line:
                window = " ".join(lines[index:index + 3])
                if "subtitle:" in window:
                    segments.append(re.split(r"\)\s*\{|,\s*[a-zA-Z]+:", window.split("subtitle:", 1)[1])[0])
            if "ChangeConfirmSheet(" in line:
                window = " ".join(lines[index:index + 3])
                if "intro:" in window:
                    segments.append(re.split(r",\s*[a-zA-Z]+:", window.split("intro:", 1)[1])[0])
            for segment in segments:
                for key in SECONDARY_KEY.findall(segment):
                    found.setdefault(key, os.path.relpath(path, lib.ROOT))
    return found


def check_secondary_text(errors):
    """Every screen intro and section subtitle is measured by BelloHubTests SecondaryTextFitTests (one line on an
    iPhone 15 Pro), and the test lists no key the screens no longer show that way."""
    test = os.path.join(lib.ROOT, "BelloHubTests", "DesignSystem", "SecondaryTextFitTests.swift")
    with open(test, encoding="utf-8") as handle:
        block = re.search(r"oneLineKeys = \[(.*?)\]", handle.read(), re.S)
    listed = set(re.findall(r'"([^"]+)"', block.group(1) if block else ""))
    found = secondary_text_keys()
    for key, path in sorted(found.items()):
        if key not in listed:
            errors.append(f"{path}: {key} is a screen intro or section subtitle; list it in oneLineKeys in "
                          "SecondaryTextFitTests")
    for key in sorted(listed - set(found)):
        errors.append(f"SecondaryTextFitTests lists {key}, which no ScreenIntro or section subtitle shows")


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
    if "--self-test" in sys.argv:
        sys.exit(self_test())
    errors = []
    catalog = lib.load_catalog()
    check_catalog(catalog, "Localizable", errors)
    if os.path.exists(lib.INFOPLIST_CATALOG):
        check_catalog(lib.load_catalog(lib.INFOPLIST_CATALOG), "InfoPlist", errors)
    check_code(catalog, errors)
    check_default_values(catalog, errors)
    check_style(catalog, errors)
    check_button_case(catalog, errors)
    check_quoted_labels(catalog, errors)
    check_spare_key(catalog, errors)
    check_quoted_buttons(catalog, errors)
    check_docs_strings(errors)
    check_web_style(errors)
    check_navigation_titles(errors)
    check_secondary_text(errors)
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
