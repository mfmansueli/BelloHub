# HOME-1: home visits, lite (D116), flow/w5-home

Contract: `docs/agent-notes/w5-onb-contract.md` (this branch: server contract and rules, booking web app, the app side of
a booked home visit). ONB-1 owns the WorkplaceMode model, onboarding, settings and the publish payload; nothing of
theirs was edited here.

## What changed

- **Server** (`844d736a`, `422f3c8e`): `publishProfile` takes `visitMode`, `serviceArea` (kept only for clientHomes
  or both) and `city`; `createBooking` takes `atClientHome` (forced on clientHomes, chosen on both, refused on studio;
  `homeVisitFor` in `lib/rules.ts`); Book again repeats it, leniently. Bookings keep `atClientHome: true`, never an
  address. getBooking, the .ics (no LOCATION, no map) and the e-mails (place block: "<Name> will message you for your
  address.", the get-in-touch line without WhatsApp) follow it. API.md 4, 5.8, 5.11, 5.17, 6.2, 8. No deploy.
- **Web** (`d1363a6f`, `474ec872`, `a08f9d75`, by a sub-agent, web/ only plus its DESIGN.md and docs/10 lines): hero
  line per mode, "Where?" on Bk-2 of a both page (the existing `Segmented`), home-visit card in place of the address
  on Bk-8/9/10, .ics without LOCATION, 14 localizations; rules in `web/src/app/booking/where.ts`.
- **App** (`6b44bf65` + this commit): `IncomingBooking.atClientHome` → `Appointment.atClientHome` (sealed,
  `VaultStorable` sensitive keys); `HomeVisitChip` (StatusChip + `StatusPalette.place`) on Home rows and next card, day
  list, visit screen; house glyph + spoken words on the calendar block; "Ask for the address" first in the message sheet
  of a home visit still ahead (`AddressRequestReply`). UI-test hook `-uiInbox homeVisit`.
- **Review fixes** (coordinator, 2026-11-28): the "Home visit" chip shows the house in place of the dot
  (`StatusStyle.leadsWithSymbol`, same chip metrics) everywhere it appears; the visit screen's time is on its own line
  under the chips for every visit and language (it sat beside them, off-centre, in pt-BR and de).
- **Docs**: D116, docs/05 (sealed field), docs/06 §1 (no client address anywhere), docs/07 §4.5, glossary row
  `home visit`, DESIGN.md (StatusPalette.place, Home visit).

## Verified

| What | How | Result |
|---|---|---|
| Server rules, no address stored, ics, e-mail lines, rebook | `test/integration/homeVisit.test.ts` (14) + unit | pass |
| Whole Firebase suite | `scripts/test-firebase.sh emulator` | 65 files, 435 tests pass |
| Web booking page (studio / home / both, 320/390/1440, light/dark, ar) | Playwright `home-visits.spec.ts` (32) + a11y, rtl, perf specs | 220 pass, 27 skipped; bundle 58.1/80 KB |
| App unit (import, seal, spoken label, quick reply, contrast) | `scripts/test.sh only` 11 unit suites | pass |
| App UI: chip on Home and visit, calendar glyph and VoiceOver, sheet preselects the reply | `HomeVisitUITests` (3, dark, en / pt-BR / de) + `BookingStatusUITests` | pass |
| Strings | `scripts/check-strings.sh --final` | 0 errors, 14 localizations |
| UI patterns | `scripts/check-ui-patterns.sh` | 0 |

Screenshots: `scratchpad/w5-home/app/` (app, dark) and `scratchpad/w5-home/web/` (web).

## Not verified

- Against the real Functions (no deploy): the page and the app ran only against the emulator, the web mock and the
  in-memory inbox.
- The publish side: ONB-1 sends `visitMode` / `serviceArea` / `city` from the app; until it merges, no real page is
  "both" or "clientHomes".
- A waiting-list offer link skips Bk-2, so on a both page that booking is always at the studio.
- The record has no client address, so "Ask for the address" shows for every home visit still ahead, even when she
  already knows it.
