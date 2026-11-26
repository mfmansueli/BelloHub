# w5-axa: accessibility test infrastructure (wave 5 R2, slice AX-A)

Branch `flow/w5-axa` from `flow-completeness` 8d6efa86, worktree `.claude/worktrees/w5-axa`. Simulator: "iPhone 18 Pro"
(`SIM_NAME="iPhone 18 Pro"`, 402 x 874 pt like the project's iPhone 17). Scope: docs/plans/wave-5.md AX-A,
accessibility-excellence.md section 5 A, parity items 2 and 9.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Shared audit (`BelloHubUITests/Support/Accessibility/`): `.all` minus contrast, one filter, label sweep, reach, header | in progress | | |
| The 17 audit suites on the shared audit, every suite on the five audit localizations (`AuditRun`) | in progress | | |
| Clipped-text audit no longer skips Arabic and Devanagari (`TallScript`: only the Latin-metrics forecast is left) | in progress | | |
| Dead `onboarding.permissions.continueButton` fallback removed (ImportAuditUITests) | done (uncommitted) | | |
| Deeper large text (P9): `LargerTextUITests` | left | | |
| `CommonTasksAccessibilityUITests` | left | | |
| `scripts/check-accessibility.sh` in `test.sh fast` | left | | |
| Findings list for F1 and F2 (docs/plans/accessibility-findings.md) | left | | |

## Decisions

## Touched outside my files

## Keys for the copywriter

None: this slice adds no visible or spoken string.
