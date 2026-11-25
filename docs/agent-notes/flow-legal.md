# flow-legal

Branch flow/legal, based on flow-completeness (8a62da0). Owner's decision 2026-11-25: the operator is the same as
Cue Studio's, `Config/Legal/operator.json` = Appolium Labs (Iago Xavier de Lima), appolium.labs@gmail.com, Italia.

## Progress
- [x] 1. App legal texts filled (H17-operator)
- [x] 2. Contact address that receives nothing: support and reply-to = appolium.labs@gmail.com (D64)
- [x] 3. Copywriter list (below)
- [x] Final checks (below)

## 1. App legal texts
- One owner per value:
  - operator: `BelloHub/Models/Legal/LegalOperator.swift` (three `static let`), kept equal to the JSON by
    `scripts/check-legal-status.py` (`check_operator`), which `scripts/test.sh` runs before every test run (fast, only,
    full) and which also fails when the JSON lacks a value. The briefed unit test reading the JSON through `#filePath`
    was written and ran, and failed with EPERM: the checkout is under ~/Desktop, which macOS privacy protection (TCC)
    closes to the simulator. A test that works on one Mac and not another is no drift guard, so the comparison moved to
    the gate script; it was proven to fail on a changed value ("Italia" -> "Italy").
    Why not bundle the JSON: `Config/` is outside the synchronized `BelloHub/` folder, so bundling needs either a copy
    phase or file reference in `project.pbxproj` (forbidden: build settings live in xcconfig) or a second, script-synced
    copy under `BelloHub/Resources/` plus runtime JSON decoding in a Manager. A constant plus a drift test keeps the JSON
    the single source with less machinery, and the app reads nothing at run time.
  - `{{WEB_BASE_URL}}`: `ServerConfig.current.webBaseURL`, trailing slashes removed (as build-legal.ts does).
  - `{{EFFECTIVE_DATE}}`: `LegalEffectiveDate.text(version:localization:)`, the rule of `effectiveDate` in
    `web/scripts/build-legal.ts` (long month + year, Gregorian, UTC, in the file's localization, which is `en` when the
    notice fell back to English). Compared with Node's Intl for all 14 localizations: identical except `hi`, where
    Apple's locale data spells October "अक्तूबर" and Node's ICU "अक्टूबर" (same rule, different CLDR data). The Swift
    version also returns the version as written for a month outside 1...12 (JS would roll over or throw).
  - `LegalTextValues.forNotice(_:webBaseURL:)` assembles them; `LegalNoticeSheet` uses it.
- Tests: `LegalEffectiveDateTests`, `LegalTextValuesTests` (including every bundled notice in
  all 14 localizations filled with nothing pending).
- Comments about H17 being pending updated in LegalTextValues, LegalTextRenderer, LegalTextRenderer+Build,
  LegalNoticeSheet. `scripts/check-legal-status.py` passes (98 documents); `legal/STATUS.md` open point 1 updated.
- docs/14: item 4 of "What is left for you", the task table row and the H17-operator section marked done; item 5 and
  H7 and Claude Code's list reworded for D64.
- Web: `npm run build` now sets `BELLO_STRICT_LEGAL=1` (the "strict legal build" of H17-operator); operator.json is
  committed, so it passes. Not deployed (this agent never deploys).

## 2. Support and reply-to (D64)
- `SupportContact.email = LegalOperator.email` (Help row subtitle and mailto, Locked screen message and mailto).
- `firebase/functions/.env.bello-hub`: `EMAIL_REPLY_TO=appolium.labs@gmail.com` (it was empty; there was no
  reply@bellohub.app in the code on this base). Takes effect at the next functions deploy. Sender unchanged:
  `Bello Hub <agenda@mail.bellohub.app>`; the stale `no-reply@bellohub.app` in comments/README/test fixture now says
  agenda@mail.bellohub.app.
- New functions unit test: the dev env file's `EMAIL_REPLY_TO` equals operator.json's email and the sender is unchanged.
- Searched: Config/Locale/strings/*.json, web/src (i18n included), legal/, store texts: no hard-coded contact address
  (the legal texts use `{{OPERATOR_EMAIL}}`). `@bellohub.app` remains only in calendar UIDs (not an address).
- D64 added to docs/02-DECISIONS.md.

## 3. For the bellohub-copywriter review (values changed, no words rewritten)
- `locked.help.message` ("... Support can help at %@."): the address is now appolium.labs@gmail.com, a Gmail address
  under another brand's name. Check that "Support" next to it still reads right in all 14 localizations.
- Help, contact row (`help.contact` with the address as its subtitle): same address.
- Terms and privacy policy in the app now show the operator for real: "Appolium Labs (Iago Xavier de Lima)", the address
  "Italia" (Italian spelling in every localization, the same value the web pages show), the e-mail, the site address and
  the effective month ("outubro de 2026"). Check how "{{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}" reads with a country only.
- E-mails to clients now carry `Reply-To: appolium.labs@gmail.com` (after the next functions deploy); any e-mail text
  that says "reply to this e-mail" now reaches the operator.

## Final checks
Owner's cadence (coordinator, 2026-11-25): inside a wave only `test.sh fast` and `only`; no full/ui/check-warnings here.
- `scripts/check-legal-status.py`: 98 documents, operator check ok (and proven to fail on drift).
- `scripts/check-strings.sh --final`: passed, 2700 keys.
- `scripts/test.sh fast`: 2666 passed, 0 failed, zero warnings in the log.
- `scripts/test-firebase.sh unit` 1007 passed; `emulator` 67 + 340 passed; `transport` 19 passed. `static`: lint,
  typecheck and build ok, **npm audit fails** on advisories in dependencies (typescript-eslint, eslint/minimatch, re2js;
  17 total, 2 high) that this branch did not touch. Left for a dependency pass.
- `scripts/test-web.sh quick`: passed (the strict legal build embeds 42 files with no operator value missing).
  `full`: Playwright e2e flaky under load (another agent's Full UI run): first run 7 timeouts, second run 1 different
  timeout (webkit waiting-list offer); none touches legal or the operator, and the e2e builds do not use `npm run build`.
