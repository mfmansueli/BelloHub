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
| `CommonTasksAccessibilityUITests` | done | second commit | probe with `-uiDark`: 4 of 5 green, T7 a focus race in `type(_:intoField:)` (fixed: second tap) |
| `scripts/check-accessibility.sh` in `test.sh fast`, `check-warnings.sh`; baseline `scripts/accessibility-baseline.txt` | done | second commit | `--self-test` |
| `scripts/accessibility-report.py` (groups the `A11Y-FINDING` lines of a bundle) | done | | |
| Findings list for F1 and F2 (docs/plans/accessibility-findings.md) | in progress | | |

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
- **Reach**: 44 pt by default, 24 pt for `calendar.visit.` (week grid), 56 pt on every treatment-flow screen. Bar items
  and segmented-control segments are left to the hit-region audit: the system draws a 36 pt capsule (32 pt segment)
  and answers in more. Only fully visible, enabled controls are measured.
- **Header check** runs on the first audit of each screen (names without ","; "home, lower half" has scrolled its
  heading away). Traits come from the snapshot's unpublished `traits` property (as WebDriverAgent reads it); when a
  later Xcode drops it the check says it could not run instead of failing.
- **Arabic and Devanagari**: the clipped-text audit used to skip any label with one letter of those scripts. Now only
  the heuristic's forecast ("may be clipped at larger sizes", measured with Latin metrics) is left; a report that the
  text is cut now fails in every script.
- **Voice Control rule** ("a button's label starts with its visible text") only reads child texts of 4+ characters:
  initials ("MS"), weekday abbreviations ("seg") and day numbers are spelled out in the label on purpose. SwiftUI
  merges most buttons' children, so the rule sees few buttons; the device pass (H23 step 2) covers the rest.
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
- `BelloHubUITests/Support/XCUIApplication+Onboarding.swift` (mine, Support): `type(_:intoField:)` taps again when
  the first tap gave no focus.

## Keys for the copywriter

None: this slice adds no visible or spoken string.
