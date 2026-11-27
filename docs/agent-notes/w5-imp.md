# w5-imp: operator address, Impressum, /bello language fixes (wave 5 R5)

Branch `flow/w5-imp` (from `flow-completeness` fd8b334b). Scope: owner D105 (b) and (d), docs/plans/wave-5.md LG-02
(new row) and the /bello part of ST-01.

## Done

| Item | Commit | Tests |
|---|---|---|
| 1. Operator postal address *Via Venasca 25, 10139 Torino (TO), Italia* in `Config/Legal/operator.json` (read by the web build and the /bello build) and `LegalOperator.address` (the app); D84 marked superseded by D105 for the address; docs/14 H17 | 39ff5e9b | check-legal-status.py; `LegalTextValuesTests` (fast) |
| 2. Impressum (DE: DDG § 5; AT: ECG § 5, MedienG § 25), `legal/impressum/de/2026-12.md`, German only: web `/impressum`, linked from the brand line (`footer-impressum`) and `info-links` on German pages; app: the de localization's Legal texts (`privacy.legal.impressum`, `LegalNotice.offered(in:)`); `impressum` reserved as a slug (web router, server `contracts/common.ts`, `BookingSlug`) | 73c1a941 | check-legal-status.py, check-legal-resources.sh, test-web quick (unit `info-pages.test.ts`), test-firebase static + unit (1092), fast (`LegalNoticeTests`, `PrivacyViewModelTests`, `LegalTextValuesTests`, `BookingSlugTests`) |
| 3. Appolium Labs /bello pages (`~/Desktop/Projects/AppoliumLabs/site-bello`, branch `bello-hub-pages`): only the language-fix keys of docs/MARKETING.md "The /bello page on launch day" (pt-BR 9 keys, tr 4, id 9, hi 6, ar `f3_t`); built with tools/build.py (passes); NOT pushed, NOT deployed (D80) | site e751b0b | the app's STYLE_RULES over the site texts: only the expected de/id `a7` hits left (that answer speaks to a client) |

Test runs: after the second merge of flow-completeness (b11a169b, w5-lp7; no conflict) `scripts/test.sh fast` 3456 passed
again. Before it (merge of 81b2a848, docs only, dcf7d61d): `scripts/test.sh fast` 3456 passed (a9444dbb; the
first run had one SwiftLint line-length warning in `LegalTextValuesTests`, fixed in a9444dbb, and one StoreKit
`billingRetryWithoutGrace` timeout unrelated to this slice that passed on the rerun); `scripts/test-web.sh quick` green;
Playwright `info-pages`, `help-slot`, `languages`, `rtl` specs on chromium + webkit green (20 + 19);
`scripts/test-firebase.sh static` + `unit` (1092) green; check-legal-status.py, check-legal-resources.sh, check-strings --final green.

## Decisions (small, reversible; owner delegates)

- The Impressum is **German only** and serves both Germany and Austria (one text, the Austrian Offenlegung as its own section).
  Swiss visitors read the same text; no Swiss-specific section.
- **Where it shows.** Web: `/impressum` opens in every language (German text marked `lang="de"` on a page in another language,
  WCAG 3.1.2), but only German pages link it (brand line on every page and the info-page navigation), because the text is only
  written in German (`hasLegal`, `offersInfoPage`). App: listed under Legal texts in the de localization only; the paywall's
  legal links stay terms + privacy (Apple's requirement).
- **What it says.** `{{OPERATOR_NAME}}` (*Appolium Labs (Iago Xavier de Lima)*: the natural person's full name is in it), "a
  natural person, not a company" (legal/README: the individual developer account), `{{OPERATOR_ADDRESS}}`, `{{OPERATOR_EMAIL}}`,
  MedienG § 25 Offenlegung, a line that a professional's booking page is hers, and the consumer-dispute statement copied from the
  de terms. No EU ODR link (the ODR platform closed in July 2025). No VAT id, register, supervisory authority or chamber: none is on
  file, and `check-legal-status.py` now refuses them in this kind until the owner gives one (KIND_FORBIDDEN), plus no representative (D81).
- **No new text versions for the address.** The address is a fill-in value (legal/README), not template text: every
  `{{OPERATOR_ADDRESS}}` now renders the full address in the existing `2026-11`/`2026-12` versions, on the web, in the app and on /bello.
- `check-legal-status.py` learnt `ONLY_IN` (kinds written in some localizations), `MUST_CARRY` (the Impressum must carry name,
  address, e-mail) and `KIND_FORBIDDEN`; `build-legal.ts` has the same `ONLY_IN` and writes each text's `localization` into its JSON.
- The link label exists in all 14 localizations (the catalogs need every key) though only German shows it today.
- /bello: in the launch-day keys only the wrong words changed (pt-BR `desc_page` and `f3_p`, tr/id/hi `desc_page`); their
  "coming soon" stays (D80). ar `f3_t` (رابط الحجز) applied: the patch lists it with the language fixes.
- No new D-row (parallel agents number theirs in this round); the coordinator may record this as one.

## Owner questions (legal; not invented)

1. **VAT number** (partita IVA / USt-IdNr. / UID): DDG § 5 (1) no. 6 and ECG § 5 (1) no. 6 require it in the Impressum if one exists. Is there one?
2. **Register entry**: is the activity entered in the Italian Registro delle imprese (REA number)? If yes, it must be named.
3. **A second fast contact channel**: German case law reads DDG § 5 (1) no. 2 as e-mail plus another quick way (a phone number or a
   contact form). Today only the e-mail is given. Add a phone number, or accept e-mail only?
4. **Austria**: a supervisory authority, chamber or professional rules apply only with a trade licence; none is assumed. Confirm.
5. The texts stay drafts for a lawyer (D40).

## Keys for the copywriter

- App (`Config/Locale/strings/w5-imp.json`), **added**: `privacy.legal.impressum` (en "Legal notice", de "Impressum"; shown only in de).
- Web (`web/src/i18n/*.json`), **added**: `info.link.impressum` (en "Legal notice", de "Impressum"; shown only on German pages).
- Legal, **added**: `legal/impressum/de/2026-12.md` (German; translator: Sie register, plain wording).
- /bello site keys **changed** (from the marketing-writer's patch, language rules): pt-BR `page_lead`, `desc_privacy`, `page_note`,
  `contact_meta`, `a3`, `q4`, `a6`, `desc_page`, `f3_p`; tr `page_lead`, `desc_terms`, `a2`, `desc_page`; id `page_lead`,
  `desc_privacy`, `f2_t`, `f2_p`, `f3_t`, `q4`, `a4`, `a5`, `desc_page`; hi `f3_t`, `page_note`, `a3`, `a5`, `a6`, `desc_page`; ar `f3_t`.
- Removed: none.

## Left

- UI test of the de Legal row: no UI class run (speed rule; the row is a `ForEach` over `offered(in:)`, unit-tested). The e2e
  `info-pages.spec.ts` additions (de footer, axe on /impressum, en has no link) run in the coordinator's `test-web.sh full`.
- The owner questions above; a professional's own Impressum field on her booking page (docs/16 DE row) is not in scope.
