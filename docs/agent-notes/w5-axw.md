# w5-axw: accessibility W, the web page and e-mails beyond AA (wave 5, R2)

Branch `flow/w5-axw` from `flow-completeness` (8d6efa86). Plan: docs/plans/wave-5.md row AX-W;
docs/plans/accessibility-excellence.md §2.3 (Reduce Transparency), §2.5 (time pressure, help, readability), §2.6
(2.4.11, 2.4.13), §2.7 (forced colours, Guidepup), §2.8 (e-mails), §4 Web/E-mail, §5 slice W; w3-webcal.md:82,
w4-web.md:87 (WebKit CSP flake).

## Items

| # | Item | Status | Commit | Tests |
|---|---|---|---|---|
| 1 | E-mails: wrapper roles, preheader, dark mode, descriptive links, 14 px, axe on every template in 14 languages | done | 48aaf0ed | firebase static, unit 1091 (new emailAccessibility.test.ts: 16 templates x 14 locales x 2 variants through axe-core in jsdom, plus a sanity test that a broken e-mail fails) |
| 2 | Web CSS: forced colours, Reduce Transparency scrim, scroll padding under the sticky bar (2.4.11) | done | b0980fa7 | display-settings.spec.ts (forced colours + axe, Reduce Transparency via CDP), focus-obscured.spec.ts (fails without the padding) |
| 3 | Focus ring contrast (3:1 on page, card, well, tints; light, dark, increased; hero ink on the hero) | done | b0980fa7 | focus-ring.test.ts (34) |
| 4 | One help slot at the end of main (3.2.6) | done | 5dd1b4d6 | help-slot.spec.ts (Bk-9, paused, Bk-11 list, paused page with the message in the bar); full Playwright 333 passed |
| 5 | Hold line on the time step + the 11-minute test | done | d77db7b8 | hold.spec.ts (chromium + webkit, 6 passed: no timer role; after 11 min a free time books, a taken one offers the next with name, phone, e-mail kept) |
| 6 | Guidepup virtual screen reader on the booking flow | done | 5e15c3f5 | screen-reader.test.tsx (fails with the old live region) |
| 7 | Readability report (en, en-GB FK grade; pt-BR Flesch; pages and e-mails) | done (report only) | 3f73d8aa | readability.test.ts (14); test-web quick prints: pages en 2.9, en-GB 2.9, pt-BR ease 52; e-mails en 5.3, pt-BR 52 |
| 8 | WebKit `style-src-elem` CSP timeout on the code step | done | b0980fa7 | screen-focus.test.tsx (3, fail with useEffect); WebKit booking + interaction + verify-fallback x8: 376 passed, 0 failed (was 4 timeouts in 304) |
| 9 | SEC-23 hosting sync and SEC-25 Trusted Types + browsing-topics (backlog rows marked AX-W) | done | fc008eb4 | hostingConfig.test.ts (6, both blocks equal), security.spec.ts Trusted Types (fails without the header); full Playwright with the new CSP 339 passed |

## Decisions

- E-mail preheader: no new copy. The hidden preheader is the message's own first paragraph without the address (what a
  mail app previews anyway), followed by invisible spacers so the preview stops there instead of running into "Where"
  and the button. `EmailText.preheader` is optional, so the copywriter can write a dedicated line per template later
  without code changes.
- E-mail links: in the HTML part an address is never link text. A line holding the personal link becomes the "Change or
  cancel" button; a line holding the booking page (declined, canceled, expired, client canceled) becomes a "Choose a
  time" button (new label `chooseTime`); an address inside a sentence (none in the templates today) gets the label or,
  without one, the host name. The plain-text part keeps every address as it was.
- E-mail dark mode uses the web dark tokens (page = --bg dark #0E0E0E, not a dark ivory): every pair measured at 4.5:1 in
  messaging.test.ts. Light stays inline, so a client that strips the `<style>` block shows the light e-mail, which passes.
- axe on e-mails runs WCAG 2.0-2.2 A/AA plus best-practice with three page-level rules off (region, landmark-one-main,
  page-has-heading-one): the message is one article inside the mail app's own page. Colour contrast is not measurable in
  jsdom; the palettes are measured directly instead.

- WebKit CSP flake, root cause: Screen moved focus to the step heading in a deferred `useEffect`; on a slow WebKit run it
  ran after Playwright had started filling the code field, so the field lost its value, Verify stayed disabled and the
  test timed out. The CSP line was a symptom: Playwright's failure screenshot injects a caret style. Fix: focus in
  `useLayoutEffect`, and skip when focus is already inside main; the guard excuses that one screenshot style only in
  a test that already failed.
- Help slot rule: messaging her stays in the bar when it is the page's primary action (paused page, no-times with her
  number); a secondary "Message {name}", the Questions row and the calm "no number" line go to one `help-slot` at the
  end of main, the same place on every page. Error remedies (seal failed, try again) stay next to the error.
- Reduce Transparency: the sheet backdrop becomes an opaque-enough scrim rgba(46,51,41,0.72) with no blur.
- Focus ring: one --focus token measured at 3:1 on every surface; on the hero gradient it is the hero ink.
- Hold line: one sentence, no countdown, no timer role (2.2.1); after the hold ends a taken time is handled by the
  existing slot-taken notice and the draft is kept.
- Focus-obscured test is Chromium only: Playwright's WebKit does not scroll the focused element into view on Tab
  (measured), so the test would prove nothing there.
- Readability is report only (no gate): the targets (grade <= 8, Martins ease >= 50) pass today; `--gate` exists for
  when the copywriter wants it to fail the build. pt-BR outliers are printed for the copywriter.
- Time list on Bk-4 is no longer `aria-live`: the Guidepup test showed every load read the whole list as one
  run-together line. The calendar's status line, the error alert and a `role=status` "no free times" carry the news.
- Trusted Types: `trusted-types 'none'` (no policy may be created) since the page has no HTML sink; the full suite runs
  clean under it. No CSP report endpoint (SEC-25's other half): it would need a new public function; left.

## Files outside AX-W's set (one line each)

- web/src/routes/** (BookingHome, ManagePage, FindPage, RebookPage, ReschedulePage, CancelPage, ReviewStep): props move to `help`/`footer` of Screen; no logic change (owner in R2: none; J-server not in these lines).
- web/src/routes/booking/TimeStep.tsx: the hold line and the live region removed.
- web/src/i18n/*.json: `bk4.hold` in 14 localizations (allowed by the brief).
- web/scripts/check-readability.ts, web/scripts/lib/readability.ts, web/package.json (script, Guidepup dev dependency), scripts/test-web.sh (report step).
- web/hosting.json, firebase/firebase.json, firebase/functions/test/unit/hostingConfig.test.ts: SEC-23 and SEC-25 (backlog rows assigned to AX-W).
- firebase/functions/package.json: axe-core, jsdom, @types/jsdom dev dependencies for the e-mail axe test.
- DESIGN.md (client web bullet), docs/flows/backlog.md (SEC-23, SEC-25), docs/plans/wave-5.md (AX-W row).

## Keys for the copywriter

- Web `bk4.hold` (web/src/i18n, all 14; en-GB and es-419 derived): en "We keep the time you pick for a few minutes
  while you finish. If someone else books it first, you will see the next free times, and what you typed stays." Draft,
  for the copywriter and the translator.

- E-mail label `chooseTime` (firebase/functions/src/messaging/emailTemplates.ts, EMAIL_LABELS), new, 12 written +
  en-GB by britishSpelling: en "Choose a time"; pt-BR/pt-PT "Escolher um horário"; es-MX "Elegir un horario"; es "Elegir
  una hora"; it "Scegli un orario"; fr "Choisir un créneau"; de "Termin wählen"; tr "Saat seç"; id "Pilih waktu"; hi
  "समय चुनें"; ar "اختيار موعد" (verbal noun, no gendered command). The button to the booking page in the HTML part.
- E-mail preheaders: optional `preheader` per template, none written (the first paragraph is used). Copywriter's call
  whether any template deserves its own line.

## Left

- `scripts/test-firebase.sh emulator` and the merge of flow-completeness: see the final report.
- Optional: a nightly real VoiceOver run (Guidepup with the macOS driver); a CSP report endpoint (SEC-25); turning the
  readability `--gate` on for the e-mails.
