#!/usr/bin/env python3
"""Usage: scripts/check-professions.py

Two checks.

1. The profession catalogs in BelloHub/Resources/Professions (docs/07-LOCALIZATION.md section 5): all fourteen
   localizations exist, every profession is present in the same order, every localization has the same keys, every name
   is filled, keys are unique within each kind (tags, fields), and every profession has its ready-made categories (the
   same keys in every language, each named) and at least one record field on. No name or quick answer carries a word
   LANG-49 refuses (docs/07 section 4.18: German slashes, the French bracket order, protected titles, client gender). Quick answers (a field's `tags`, a profession's `reactionTags` and
   `aftercareTags`) come in the same number as in English, each filled, at most 32 characters and once per list (spaces
   and letter case aside). Structure (defaults, colors) must match the English file. For forms and consents: every
   profession has D191's `consentSelfie` (required for injectables, suggested for tattoo and PMU, off for the rest), a
   known `clientTerm` when it has one (12.5), and `photoPresets` (1 to 4 photos) and `fileSuggestions` with keys of
   its own and each title and line filled; waxing suggests no photo (forms plan section 10 item 4).

2. The suggested services in BelloHub/Resources/Services (docs/07-LOCALIZATION.md section 5.1): 24 countries x 13
   professions, 6 to 12 services each, each a known concept of that profession, once per list, with its minutes;
   the preselected ones are one or two of the list; every concept (and every retired one) is in one of its profession's
   categories, every category has a concept, and every concept is offered somewhere and has a name in all fourteen
   localizations; a suggestion with options (D183) has 1 to 20 of them, each with its minutes and a name in all
   fourteen localizations, and says whether the client picks one or more; regional wordings belong to a country and an offered concept, in a language several countries speak
   (LANG-32); the words LANG-32 refuses are in no name; no two services a professional can see
   together read the same, even with two professions chosen; follow-up weeks and photo reminders exist only where they
   came from a service that existed before. `--differences` prints what each country has that the others do not.
"""
import json
import os
import re
import sys
from itertools import combinations

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
DIR = os.path.join(ROOT, "BelloHub", "Resources", "Professions")
SERVICES = os.path.join(ROOT, "BelloHub", "Resources", "Services")
REGIONS = os.path.join(ROOT, "BelloHub", "Resources", "Regions", "regions.json")
LOCALIZATIONS = ["pt-BR", "pt-PT", "es-MX", "es-419", "es", "en", "en-GB", "it", "fr", "de", "tr", "id", "hi", "ar"]
PROFESSIONS = ["esthetician", "hair", "lash", "nail", "makeup", "tattoo", "barber", "massage", "waxing", "braids",
               "injectables", "footcare", "other"]
COLORS = {"rose", "sage", "peach", "sand"}
INTAKE = {"healthHistory", "consentForm", "patchTestLog"}
# D191: the selfie of a consent by link, one rule per profession (every other profession is "off").
CONSENT_SELFIE = {"injectables": "required", "tattoo": "suggested"}
# Forms plan 12.5: the word the setup suggests for the people she sees (ClientTerm raw values).
CLIENT_TERMS = {"client", "patient", "student", "guest"}
# Forms plan section 10 item 4: the areas are intimate, so waxing never suggests a photo.
NO_PHOTO_PRESETS = {"waxing"}
PRESET_TITLE_LIMIT = 32
PRESET_DETAILS_LIMIT = 160
MARKETS = 24
SERVICES_MIN = 6
SERVICES_MAX = 12
NAME_LIMIT = 48
LONG_DASH = chr(0x2014)
# LANG-32 (docs/07 section 4.12): words no service name carries, by localization ("*" is every one).
REFUSED = {
    "*": (r"(?i)d[eé]to(x|ks)|डिटॉक्स|ديتوكس", "a health claim (detox); the service is the purifying facial"),
    "it": (r"(?i)\b(uomo|donna|bambino)\b", "says who the client is; write Taglio capelli, Taglio bambini"),
    "fr": (r"(?i)\b(homme|femme)\b|diagnostic", "says who the client is, or reads clinical (Bilan de peau)"),
    "de": (r"(?i)\b(herren|damen)", "says who the client is; write Haarschnitt"),
    "ar": (r"رجالي|نسائي|تدليك", "says who the client is (رجالي), or the massage word is not مساج"),
    "tr": (r"(?i)kirpik bakım", "a lash fill is Dolgu, the word of the profession catalog"),
    "id": (r"(?i)janggut", "the beard is Jenggot, the word of the profession catalog"),
    "es": (r"(?i)pod[oó]log", "podólogo is a regulated title in Spain; the trade says cuidado de pies (LANG-49)"),
    "es-MX": (r"(?i)reductiv|pod[oó]log", "a weight-loss promise (Masaje modelador), or a regulated title (LANG-49)"),
    "es-419": (r"(?i)reductiv|pod[oó]log", "a weight-loss promise (Masaje modelador), or a regulated title (LANG-49)"),
    "pt-PT": (r"(?i)podolog", "podologista is a regulated title in Portugal; the trade says cuidados dos pés (LANG-49)"),
}
# LANG-49 (docs/07 section 4.18): words the profession catalogs never carry. "names" is a profession's name and plural;
# "answers" is every other word she sees (categories, tags, record fields and quick answers).
CATALOG_REFUSED = [
    ("de", "names", r"[/*:·]", "no slash, star or colon in German (section 2.1); write Kosmetikerin oder Kosmetiker"),
    ("de", "answers", r"\w/-?in(nen)?\b|\*in\b|:in\b", "no gender slash in German (section 2.1); write Läuft regelmäßig"),
    ("fr", "names", r"(ienne|euse|ère|trice)\(", "French puts the feminine ending in brackets: Esthéticien(ne)"),
    ("fr", "names", r"(?i)médecin", "a doctor's title; the name says what she does"),
    ("it", "names", r"(?i)medicina", "a medical field; the name says what she does"),
    (("es", "es-MX", "es-419", "pt-PT"), "names", r"(?i)pod[oó]log", "a regulated title in those markets"),
    (("en", "en-GB"), "answers", r"(?i)\bsee a (doctor|GP)\b", "advice from the app; her record says Referred to a doctor"),
    ("fr", "answers", r"\b[Cc]lientes?\b|\b(contente|satisfaite)\b", "LANG-01: le client, never a feminine for the client"),
    (("es", "es-MX", "es-419"), "answers", r"(?i)\b(contenta|satisfecha|clientas?)\b", "LANG-01: no feminine for the client"),
    ("it", "answers", r"(?i)\b(soddisfatta|contenta|accigliata)\b", "LANG-01: no feminine for the client"),
    (("pt-BR", "pt-PT"), "answers", r"(?i)\bsatisfeita\b", "LANG-01: no feminine for the client"),
    ("ar", "answers", r"(^|\s)(تحب|تفضّل|تفضل|تمارس|راضية)(\s|$)", "LANG-01: the client takes the masculine generic"),
]
SHARP_S = chr(0xDF)
# The services that existed before the catalog by country keep their follow-up and photo reminder; a new one has none
# until somebody checks it (nothing is guessed). Changing this list is a product decision.
CARRIED = {
    "esthetician.hydra", "esthetician.deep", "esthetician.acne", "esthetician.peel", "hair.cut", "lash.classic",
    "lash.hybrid", "lash.volume", "lash.lift", "nail.manicure", "nail.pedicure", "nail.gel", "makeup.bridal",
    "makeup.event", "tattoo.brows", "tattoo.lips", "barber.cut", "barber.beard", "barber.combo", "barber.fade",
    "massage.relax", "massage.deep",
}


def load(directory, name):
    path = os.path.join(directory, name)
    if not os.path.exists(path):
        return None
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def fold(text):
    return " ".join(text.split()).casefold()


# --- The profession catalogs -----------------------------------------------------------------------------------------


def shape(data):
    """Everything that must not change between languages."""
    return [
        (
            p["id"],
            [c["key"] for c in p.get("categories", [])],
            [(t["key"], t["color"], t["selected"]) for t in p["tags"]],
            [(f["key"], f["on"], len(f.get("tags", []))) for f in p["fields"]],
            p["intake"],
            len(p.get("reactionTags", [])),
            len(p.get("aftercareTags", [])),
            p.get("consentSelfie"),
            p.get("clientTerm"),
            [(preset["key"], preset["count"]) for preset in p.get("photoPresets", [])],
            [item["key"] for item in p.get("fileSuggestions", [])],
        )
        for p in data["professions"]
    ]


def check_professions(errors):
    reference = load(DIR, "professions-en.json")
    if reference is None:
        errors.append("professions-en.json is missing")
        return
    expected = shape(reference)
    for code in LOCALIZATIONS:
        data = load(DIR, f"professions-{code}.json")
        if data is None:
            errors.append(f"missing: professions-{code}.json")
            continue
        if data.get("localization") != code:
            errors.append(f"{code}: 'localization' says {data.get('localization')}")
        if [p["id"] for p in data["professions"]] != PROFESSIONS:
            errors.append(f"{code}: professions are not {PROFESSIONS}")
            continue
        if shape(data) != expected:
            errors.append(f"{code}: structure (keys, categories, defaults, colors, answer counts) differs from en")
        # Keys are unique within a kind: selections are kept per kind.
        seen = {"tags": set(), "fields": set()}
        for p in data["professions"]:
            for field in ("name", "plural"):
                if not p.get(field, "").strip():
                    errors.append(f"{code}/{p['id']}: empty {field}")
            if "serviceCategory" in p:
                errors.append(f"{code}/{p['id']}: one category for every service is gone; use categories")
            categories = p.get("categories", [])
            keys = [c["key"] for c in categories]
            if not categories or len(set(keys)) != len(keys):
                errors.append(f"{code}/{p['id']}: no categories, or a category key twice")
            for category in categories:
                if not category.get("name", "").strip() or len(category["name"]) > 32:
                    errors.append(f"{code}/{p['id']}.{category['key']}: category name empty or over 32 characters")
            names = [fold(c.get("name", "")) for c in categories]
            if len(set(names)) != len(names):
                errors.append(f"{code}/{p['id']}: two categories read the same")
            if "services" in p:
                errors.append(f"{code}/{p['id']}: services live in BelloHub/Resources/Services now")
            for kind in ("tags", "fields"):
                for item in p[kind]:
                    if not item["name"].strip():
                        errors.append(f"{code}/{item['key']}: empty name")
                    if len(item["name"]) > NAME_LIMIT:
                        errors.append(f"{code}/{item['key']}: name longer than {NAME_LIMIT} characters")
                    if item["key"] in seen[kind]:
                        errors.append(f"{code}: duplicate {kind} key {item['key']}")
                    seen[kind].add(item["key"])
            if not any(f["on"] for f in p["fields"]):
                errors.append(f"{code}/{p['id']}: no record field on")
            if any(t["color"] not in COLORS for t in p["tags"]):
                errors.append(f"{code}/{p['id']}: unknown tag color")
            lists = [(f["key"], f.get("tags", [])) for f in p["fields"]]
            lists += [(f"{p['id']}.reactionTags", p.get("reactionTags", [])),
                      (f"{p['id']}.aftercareTags", p.get("aftercareTags", []))]
            for name, answers in lists:
                folded = [fold(a) for a in answers]
                if any(not a.strip() or len(a) > 32 for a in answers):
                    errors.append(f"{code}/{name}: a quick answer is empty or longer than 32 characters")
                if len(set(folded)) != len(folded):
                    errors.append(f"{code}/{name}: a quick answer repeats")
            if not set(p["intake"]) <= INTAKE:
                errors.append(f"{code}/{p['id']}: unknown intake item")
            check_forms_content(code, p, errors)
            check_catalog_words(code, p, errors)


def check_forms_content(code, p, errors):
    """What a profession gives forms and consents: the selfie rule (D191), the suggested word for the people she sees
    (12.5), and the photo presets and file suggestions (forms plan, "every profession")."""
    where = f"{code}/{p['id']}"
    expected = CONSENT_SELFIE.get(p["id"], "off")
    if p.get("consentSelfie") != expected:
        errors.append(f"{where}: consentSelfie is {p.get('consentSelfie')}, D191 says {expected}")
    if "clientTerm" in p and p["clientTerm"] not in CLIENT_TERMS:
        errors.append(f"{where}: unknown clientTerm {p['clientTerm']}")
    for kind in ("photoPresets", "fileSuggestions"):
        if not isinstance(p.get(kind), list):
            errors.append(f"{where}: {kind} missing")
            continue
        keys = [item.get("key", "") for item in p[kind]]
        if len(set(keys)) != len(keys) or any(not key.startswith(p["id"] + ".") for key in keys):
            errors.append(f"{where}: {kind} keys must be unique and start with {p['id']}.")
        for item in p[kind]:
            title, details = item.get("title", ""), item.get("details", "")
            if not title.strip() or len(title) > PRESET_TITLE_LIMIT:
                errors.append(f"{where}/{item.get('key')}: title empty or over {PRESET_TITLE_LIMIT} characters")
            if not details.strip() or len(details) > PRESET_DETAILS_LIMIT:
                errors.append(f"{where}/{item.get('key')}: details empty or over {PRESET_DETAILS_LIMIT} characters")
            if kind == "photoPresets" and item.get("count") not in range(1, 5):
                errors.append(f"{where}/{item.get('key')}: a photo request asks for 1 to 4 photos")
    if p["id"] in NO_PHOTO_PRESETS and p.get("photoPresets"):
        errors.append(f"{where}: never suggest photos for this profession (forms plan section 10 item 4)")


def catalog_words(p):
    """A profession's words by kind, for CATALOG_REFUSED."""
    answers = [c["name"] for c in p.get("categories", [])] + [t["name"] for t in p["tags"]]
    for f in p["fields"]:
        answers += [f["name"], *f.get("tags", [])]
    answers += p.get("reactionTags", []) + p.get("aftercareTags", [])
    for item in p.get("photoPresets", []) + p.get("fileSuggestions", []):
        answers += [item.get("title", ""), item.get("details", "")]
    return {"names": [p["name"], p["plural"]], "answers": answers}


def check_catalog_words(code, p, errors):
    words = catalog_words(p)
    for codes, kind, pattern, why in CATALOG_REFUSED:
        if code not in ((codes,) if isinstance(codes, str) else codes):
            continue
        for word in words[kind]:
            if re.search(pattern, word):
                errors.append(f"{code}/{p['id']}: {word}: LANG-49, {why}")


# --- The suggested services by country -------------------------------------------------------------------------------


def app_regions():
    """The countries the app offers."""
    with open(REGIONS, encoding="utf-8") as handle:
        return {region["code"] for region in json.load(handle)}


def category_keys():
    """The ready-made categories of each profession, by key (the English catalog; the others match it)."""
    reference = load(DIR, "professions-en.json") or {"professions": []}
    return {p["id"]: [c["key"] for c in p.get("categories", [])] for p in reference["professions"]}


def check_options(key, concept, errors):
    """The options a suggestion starts with (D183): 1 to 20, each once, with its minutes, and how many the client
    picks; a plain service has neither."""
    options = concept.get("options")
    if options is None:
        if "optionChoice" in concept:
            errors.append(f"{key}: a client choice with no options")
        return
    keys = [o["key"] for o in options]
    if not 1 <= len(keys) <= 20 or len(set(keys)) != len(keys):
        errors.append(f"{key}: options must be 1 to 20 different ones")
    if concept.get("optionChoice") not in ("one", "oneOrMore"):
        errors.append(f"{key}: optionChoice is {concept.get('optionChoice')}")
    for option in options:
        minutes = option["minutes"]
        if not isinstance(minutes, int) or not 5 <= minutes <= 480 or minutes % 5:
            errors.append(f"{key}/{option['key']}: {minutes} minutes")


def option_keys(data):
    return {o["key"] for c in data["concepts"].values() for o in c.get("options", [])}


def check_structure(data, errors):
    concepts, retired, aliases = data["concepts"], data["retired"], data["aliases"]
    categories = category_keys()
    for key, entry in [*concepts.items(), *retired.items()]:
        if entry.get("category") not in categories.get(entry["profession"], []):
            errors.append(f"{key}: category {entry.get('category')} is not one of {entry['profession']}'s")
    for profession, keys in categories.items():
        for unused in [k for k in keys if not any(c["profession"] == profession and c.get("category") == k
                                                  for c in concepts.values())]:
            errors.append(f"{profession}.{unused}: a category no service lands in")
    for key, concept in concepts.items():
        if concept["profession"] not in PROFESSIONS or key.split(".")[0] != concept["profession"]:
            errors.append(f"{key}: profession is {concept['profession']}")
        check_options(key, concept, errors)
        if concept["followUpWeeks"] is not None and key not in CARRIED:
            errors.append(f"{key}: follow-up weeks nobody checked")
        if concept["photos"] and key not in CARRIED:
            errors.append(f"{key}: a photo reminder nobody checked")
    if set(concepts) & set(retired) or set(concepts) & set(aliases) or set(retired) & set(aliases):
        errors.append("a key is in two of concepts, retired and aliases: a removed key is never used again")
    for old, alias in aliases.items():
        if alias["key"] not in concepts:
            errors.append(f"alias {old} points to {alias['key']}, which does not exist")
        if not 5 <= alias["earlierMinutes"] <= 480:
            errors.append(f"alias {old}: {alias['earlierMinutes']} minutes")
    markets = data["markets"]
    if len(markets) != MARKETS:
        errors.append(f"{len(markets)} countries, not {MARKETS}")
    if set(markets) != app_regions():
        errors.append(f"countries differ from regions.json: {sorted(set(markets) ^ app_regions())}")
    total, used = 0, set()
    for region, market in markets.items():
        if market["localization"] not in LOCALIZATIONS:
            errors.append(f"{region}: unknown localization {market['localization']}")
        if list(market["professions"]) != PROFESSIONS:
            errors.append(f"{region}: professions are not {PROFESSIONS}")
            continue
        for profession, entry in market["professions"].items():
            keys = [s["key"] for s in entry["services"]]
            total += len(keys)
            used |= set(keys)
            where = f"{region}/{profession}"
            if not SERVICES_MIN <= len(keys) <= SERVICES_MAX or len(set(keys)) != len(keys):
                errors.append(f"{where}: {len(keys)} services ({len(set(keys))} different), not {SERVICES_MIN} to "
                              f"{SERVICES_MAX} different ones")
            for service in entry["services"]:
                if concepts.get(service["key"], {}).get("profession") != profession:
                    errors.append(f"{where}: {service['key']} is not a service of {profession}")
                minutes = service["minutes"]
                if not isinstance(minutes, int) or not 5 <= minutes <= 480 or minutes % 5:
                    errors.append(f"{where}/{service['key']}: {minutes} minutes")
            selected = entry["selected"]
            if not 1 <= len(selected) <= 2 or len(set(selected)) != len(selected) or not set(selected) <= set(keys):
                errors.append(f"{where}: preselected services are not one or two of the list")
    for key in sorted(set(concepts) - used):
        errors.append(f"{key}: no country offers it")
    for code in LOCALIZATIONS:
        if data["fallbackRegions"].get(code) not in markets:
            errors.append(f"{code}: no country to fall back to")


def shown_name(key, code, region, names):
    regional = names[code]["regional"].get(region, {})
    return regional.get(key) or names[code]["names"].get(key, "")


def check_names(data, errors):
    names = {}
    for code in LOCALIZATIONS:
        entry = load(SERVICES, f"service-names-{code}.json")
        if entry is None:
            errors.append(f"missing: service-names-{code}.json")
            return
        names[code] = entry
        if entry.get("localization") != code:
            errors.append(f"service-names-{code}: 'localization' says {entry.get('localization')}")
        if set(entry.get("options", {})) != option_keys(data):
            errors.append(f"{code}: option names are not exactly the options the services use")
        for key, name in entry.get("options", {}).items():
            if not name.strip() or name != " ".join(name.split()) or len(name) > 32 or LONG_DASH in name:
                errors.append(f"{code}/{key}: option name empty, stray spaces, long dash or over 32 characters")
        if list(entry["names"]) != list(data["concepts"]):
            errors.append(f"{code}: service names are not the {len(data['concepts'])} services, in their order")
        if set(entry["retired"]) != set(data["retired"]) | set(data["aliases"]):
            errors.append(f"{code}: names of retired services and aliases differ")
        for key in entry["sharedNames"]:
            if key not in data["concepts"]:
                errors.append(f"{code}: shared name of {key}, which does not exist")
        if entry["regional"] and sum(m["localization"] == code for m in data["markets"].values()) < 2:
            errors.append(f"{code}: one country speaks it, so its words are the names themselves (LANG-32)")
        for region, wording in entry["regional"].items():
            market = data["markets"].get(region)
            if market is None:
                errors.append(f"{code}: wording for {region}, which is not a country of the app")
                continue
            offered = {s["key"] for p in market["professions"].values() for s in p["services"]}
            for key in sorted(set(wording) - offered):
                errors.append(f"{code}/{region}: wording for {key}, which {region} does not offer")
        for table in [entry["names"], entry["sharedNames"], entry["retired"], *entry["regional"].values()]:
            for key, name in table.items():
                if not name.strip() or name != " ".join(name.split()):
                    errors.append(f"{code}/{key}: empty name or stray spaces")
                if len(name) > NAME_LIMIT:
                    errors.append(f"{code}/{key}: name longer than {NAME_LIMIT} characters")
                if LONG_DASH in name:
                    errors.append(f"{code}/{key}: a long dash in the name")
                if table is entry["retired"]:
                    continue
                for pattern, why in [REFUSED[c] for c in ("*", code) if c in REFUSED]:
                    if re.search(pattern, name):
                        errors.append(f"{code}/{key}: {name}: LANG-32, {why}")
    check_no_twins(data, names, errors)


def check_no_twins(data, names, errors):
    """What she sees together never reads the same: two services of one profession, or of two she chose (then one of
    them takes its shared wording)."""
    for code in LOCALIZATIONS:
        shared = names[code]["sharedNames"]
        for region, market in data["markets"].items():
            lists = {
                p: {s["key"]: shown_name(s["key"], code, region, names) for s in entry["services"]}
                for p, entry in market["professions"].items()
            }
            for profession, rows in lists.items():
                if len({fold(n) for n in rows.values()}) != len(rows):
                    errors.append(f"{code}/{region}/{profession}: two services read the same")
                if code == "de" and region == "CH" and any(SHARP_S in n for n in rows.values()):
                    errors.append(f"de/CH/{profession}: Switzerland writes ss")
            for left, right in combinations(PROFESSIONS, 2):
                taken = {fold(n) for n in [*lists[left].values(), *lists[right].values()]}
                for a, name in lists[left].items():
                    for b, other in lists[right].items():
                        if fold(name) != fold(other):
                            continue
                        wording = shared.get(b) or shared.get(a)
                        if not wording or fold(wording) in taken:
                            errors.append(f"{code}/{region}: {a} and {b} read the same and nothing parts them")


def differences(data):
    """Services only some countries offer, so a difference between markets is always on purpose."""
    for profession in PROFESSIONS:
        offered = {r: {s["key"] for s in m["professions"][profession]["services"]} for r, m in data["markets"].items()}
        common = set.intersection(*offered.values())
        print(f"{profession}: everywhere {sorted(common)}")
        for region, keys in offered.items():
            print(f"  {region}: {sorted(keys - common)}")


def main():
    errors = []
    check_professions(errors)
    data = load(SERVICES, "service-markets.json")
    if data is None:
        errors.append("service-markets.json is missing")
    else:
        check_structure(data, errors)
        check_names(data, errors)
    if errors:
        print("\n".join(f"error: {e}" for e in errors), file=sys.stderr)
        sys.exit(1)
    if "--differences" in sys.argv:
        differences(data)
    print(f"{len(LOCALIZATIONS)} profession catalogs, {len(PROFESSIONS)} professions each: ok", file=sys.stderr)
    total = sum(len(o["services"]) for m in data["markets"].values() for o in m["professions"].values())
    print(f"{MARKETS} countries x {len(PROFESSIONS)} professions = {total} suggestions, "
          f"{len(data['concepts'])} services named in {len(LOCALIZATIONS)} localizations: ok", file=sys.stderr)


if __name__ == "__main__":
    main()
