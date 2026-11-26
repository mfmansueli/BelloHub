# w5-axs: accessibility S and the public pages (wave 5 R2)

Branch `flow/w5-axs` from `flow-completeness` (8d6efa86). Scope: docs/plans/wave-5.md row AX-S,
docs/plans/accessibility-excellence.md §2.9, §4 (human pass), §5 slice S and §6 (decisions).

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Web routes `/terms`, `/help`, `/accessibility` (+ `/legal/terms`, `/legal/privacy` aliases), links between the pages and on the landing page | done | bfcc9d79 | web quick green; `test/unit/info-pages.test.ts` 9/9; e2e `info-pages.spec.ts` 16/16 (axe en and ar, 320 px, links, Chromium and WebKit); a11y "public pages" + rtl.spec 21/21 |
| Accessibility statement `legal/accessibility-statement/<loc>/2026-11.md`, 14 localizations, in `check-legal-status.py` (DOCUMENTS and IN_USE) | done | bfcc9d79 | check-legal-status 112 documents, all rules green |
| `accessibility` reserved slug (web, server contracts, app `BookingSlug`) | done | bfcc9d79 | BookingSlugTests (in fast), firebase unit 1067/1067 |
| Help row "Accessibility feedback" (app) | done | 6c65353b | fast 3158/3158 (with `AccessibilityFeedbackMailTests`); `only` AccountUITests (accessibility feedback, write to support, help answers, problem reports) + AccountAuditUITests (en, ar, default and AX5): 6/6 |
| Store links fixed (14 files), Nutrition Labels draft and evidence matrix (docs/store/README.md) | done | docs commit | n/a (docs) |
| H23 in docs/14 | done | docs commit | n/a |
| Section-6 decisions as D-rows (docs/02 D85 to D94) and this slice's D95, D96 | done | docs commit | n/a |

Merge of `flow-completeness` (w5-axw, 4fa78e40) in 1b19505a: one conflict, the wave-5 rows AX-W and AX-S, both kept.
After the merge: fast 3158/3158, `test-web.sh quick` green (after `npm ci` for AX-W's new Guidepup dependency),
`info-pages.spec.ts` + axe "public pages" 18/18, `check-strings --final` green.
Also green: `scripts/test-web.sh quick` after every web change, `scripts/test-firebase.sh unit` (1067), `check-strings --final`.

## Files outside AX-S ownership touched (one line each)

- `BelloHub/DesignSystem/Tokens/Icon.swift` (AX-D): one case `accessibility = "accessibility"` for the Help row.
- `web/src/app/router.ts`, `web/src/app/App.tsx`: the four info routes, the `/legal/*` aliases, `accessibility` reserved; PrivacyPage moved to `routes/info/LegalPage.tsx`.
- `web/scripts/build-legal.ts`: `terms-dpa` and `accessibility-statement` embedded; writes `src/legal/generated/operator.json` (name, email) for /help.
- `web/scripts/lib/i18n-keys.ts`: namespace `info`.
- `web/test/unit/info-pages.test.ts`, `web/test/e2e/info-pages.spec.ts` (AX-W owns web/test): new files only.
- `firebase/functions/src/contracts/common.ts`: `accessibility` in RESERVED_SLUGS.
- `BelloHub/Models/Booking/BookingSlug.swift` and its test: same word.
- `BelloHub/Models/Common/SupportContact.swift`: `mailURL(subject:body:)` (body optional; nil keeps the old empty body).
- `Config/Locale/strings/s10-account.json`: Arabic `help.feedback.subtitle` was a feminine command (COPY-01), now "يمكن إخبارنا بما قد يساعد" (found by the translator while doing the Help row).
- `docs/store/*.md` (ST-01's in R5): only the two URLs per file.

## Decisions

- D85 to D94: the ten "Decided" bullets of accessibility-excellence.md §6, one row each.
- D95: the statement is a versioned legal draft (`legal/accessibility-statement/`), says "we do not claim full conformance", lists known limits and is re-checked every release; Help "Accessibility feedback" pre-fills app version, model identifier, iOS, language and readable settings (she edits before sending); 5 working days answer promise; reports become `a11y` backlog rows.
- D96: one-word pages `/privacy`, `/terms`, `/help`, `/accessibility`; store drafts fixed to `/terms` and `/privacy` and the `/legal/*` addresses kept as aliases; `accessibility` reserved.
- Help page content lives in web i18n keys (`info.*`), the statement in legal/ (versioned, checked by check-legal-status like the other texts).
- The support address on the web comes from `Config/Legal/operator.json` through the build (no second copy).
- Prefer Cross-Fade is not in the feedback e-mail: SwiftUI's `accessibilityPrefersCrossFadeTransitions` needs iOS 26.4 and the target is 26.0 (UIKit's flag is not read in a View by rule). Voice Control and Grayscale have no public signal either; she can add them in her words.
- The terms page shows the newest `terms-dpa` per localization as is; no new legal text was written for it (G owns the legal pass in R5).
- No postal address invented (D84: "Italia" from operator.json); no UK representative anywhere (D81).

## Left

- Booking pages' footer has no link to `/accessibility` (the footer is `components/Layout.tsx`, AX-W's): one line for AX-W or the coordinator.
- The statement's "Known limits" are true on 2026-11-26; after AX-D (Bold Text), AX-M (reorder, Voice Control names) and AX-V (rotors) merge, write `2026-12` (or `2026-11-2`) of the statement without the fixed limits.
- Nutrition Labels: VoiceOver, Voice Control and Differentiate Without Color are ⏳ until AX-A, AX-M, AX-V, AX-D and F1/F2 merge; the declarations through the API only on the owner's yes (OW-05).
- The `terms-dpa` text shown on /terms still says "12-word backup key"; that is G's legal pass (R5), noted here because the page is now public.
- Translator follow-ups (not in this slice's files): es glossary "registro gratuito" vs app `help.topic.freeRegistrations.question` "registros gratis"; id/hi/ar glossary "booking link" rows differ from the catalog (catalog followed); iOS setting names in the feedback e-mail written from memory (check on a device per language: es "Control por botón", "Inverter cores"; it "Inversione colori"; tr "Yanıp Sönen Işıkları Karart", "Karşıtlığı Artır"; fr "Atténuer les flashs lumineux"; id "Inversi Warna", "Redupkan Cahaya Berkedip"; hi "रंग इनवर्ट करें", "फ़्लैश होती लाइटें मंद करें").
- Deploy to dev (hosting) at the end of R2 makes the pages live.

## Keys for the copywriter

App (`Config/Locale/strings/w5-axs.json`, added): `help.accessibility`, `help.accessibility.subtitle`,
`help.mail.accessibilitySubject`, `help.accessibilityMail.prompt`, `help.accessibilityMail.details`,
`help.accessibilityMail.app`, `help.accessibilityMail.device`, `help.accessibilityMail.language`,
`help.accessibilityMail.settings`, `help.accessibilityMail.noSettings`, and the setting names
`help.accessibilityMail.setting.{voiceOver, switchControl, largerText, boldText, increaseContrast, reduceMotion,
reduceTransparency, differentiateWithoutColor, invertColors, buttonShapes, dimFlashingLights, darkMode}`.

App, changed: `help.feedback.subtitle` (ar only, COPY-01).

Web (`web/src/i18n/*.json`, added; es-419 and en-GB derived): `info.nav.label`, `info.link.terms`, `info.link.help`,
`info.link.accessibility`, `info.accessibility.title`, `info.help.lead`, `info.help.write`, `info.help.answerTime`,
`info.help.clients.title`, `info.help.clients.text`, `info.help.pros.title`, `info.help.{start, records, price,
cancel, delete}.{q, a}`.

Legal (new document, 14 files): `legal/accessibility-statement/<loc>/2026-11.md` (English master `en`; en-GB derived
by spelling, es-419 copied from es-MX). Drafted in English by this slice, the 11 other languages by bellohub-translator
agents; the copywriter has not reviewed any of it yet.

Removed: none.
