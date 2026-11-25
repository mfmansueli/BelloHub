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

## Follow-ups (not done here, outside the legal slice)

- **hi app catalog uses उपचार** for treatment ("उपचार के रिकॉर्ड", "नया उपचार", "उपचार सहमति", the aftercare row of the
  glossary "उपचार के बाद की देखभाल"), against docs/07 §4.4 and the glossary row "treatment record" (ट्रीटमेंट रिकॉर्ड).
  The legal texts now say ट्रीटमेंट. A language pass on the hi app strings should settle one word (ट्रीटमेंट, the trade's
  word) and fix the glossary aftercare row with it.
- **tr glossary "professional" is Profesyonel**, while the legal texts and the booking pages say *uzman* (güzellik
  uzmanı, the trade's word). Both read naturally; the row note should say which one the running text uses.
- **tr web strings**: check web/src/i18n/tr.json for case suffixes glued to {name} (the legal rule above); none found
  with "}'" today.

## Facts that look worth a second look (not changed: wording only)

- terms-dpa 7.3 in tr, id, hi, ar: the English master says "We do not sell it, share it for advertising, **retain or use
  it outside providing the service**, or combine it with other data"; these four omit the bold part (partly covered by
  "for no purpose of our own"). The European and pt-BR versions were not compared.
- privacy-policy §13 (Children) in tr, id, hi, ar says the health form then asks only the minor's name, as en-GB A13
  does; the US master does not say it. Worth confirming in web/src/routes/form/IntakePage.tsx.
- privacy-policy tr §8 rests the transfer on KVKK art. 9 "to the extent needed to perform the contract" plus standard
  contracts; after the 2024 amendment standard contracts must be notified to the Board. A question for the lawyer, not
  for the wording.
