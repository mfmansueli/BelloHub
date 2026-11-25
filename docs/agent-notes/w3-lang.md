# w3-lang: legal register and the native pass over hi, id, tr, ar (2026-11-25)

Branch flow/w3-lang (from flow-completeness, legal version 2026-11). Language lead: bellohub-translator.

## Decisions

- **LEGAL-REG** (docs/07 §4.6): every legal text uses the address the language uses with clients, which is also the
  register of a contract there. de keeps **Sie** and id keeps **Anda** in all four documents although the app says du and
  kamu; fr vous, it tu, tr siz, pt-PT (no você), pt-BR você, es/es-MX/es-419 tú, hi आप and ar neutral already match the
  app. No address change was needed in any 2026-11 file: the texts already followed this rule; it is now written down and
  checked.
- Native pass over the 2026-11 terms, privacy policy, client notice and data requests in hi, id, tr, ar: wording only.
  The per-language rules it produced are in docs/07 §4.6.
- Organizer, not clinician: the privacy policy said "clinical information never reaches our servers" in en-GB, pt-BR,
  pt-PT, es, it, fr, de (and tr, id, hi, ar). Every one now says "health answers and client records", in the glossary's
  record word. Same fact, no clinical word.

## Checks added

- scripts/check-legal-status.py now runs the client-text style rules of scripts/check-strings.py (loaded from that file)
  and its own LEGAL_STYLE list on the newest version of terms-dpa, privacy-policy, client-notice and data-requests:
  de no du, id no kamu, tr no sen and no suffix after a placeholder, pt-PT no você/tu, es no usted, fr no tu, hi no तुम /
  उपचार, clinical words in any language. LEGAL_EXEMPT keeps the pt-PT legal "salvo se" (unless).
- scripts/check-strings.py: the en-GB "-ize" rule needed three letters before "iz", so "size" (and "seize", "prize") no
  longer counts as American spelling.

## Second pass (2026-11-25): the four open items, decided

- **LANG-03 tr "professional" = uzman** for the whole product (docs/07 §4.5 note). Glossary row "professional" tr
  Profesyonel -> Uzman. The booking pages and the legal texts already said *uzman*; the app said *profesyonel* in four
  strings. docs/store/tr.md keeps "bağımsız çalışan profesyoneller için" (store text, the marketing writer's; an
  adjective-like plural before a list that already says "kirpik ve kaş uzmanları").
- **LANG-03 hi treatment = ट्रीटमेंट** in the app and web strings; glossary aftercare hi -> ट्रीटमेंट के बाद की देखभाल.
- **terms-dpa 7.3** restored "retain or use it outside providing the service" in tr, id, hi, ar, and also in pt-BR,
  es-MX and es-419, which had the same omission. The European six keep the GDPR art. 28 wording (a market adaptation
  of the master, not an omission). Checked by `LEGAL_REQUIRED` in scripts/check-legal-status.py.
- **Minor's health form**: the code (web/src/routes/form/payload.ts, IntakePage.tsx) keeps every question when "under 18"
  is chosen, shows "A parent or guardian answers for them" and adds the young person's name. The privacy policies in
  13 localizations said the form "asks only the young person's name": fixed in all 13 (en never said it), and the fact
  added to legal/README.md item 5. Checked by a LEGAL-FACT rule in LEGAL_STYLE.

## Apply after wave 3 (files other branches are editing)

Config/Locale/strings/s7-record.json and s5-booking.json (flow/w3-work), web/src/i18n/hi.json (flow/w3-server):

| File | Key | Before | After |
|---|---|---|---|
| s7-record.json | aiSettings.voice.detail (hi) | उपचार दर्ज करते समय बोलकर लिखवाने का विकल्प दें | ट्रीटमेंट दर्ज करते समय बोलकर लिखवाने का विकल्प दें |
| s7-record.json | clientProfile.record.history.detail (hi) | उपचार, सुधार और फ़ोटो | ट्रीटमेंट, सुधार और फ़ोटो |
| s7-record.json | recordHistory.empty.message (hi) | इस क्लाइंट के लिए दर्ज किए गए उपचार संपादन इतिहास के साथ यहाँ दिखते हैं। | इस क्लाइंट के लिए दर्ज किए गए ट्रीटमेंट संपादन इतिहास के साथ यहाँ दिखते हैं। |
| s7-record.json | exportRecord.summary.treatments (hi) | उपचार: %lld | ट्रीटमेंट: %lld |
| s7-record.json | exportRecord.treatments (hi) | उपचार | ट्रीटमेंट |
| s5-booking.json | quickReplies.default.aftercare.title (hi) | उपचार के बाद की देखभाल | ट्रीटमेंट के बाद की देखभाल |
| s5-booking.json | noShowPolicy.footer (tr) | … başka profesyonellerle hiçbir şey paylaşılmaz. | … başka uzmanlarla hiçbir şey paylaşılmaz. |
| web/src/i18n/hi.json | cl2.careEmpty | {name} ने अभी तक उपचार के बाद की देखभाल साझा नहीं की है। | {name} ने अभी तक ट्रीटमेंट के बाद की देखभाल साझा नहीं की है। |
| web/src/i18n/hi.json | cl2.usedIn | आपके उपचार में इस्तेमाल हुआ | आपके ट्रीटमेंट में इस्तेमाल हुआ |
| web/src/i18n/hi.json | cl7.records | उपचार के रिकॉर्ड | ट्रीटमेंट रिकॉर्ड (glossary "treatment record") |

Then add to STYLE_RULES in scripts/check-strings.py (also edited on flow/w3-work), next to the LANG-02 hi rule:

    ("tr", "all", r"(?i)\bprofesyonel", "LANG-03 tr: the professional is uzman (glossary)"),
    ("hi", "all", r"उपचार", "LANG-03 hi: ट्रीटमेंट, never उपचार (glossary)"),

and drop the now redundant hi "उपचार रिकॉर्ड" rule. Run merge-strings.py and check-strings.sh --final.

## Facts that look worth a second look (not changed)

- privacy-policy tr §8 rests the transfer on KVKK art. 9 "to the extent needed to perform the contract" plus standard
  contracts; after the 2024 amendment standard contracts must be notified to the Board. A question for the lawyer, not
  for the wording.
