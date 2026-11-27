# w5-lg1: legal pass (LG-01)

Branch `flow/w5-lg1` from `flow-completeness` 38304bd0. Scope: docs/plans/wave-5.md row LG-01 (legal/STATUS points
3, 4, 6, 15, 16, 18; docs/02 D73, D81, D84, O14; LANG-18; docs/16 DE row).

## Status

| Item | State | Commit |
|---|---|---|
| D73 per-market deadlines in the app (`DataRequestDeadline`, D99) | done | eecc10d7 |
| Legal texts `2026-12` (D100), STATUS, README, LEGAL_EXEMPT hi line dropped, bundled copies synced | done | c954e52c |
| plan row LG-01, journeys.md J-row, home-and-alerts.md row | done | eecc10d7, c954e52c |
| merge flow-completeness (already up to date at 38304bd0), `fast` 3447/3447, `test-web.sh quick`, check-legal-status, check-legal-resources | done | c954e52c |

No screen changed, so no UI test was run (speed rules). No String Catalog key was added, changed or removed.

## What changed in `2026-12` (twenty files; the rest stay `2026-11`, nothing in them changed)

- privacy-policy, all 14: "backups age out shortly afterwards" is now **within 7 days after that** (Firestore PITR keeps
  7 days and is on only in production, docs/14 H4; the dev project has none; Cloud Storage soft delete keeps 7 days).
- privacy-policy, O14 ages: en-GB B1-B5 (UK 13, IE 16, AU/NZ no fixed age, ZA 18), de B1-B3 (DE 16, AT 14, CH none),
  pt-BR (LGPD child under 12), es-MX (18), es-419 (most countries 18, some laws earlier), tr (18, TMK art. 11), id (18,
  UU PDP art. 25), hi (18, DPDP s. 9), ar (SA 18; AE the age of majority; "or the age of majority where you live, if
  higher" added to the 18). pt-PT, es, it, fr already named theirs (13, 14, 14, 15). en keeps COPPA's 13.
- es-MX: the Secretaría Anticorrupción y Buen Gobierno as the authority (privacy section 12, data requests).
- tr: privacy section 8 and terms 7.11: KVKK art. 9 standard contract, the five-business-day notification, and "we sign
  it with you on request" (terms). The "necessary for the contract" basis was removed: since 2024 it covers only
  occasional transfers.
- en: privacy section 14 is the US notice at collection (categories, purposes, retention, "Do not sell or share", rights);
  the client notice's US paragraph is the short notice at collection the booking page shows where data is collected.
- id data requests: 3 x 24 hours for a copy or a correction (UU PDP arts. 30, 32).
- hi privacy: वेटलिस्ट → प्रतीक्षा सूची (LANG-18); `scripts/check-legal-status.py` LEGAL_EXEMPT hi line removed.
- pt-PT *página(s) de marcações* (terms, privacy), es *páginas de reservas* (terms, privacy).

Checked and already right in `2026-11`, so not rewritten: the 12-word backup key is "optional, only needed if iCloud
Keychain is off or you change Apple Account" in the terms of all 14 localizations (D63); no text says it is required,
and the app's own strings already say "Backup key (optional)". No text names or implies a UK representative (D81);
the address stays {{OPERATOR_ADDRESS}} = "Italia" (D84).

## Decisions (owner delegation, D66 rule)

- **D99:** answer-by dates: TR, SA, CH, IN, US 30 days, MX 20 business days (weekends skipped, holidays not, so the date
  can only come early), ID 3 days; none for AE, other Latin America, AU, NZ, ZA. The card's date is never later than
  what that market's texts promise the client (US: the en text promises 30, the law allows 45; IN: hi promises 30).
  CH added beyond the scope list: revDSG/DSV art. 18 says 30 days and the de texts cover CH.
- **D100:** a new version only where a text changed (twenty files), not a blanket bump: an unchanged text would only get a
  later effective date. No separate "Notice at collection" or "Do not sell" pages: the privacy policy section and the
  client notice say it where it is read. es-419 kept as its own adaptation (it is not a copy of es-MX: other
  countries' laws, no Mexican authority). No DACH Impressum (needs the postal address, D84).

## If the owner turns iCloud sync on (LP-08): the sentences that change

A new version (`2026-12-2` or the month's) of privacy-policy and terms-dpa in all 14, data-requests where it says where
records live, and the README facts sheet item 2. English master (each localization adapts the same sentence):

- privacy-policy section 2 / A2, replace "Bello Hub keeps no copy of them, and our servers never hold them in readable
  form." with "If the professional turns on iCloud sync, an encrypted copy also lives in the professional's private
  iCloud (Apple's CloudKit), which only the professional's devices can open. Bello Hub keeps no copy of them, and our
  servers never hold them in readable form."
- privacy-policy section 7 / A7 (Apple), replace "The professional's iCloud Keychain and iPhone backups are the
  professional's own Apple services." with "The professional's iCloud Keychain, iCloud sync and iPhone backups are the
  professional's own Apple services."
- terms-dpa section 2 / A2, replace "Your records live on your iPhone, encrypted with a key kept in your iCloud
  Keychain," with "Your records live on your iPhone (and, if you turn on iCloud sync, as an encrypted copy in your
  private iCloud), encrypted with a key kept in your iCloud Keychain,"; and "A new iPhone with the same Apple Account
  and iCloud Keychain opens the records restored from your backup." with "A new iPhone with the same Apple Account and
  iCloud Keychain opens the records from iCloud sync or restored from your backup."
- data-requests "What this page is": "on {{PROFESSIONAL_NAME}}'s iPhone" → "on {{PROFESSIONAL_NAME}}'s iPhone (and,
  encrypted, in {{PROFESSIONAL_NAME}}'s private iCloud)".
- README facts item 2: drop "No iCloud copy" and name `VaultContainerFactory`'s CloudKit database.
- Unchanged: section 9 retention (the professional decides), and "Bello Hub keeps no copy".

## Questions for the owner (legal, not decided here)

1. **KVKK (tr terms 7.11):** the text offers to sign the Board's standard contract with a Turkish professional on
   request. Confirm you are ready to sign it; the law puts the five-business-day notification on the party that
   transfers (the professional), which the text says. A lawyer should confirm the roles.
2. **Impressum (DE, AT):** needs a full postal address; D84 keeps "Italia". Give one when you want the Impressum.
3. **Production backups:** the texts now say 7 days. Keep Firestore PITR (7 days) and add no longer backup schedule in
   production, or tell me the retention and the texts change.
4. A lawyer to confirm the D99 deadlines (especially ID 3 x 24 hours for deletion, SA, MX's new 2025 law) and the O14
   ages (es-419 is general on purpose).

## Keys for the copywriter

None: no String Catalog key was added, changed or removed. For review (legal texts, D41 drafts): the twenty `2026-12`
files listed above; the new sentences are the bullets of "What changed".
