# German privacy policy: "sorgeberechtigt" for the next legal version (prepared, not published)

Asked by the coordinator after LANG-25 (w5-snap, 2026-11-29): the German texts call whoever answers for a minor
*sorgeberechtigt* (glossary row `guardian`, docs/07-LOCALIZATION.md). The legal texts follow D66/D100: a published
version is never edited; a change is a new file `legal/<document>/de/<version>.md` (and its copy in
`BelloHub/Resources/Legal/` through `scripts/sync-legal-resources.sh`). **Nothing below is applied.** Do it with the next
legal version (after `2026-12`), together with the other languages' changes of that version, if any.

## Where the word stands today

| File | Version | Words | State |
|---|---|---|---|
| `legal/privacy-policy/de/2026-10-2.md` A11 | 2026-10-2 (history) | "Ein Elternteil oder eine erziehungsberechtigte Person kann für Minderjährige buchen" | superseded; left as it is |
| `legal/privacy-policy/de/2026-11.md` A13 | 2026-11 (history) | "Eltern oder Vormund können für eine minderjährige Person buchen" | superseded; left as it is |
| `legal/privacy-policy/de/2026-12.md` A13 | **2026-12 (current)** | "Eltern oder Vormund können für eine minderjährige Person buchen, füllen dann für sie den Gesundheitsbogen aus und geben ihren Namen an" | the one to replace |
| `legal/consent-guardian/de/2026-10.md` | not produced (D55) | "Elternteil oder gesetzlicher Vertreter", "des Sorgeberechtigten" | history; no new version (D55) |

The current version no longer says *erziehungsberechtigt*; it says *Eltern oder Vormund*. *Vormund* is narrower than
the app's term (a guardian the court appoints when no parent holds custody), so the next version should use the same
word as the app.

## Proposed sentence (privacy policy, de, section A13)

> Der Dienst richtet sich an Fachkräfte und an Kundschaft ab 18 Jahren. Eine sorgeberechtigte Person kann für eine
> minderjährige Person buchen, füllt dann für sie den Gesundheitsbogen aus und gibt ihren Namen an; die Einwilligung
> für die Behandlung holt die Fachkraft persönlich ein.

(Verbs to the singular: *kann … füllt … gibt*.) Confirmed by bellohub-translator (2026-11-29), who also offers a variant
that names the parents too: "Eltern oder eine sorgeberechtigte Person können für eine minderjährige Person buchen, füllen
dann für sie den Gesundheitsbogen aus und geben ihren Namen an; …". The English master ("a parent or guardian") does not
change, so no other localization changes for this.

Same version, section on the applicable law (line 85 today): "die Eltern oder ein Vormund" becomes "die Eltern oder eine
sorgeberechtigte Person".

Once the new version is out, `scripts/check-strings.py` can also fail on *Vormund* in the current German legal texts
(not added now: the current `2026-12` would fail it).

## Steps when the next version is cut

1. Copy `legal/privacy-policy/de/2026-12.md` to the new version, change A13 as above, set `{{EFFECTIVE_DATE}}`.
2. `scripts/sync-legal-resources.sh`, `scripts/check-legal-resources.sh`, `scripts/check-legal-status.sh --write`.
3. Web legal bundle (`web/scripts/build-legal.ts`) and a hosting deploy (owner).
4. A new privacy version does not ask for a new acceptance (only `terms-dpa` stores the accepted version).

Owner: publishing the new version (D100: legal publishing is the owner's call).
