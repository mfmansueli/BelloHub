# w5-axf2: accessibility fixes F2 (wave 5 R4, slice AX-F2)

Branch `flow/w5-axf2` from `flow-completeness` (9ccd67cf). Worktree `.claude/worktrees/w5-axf2`. Scope: docs/plans/wave-5.md
AX-F2; docs/plans/accessibility-findings.md F2 rows; accessibility-excellence.md §5 F2; AX-D's findings
(docs/agent-notes/w5-axd.md); backlog R2-04 and R2-01. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| R2-04 Show Borders (iOS 26's name for Button Shapes) in DESIGN.md, the plan, docs/14, plan.md, code comments | done | 99f0ef87 | docs and comments only |
| F2-05 birthday Clear, F2-08 Information Edit / Edit details / Book, F2-17 Select all, F2-19 Plan legal links: 44 x 44 pt with `contentShape` on the label | done | 169a95e2 + follow-up | fast; Clients UI; audits by the coordinator |
| F2-09 (incident, correction), F2-16, F2-18: `MenuRow` (DesignSystem), the whole row is the native menu, 56 pt; label = title then value as shown | done | 169a95e2 | fast; Clients / More UI |
| F2-12 stop confirmation: a system confirmation dialog, `needsHeader = false` for that audit | done | 169a95e2 | BookingSetup audit (coordinator) |
| F2-13 flash 56 pt on the label + Large Content Viewer; F2-15 flow at `.controlSize(.large)`: chips 56 pt, disclosure titles, service and photo-visibility menus, retry, products add button | done | 169a95e2 | TreatmentFlow UI; TreatmentFlow audit (coordinator) |
| F2-14 the empty keyboard prediction bar (3 unnamed 134 x 44 buttons above the keys) is the system's: `AuditGeometry.isPredictionBarCell` | done | 169a95e2 | AccessibilityAuditRulesTests |
| AX-D: swipe fills `SwipePalette` (white title 4.5:1 light and dark, 7:1 Increase Contrast); camera switch and slider sage | done | 169a95e2 | SwipePaletteContrastTests |
| AX-D: Show Borders outline on plain text links (Plan legal, Personalization Restore); Large Content Viewer on icon-only buttons (flash; the others in my screens are toolbar items, which the system covers) | done | follow-up | build |
| F2-01, F2-11 (part): icons inside one element follow the text (AddRowLabel, FooterNote, TimelineBookingRow); six list add rows now use AddRowLabel | done, to confirm by the report run | 169a95e2 | report run |
| F2-02, F2-03, F2-11 (rest) | in progress: report-mode run of Clients, More, Record audits decides | | |
| R2-01 web e2e: axe target-size on times under the sticky bar | done, to run | follow-up | display-settings.spec.ts |

## Skipped on purpose (other owners)

- **The lock keeps an open sheet's text** (excellence §5 F1/F2): TS-06 owns the lock screens now.
- **F2-04** (Sign in, code step, the loose "hub" wordmark at AX5): `Screens/SignIn` is TS-06's.
- **F2-09, onboarding part** (`onboarding.services.firstMenu`, `onboarding.services.durationMenu`) and **F2-10** (the
  region menu's flag emoji on About you): `Screens/Onboarding` is TS-06's. Their entries stay in
  `AccessibilityFindings.known` (F2-09 narrowed to the onboarding identifiers). `MenuRow` is the fix for F2-09 there.

## Decisions taken (small, reversible)

- **Menus are whole rows** (`MenuRow`), not `.controlSize(.large)` on the system menu: a system capsule's size is the
  system's and changes between releases; the row's frame is ours, so 56 pt is certain. The choices stay the system
  menu (check mark, VoiceOver, Switch Control). The spoken name is "title, value" with no separate value, so Voice
  Control finds every word on the row (WCAG 2.5.3). Revert: `MenuRow` back to `Picker(.menu)` in one file per site.
- **Swipe fills are their own namespace** (`SwipePalette`): the system always draws white on them, so each job has
  one deep fill in both appearances (deep orange, deep sage, slate, graphite) instead of the text tokens, which go
  light in dark mode. Destructive keeps the system red.
- **The camera's switch and slider are sage**, like every `ToggleRow`: the white knob on the dark brand orange was
  under 3:1.
- **Inline icons follow their text to AX5** (AddRowLabel, FooterNote, the timeline row): AX-D's AX3 cap stays for glyphs
  in discs and buttons; an icon inside a line of text in one element grows with the words (no row outgrows anything).
- **The treatment flow sets `.controlSize(.large)`**, and `BelloButtonStyle` gives chips 56 pt under it; one switch
  for the whole flow instead of a modifier on every chip.
- **The stop confirmation needs no heading**: it is the system's dialog over a page that has its heading; the audit
  option says so (F2-12), with the reason in the walk.
- **The empty prediction bar is dismissed by shape** (a third of the width, 36-52 pt, within 64 pt of the keyboard top,
  unnamed, no identifier), so an unnamed button of ours anywhere else still fails.
- **R2-01**: the Bk-4 axe pass runs in a viewport tall enough for the whole page, so no time is under the sticky bar.

## Keys for the copywriter

None added, changed or removed: every new spoken name is made of existing strings (the row title and the value it
shows). The flash's Large Content Viewer reuses `treatmentFlow.camera.flash`.

## Files touched outside the slice's screens (one line each)

- `DesignSystem/Components/MenuRow.swift` (new), `DesignSystem/Tokens/SwipePalette.swift` (new), `Spacing.gloveTarget`,
  `BelloButtonStyle` (chip height under `.controlSize(.large)`), `AddRowLabel` and `FooterNote` (icon font): shared, F1 may
  see them in a merge.
- `BelloHubUITests`: `AuditGeometry`, the sweep filter, `AccessibilityAuditRulesTests`, `BookingSetupAuditUITests`
  (stop confirmation option), `AccessibilityFindings` (entries removed), `CommonTasksAccessibilityUITests` (a comment).
- `web/test/e2e/display-settings.spec.ts` (R2-01).

## Left
