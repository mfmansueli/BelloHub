# w5-axa: accessibility test infrastructure (wave 5 R2, slice AX-A)

Branch `flow/w5-axa` from `flow-completeness` 8d6efa86, worktree `.claude/worktrees/w5-axa`. Simulator: "iPhone 18 Pro"
(`SIM_NAME="iPhone 18 Pro"`, 402 x 874 pt like the project's iPhone 17). Scope: docs/plans/wave-5.md AX-A,
accessibility-excellence.md section 5 A, parity items 2 and 9.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Shared audit (`BelloHubUITests/Support/Accessibility/`): `.all` minus contrast, one filter, label sweep, reach, header | done | 89797bcd, follow-ups | `AccessibilityAuditRulesTests` (UI target, no launch) |
| The 17 audit suites on the shared audit, every suite on the five audit localizations (`AuditRun`) | done; findings run in progress | 89797bcd | report runs (below) |
| Clipped-text audit no longer skips Arabic and Devanagari (`TallScript`: only the Latin-metrics forecast is left) | done | 89797bcd | rules tests |
| Dead `onboarding.permissions.continueButton` fallback removed (ImportAuditUITests) | done | 89797bcd | |
| Deeper large text (P9): `LargerTextUITests` | done | second commit | probe run: 5 of 6 green, Add client reach was the toolbar capsule (fixed in the check) |
| `CommonTasksAccessibilityUITests` | done | second commit | run 3 with `-uiDark`: 4 of 5 green; T7 passes on "iPhone 17e" (and ClientsUITests with it) but not on "iPhone 18 Pro", where no second text field ever takes focus: a simulator state, not the test (see below) |
| `scripts/check-accessibility.sh` in `test.sh fast`, `check-warnings.sh`; baseline `scripts/accessibility-baseline.txt` | done | second commit | `--self-test` |
| `scripts/accessibility-report.py` (groups the `A11Y-FINDING` lines of a bundle, or of a stopped run's staged output) | done | | |
| Findings list for F1 and F2: docs/plans/accessibility-findings.md (F1-02, F1-03; F2-01..05, F2-08..19; D-01; four withdrawn), the same ids in `AccessibilityFindings.known` | done | | report runs 1 and 2 (all 17 suites, five localizations, both sizes) |

## Runs

| Run | What | Result |
|---|---|---|
| 1, 2 (report) | all 17 suites, five localizations, both sizes | the findings; walk failures Record AX5 (menu), Clients and S12 AX5 (lazy list), fixed |
| 3 (report) | Onboarding, Home, Calendar, Clients, Record, Appointment, catalog, LargerText, CommonTasks `-uiDark`; en, de, ar | 47 of 49; no unknown finding; T7 (iPhone 18 Pro typing) and one rules test (fixed) |
| 4 (report) | TreatmentFlow, More, BookingSetup, Import, Services, Account, Health, Inbox, time-zone notice, S12; en, de, ar | 45 of 48; one new finding F2-19; Import default and Health AX5 walks fixed; More AX5 field sheet flaky |
| T7 check | ClientsUITests one test and T7 on "iPhone 17e" | 2 of 2 |
| fast, after merging flow-completeness | unit tests, check-accessibility gates | 3,201 passed |
| 5 (normal mode, after the merge) | rules tests, Health AX5, Import default, time-zone notice; en, ar | 24 of 24 |

## Decisions

- **One audit for every suite.** `app.auditAccessibility("<locale>[ AX5] <screen>", options)`: the 17 copies of the
  filter became `AuditIssueFilter` (pure, tested); a suite keeps only its own documented exceptions
  (`AuditExceptions`). The tag in front of the screen name is parsed (`AuditScreen`), so the walks did not change.
- **Known findings, not skipped checks.** A finding fails unless `AccessibilityFindings.known` lists it with its row
  in docs/plans/accessibility-findings.md; the slice that fixes it deletes the entry. `TEST_RUNNER_AUDIT_REPORT=1`
  fails nothing and prints every finding (`A11Y-FINDING` lines in the bundle's action log;
  `scripts/accessibility-report.py <bundle>` groups them).
- **"·" and isolate marks are reported, not failing** (`deferredRules`) until AX-V adopts `SpokenLabel` (R4): today
  every composed label uses them on purpose, and the fix is AX-D's builder plus AX-V's adoption, not a screen fix.
  (Superseded by w5-axv: `deferredRules` is gone; the screens not yet adopted are known findings V-01..V-04.)
- **Reach**: 44 pt by default, 24 pt for `calendar.visit.` (week grid), 56 pt on every treatment-flow screen. Bar items
  and segmented-control segments are left to the hit-region audit: the system draws a 36 pt capsule (32 pt segment)
  and answers in more. Only fully visible, enabled controls are measured.
- **Header check** runs on the first audit of each screen (names without ","; "home, lower half" has scrolled its
  heading away). Traits come from the snapshot's unpublished `traits` property (as WebDriverAgent reads it); when a
  later Xcode drops it the check says it could not run instead of failing.
- **Arabic and Devanagari**: the clipped-text audit used to skip any label with one letter of those scripts. Now only
  the heuristic's forecast ("may be clipped at larger sizes", measured with Latin metrics) is left; a report that the
  text is cut now fails in every script.
- **Voice Control rule is WCAG 2.5.3 "contains"** (`labelInName`), not "starts with": the composed labels say the
  client's name first on purpose (a visit block reads "Julia Mendes, Deep Cleansing, 10:30"), and "starts with" is
  only the WCAG advice. It reads child texts of 4+ characters only (initials, day numbers), ignoring case,
  punctuation, isolates and direction marks. SwiftUI merges most buttons' children, so the rule sees few buttons; the
  device pass (H23 step 2) covers the rest.
- **What the system draws is left out of the reach check, never out of the audit**: bar items, segments, switches
  (and the knob inside a labelled switch), steppers, fields, compact date and time pickers, the sheet grabber and the
  reorder grip (found by shape: 100 x 24 centred; 20-30 pt wide, a row tall, at an edge, no identifier). Links that are
  addresses in a sentence (WCAG 2.5.8 inline exception). Apple's hit-region audit still measures all of them.
- **Menu pickers stay findings** (F2-09, F2-16): the system draws them as 34 pt capsules and the hit-region audit
  accepts them, but the plan holds every control to 44 pt; they are listed by identifier, so a new one fails.
- **"Partially unsupported" Dynamic Type at the default size** (F2-11) is listed, not dismissed: it looks like the
  heuristic (the same rows are not reported at AX5 and the S12 walk measured one growing), but each needs a look.
- **A known finding matches by screen, rule, element prefix, size, detail and localization**, each with "|"
  alternatives, so an unnamed toolbar item is told apart from a new unnamed button by its size.
- **The design catalog's Dynamic Type audit is off**: the catalog pins its own text size (its size switch).
- **Avatar initials** (one to three capitals in a square of at most 64 pt) may keep their size: `View+FixedAvatarText`
  caps them on purpose so they fit the circle.
- **Typing tests on "iPhone 18 Pro" fail on this Mac**: after the first field, no text field takes keyboard focus
  (ClientsUITests fails the same way there, and both pass on "iPhone 17e"). The audits do not type much and ran
  there; T7 and anything that fills a form run on the project's default simulator. A retry in `type(_:intoField:)` did
  not help and was taken out again (it slowed every typed field).
- **Report runs stay under two hours each**: a detached command is stopped at two hours, and a stopped run leaves no
  action log; `accessibility-report.py` then reads the runners' output under the bundle's `Staging/`.
- **Audit localizations everywhere**: Account (was `en`, `ar`), the time-zone notice (was `en`, `pt-BR`) and the S12
  walk (default was `en`, `pt-BR`; Full still runs it in `en` only through `AUDIT_PLAN_LOCALES`) now use `AuditRun`.
- **`check-accessibility.sh` baseline** fails on a new offender and on a stale line, so the list only shrinks; AX-M owns
  the 15 lines (7 drag-only reorders, 8 swipes with no twin).
- **CommonTasks under every hook**: the hooks' behaviour is AX-D's; until it lands they are inert flags and the test
  still proves the tasks. Scrolling is allowed (Voice Control "scroll down", Switch Control's scroll action); swipe
  actions, drags and long presses are not used.

## Touched outside my files

- `scripts/test.sh`, `scripts/check-warnings.sh`: one line each to run `check-accessibility.sh`.
- `Config/TestPlans/UISmoke.xctestplan`: the two new slow suites skipped.
- `docs/13-TESTING-QUALITY.md` section 3: the shared audit and the gate.
- `BelloHubUITests/Support/XCUIApplication+Records.swift` (Support): `chooseRecordMenuItem` scrolls the menu at AX5
  (Export was below the fold, RecordAudit at AX5 failed on it).
- `BelloHubUITests/Support/XCUIApplication+Clients.swift` (Support): `waitForClientRow`, used by ClientsAudit and the
  S12 walk at AX5, where the cards above the lazy list push every row out of the tree.
- `docs/plans/accessibility-findings.md` (new): the F1, F2 and D findings.
- `docs/flows/backlog.md`: a new section with rows A11Y-01..03 pointing at the findings.

## Keys for the copywriter

None: this slice adds no visible or spoken string.
