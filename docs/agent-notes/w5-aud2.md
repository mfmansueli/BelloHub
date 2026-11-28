# w5-aud2: wave-end audit fixes, slice 2 (wave 5, AUD-2)

Branch `flow/w5-aud2` from `flow-completeness` (14318b37). Worktree `.claude/worktrees/w5-aud2`. Source: the wave-end
Full run (test-Full-ui-20261127-150810, 30 audit failures). Scope: RecordAuditUITests, AppointmentAuditUITests,
TreatmentFlowAuditUITests, HealthAuditUITests, ServicesAuditUITests, DesignCatalogAuditUITests. Nothing pushed or
deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| Spoken labels (no isolate marks, no " · ") on Records, Appointments, Health, Treatment, Services, Products, Credentials | done | 2e052aa2 | fast 3478/0; audits below |
| ChoiceCard takes a `Text` (Cancel's "Ana is canceling"); ToggleRow `spokenSubtitle` (the patch-test hours) | done | 2e052aa2, 432fef74, aligned with aud1 after | fast |
| More headline and availability line, quick access headline (`SettingsSubtitles`) | done | 2e052aa2 | Services audit's "more" screen |
| Design catalog: greeting, tertiary sample, hero line spoken; `View.plainLinkTarget()` (catalog.button.plainLink 44 pt) | done | 2e052aa2 | DesignCatalogAuditUITests |
| `appointment.service` clipped: audit false positive, `AuditIssueFilter.spokenLongerThanShown` | done | 2e052aa2 | AccessibilityAuditRulesTests (new test) |
| Services audit walk: picker before the settings (de AX5 closed the sheet) | done | 2e052aa2 | ServicesAuditUITests |
| UI batch (six audit classes + rules tests, en, de, ar) | done | f8fcae8d | 38 passed, 0 failed (test-Full-20261127-193007) |
| Merge flow-completeness | done (already contained: 14318b37) | | fast at the end |

## What was done

- **The pattern.** A catalog string with an argument comes back from `String(localized:)` with each argument wrapped
  in bidi isolates (U+2068/U+2069, in every language for strings, in Arabic for numbers too), and SwiftUI's
  `Text(LocalizedStringResource)` reads them into the accessibility label. Every such `Text` in the six suites'
  screens now goes through `Text(spoken:locale:)` (visible text unchanged, label through `SpokenLabel`). Done
  with a scripted pass (balanced-paren rewrite of `Text(<resource>.localized(in: locale))` →
  `Text(spoken: <resource>, locale: locale)`) over `Screens/Records`, `Appointments`, `Health`, `Treatment`,
  `Services`, `Products`, `Credentials`, plus the rows built from verbatim strings with " · " or `BidiIsolate`
  (consent and patch-test rows, service/add-on/product/credential details, the treatment flow's service and date line,
  the listening subtitle, the booking choice, the review card value, the autosave line, the record trail detail,
  the cancel and no-show message previews, the reminder delivery line, "noted by you").
- **Shared components.** `MenuRow`'s title and value are spoken (the add-on minutes "+15 min" read with isolates).
  `ChoiceCard` (Design System, which cannot know `SpokenLabel`) gained an initializer that takes a `Text`, so a
  screen hands it `Text(spoken:locale:)`; the `String` initializer is unchanged for every other caller. `ToggleRow`
  takes `spokenSubtitle` beside aud1's `spokenTitle`. A Toggle's and a Button's child texts are their own elements in the audit, so a label override on the
  control alone was not enough.
- **More.** `SettingsSubtitles.availability` and the headline ("Esthetician · Brazil") in More and in the quick access
  sheet are spoken. MoreAuditUITests is aud1's class: the same lines, so a merge of both slices may meet here.
- **Design catalog.** It already reads `AppLocalization` from Models, so it uses `SpokenLabel` directly (not
  `Text(spoken:)`, which lives in Screens/Shared). `View.plainLinkTarget()` (next to `buttonShapeOutline()`):
  side padding, 44 x 44 pt minimum and `contentShape`, so a plain text link answers in its frame; the catalog's
  sample and Personalization's Restore use it.
- **False positive filtered.** `appointment.service` ("Brazilian Glow · 1 h 30 min", read "Brazilian Glow, 1 hour,
  30 minutes" through `Text(verbatim:spokenAs:)`): the clipped-text heuristic lays out the spoken label. The frames
  (185 x 20 pt default, 220 x 172 pt AX5) are narrower than the ~255 pt the header leaves and the text has no line
  limit, so it was drawn whole. `AuditIssueFilter.spokenLongerThanShown` lists that identifier only, with a rules
  test. Home's `home.next.when` has the same cause (aud1's suite): adding its identifier to the set is enough.
- **Services walk.** In German at AX5 the climb back to the contraindications row failed and the fallback's swipes to
  the top pulled the form sheet down (the failure listed More's buttons). The walk now opens the picker right after
  the contraindications audit and audits the settings after coming back, with short drags only.

## Overlap with w5-aud1 (checked at 3dc5f379 on flow/w5-aud1)

aud1 touched the same shared files. This branch was aligned with its hunks so the coordinator's merge stays small:
`MenuRow`, `SettingsSubtitles`, More's and quick access's headline are now the same lines as aud1's (git merges them
clean); `AuditIssueFilter.spokenLongerThanShown` is aud1's text and place with `appointment.service` added to the set
(conflict on that one line: keep both identifiers); `ToggleRow` is aud1's `spokenTitle` plus `spokenSubtitle`
(conflict: keep this branch's file, a superset). The two rules tests (`home.next.when`, `appointment.service`) are
separate functions.

## Decisions taken (small, reversible)

- Durations in the rows (services "60 min", add-ons "+15 min", patch tests "24 h") stay short in the spoken label too:
  spelling them out would make the clipped heuristic report every row (the same false positive as
  `appointment.service`). Revert = `Text(verbatim:spokenAs:)` with `Formatters.spokenDuration` per row plus their
  identifiers in `spokenLongerThanShown`.
- The audit run in this slice used en, de, ar (`TEST_RUNNER_AUDIT_LOCALES`): pt-BR and hi showed only the same
  elements as en in the Full run; the coordinator's wave-end run covers all five.

## Keys for the copywriter

- Added, changed, removed: none (no visible text changed; only accessibility labels, built from existing strings).

## Test runs

- `scripts/test.sh fast` at 432fef74 (ebe978ae only trims a line): 3478 passed, 0 failed (test-Fast-20261127-192517).

- `TEST_RUNNER_AUDIT_LOCALES=en,de,ar scripts/test.sh only` RecordAuditUITests, AppointmentAuditUITests,
  TreatmentFlowAuditUITests, HealthAuditUITests, ServicesAuditUITests, DesignCatalogAuditUITests,
  AccessibilityAuditRulesTests --parallel 2 (at f8fcae8d): 38 passed, 0 failed in 2422 s
  (test-Full-20261127-193007); every audit test of the six classes passed first time, so no rerun.
- `scripts/test.sh fast` at the last commit (ToggleRow newline, notes): 3478 passed, 0 failed, no warning
  (test-Fast-20261127-201935).

## Left

- pt-BR and hi were not walked in this slice's run (same elements as en in the Full run); the coordinator's wave-end
  audit run covers them.
- Merging with flow/w5-aud1: two expected one-line conflicts (see Overlap).
