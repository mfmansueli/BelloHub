# w5-left: wave-5 layout leftovers (LEFT-1)

Branch `flow/w5-left` from `layout-tweaks` (2bf1da52). Worktree `.claude/worktrees/w5-left`. Nothing pushed, merged or
deployed.

| Item | State | Commit |
|---|---|---|
| 1. Booking page "Requirements to go online" | "Before going online" (pt-BR "Antes de entrar no ar", the button's verb); `ChecklistRow` chips: Required (link, services, while missing), Optional (place, WhatsApp), Check (starter hours); notices "Add the required items to go online" / "Ready to go online"; 8 unused `bookingSettings.requirements.*` keys pruned; no-show row "Quick replies" (LANG-08), subtitle "messages" | 70cb5bf0 |
| 2. CAL-1 translator follow-ups | Arabic COPY-01 app-wide (~45 keys, feminine commands تذكّري, احتفظي, دوّني, اسمحي, قرّري and the rest) and the booking pages (36 lines of web/src/i18n/ar.json); check-strings fails on them; Indonesian "tanggal ini" for a chosen day (8 rows); Arabic week tiles agree with their sections; de/tr/ar "This week" kept (translator) | 70cb5bf0, d58bf89f |
| 3. CalendarUITests menu flake | `XCUIApplication+Menus`: identifier or English label in one live query (buttons or menu items), until hittable, press tried twice; moved-visit tests press a visit of the page on screen; visit menu Cancel has an id. TimeZoneNotice and Appointment tests share `menuItem` | ef41cd7b |
| 4a. Bold Text on Welcome | already: WelcomeFitTests row lines with Bold Text (1bfe099a); added: the rows fit on the SE with Bold Text too | 70cb5bf0, 7316bca4 |
| 4b. German Welcome headline | "Dein Kalender, die Akte jeder Person." (translator; was "mit allen Akten") | 70cb5bf0 |
| 4c. privacy.where.phone.subtitle | already done: PRIV-05, 5de8acde | - |
| 4d. clientKnowledge.error.save | already the same as clientForm.error.save in all 12 batch languages (translator checked) | - |
| 4e. Hindi gendered आप | none of "सकती" left; one "देख रही हैं" fixed (inbox.error.offline) | 70cb5bf0 |
| 4f. Team screen | hidden in v1 (MoreView, D62-13); TeamView and team.* keys kept for later, copy unchanged | - |
| 4g. Quick replies glossary | app and glossary agree (LANG-08 tr Hızlı yanıtlar, hi त्वरित जवाब); no Hazır yanıt / त्वरित उत्तर left; the no-show row now uses the name | 70cb5bf0 |
| 4h. quickReplies.default.comeBack.text.v1 | already present (w4-settings.json, 442bb329 / dd5f89b6) and read by `QuickReplyUpgrade` | - |

Words: bellohub-copywriter (English master, pt-BR), bellohub-translator (the rest).

## Verification

- `check-strings.sh --final`, `check-ui-patterns.sh`: pass. `test.sh fast`: 3822 passed, no warning.
- UI: PublishUITests, TimeZoneNoticeUITests, AppointmentUITests/testEditTakesAVisitOutOfItsPlan, WelcomeUITests,
  OnboardingUITests/testBackOnAboutAsksAndReadyGoesBack, OnboardingReviewUITests, BookingPageReviewUITests; CalendarUITests
  with --repeat 3 (see the report).
- Screenshots looked at (build/screenshots/left): readiness pending and ready, pt-BR, en, de, ar, dark and light; the
  setup's Ready step in the four.

## Added during the run (coordinator, 2026-11-29)

- Merged `layout-tweaks` (SNAP-1) in: 5a38fedd.
- LEFT-02: `PagedScroller` re-corrects after the pages change (business time zone read late); `chooseMenuItem` for the ⋯
  menu. CalendarUITests + readiness, --repeat 3: 10 tests × 3, 0 failures.
- LANG-26 booking request: one term per language, app and push (pt-BR "pedido de agendamento", es "solicitud de cita",
  it, fr, tr, id, hi, ar aligned; 10 strings); check-strings fails on the losing variants. eee5f02f.
- de guardian on the booking page: "eine sorgeberechtigte Person" (web cl4.minor.text).
- de privacy policy: wording for the next legal version in `w5-left-legal-de-sorgeberechtigt.md` (not applied, D100).

## Follow-ups

- No seed has a place without an address, so "Optional" is covered by ChecklistRowTests and the preview, not a shot.
- Booking pages (web/src/i18n/ar.json) changed: deploy with the next hosting deploy (owner's standing OK for dev).
