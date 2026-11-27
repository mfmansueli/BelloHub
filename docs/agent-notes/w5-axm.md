# w5-axm: accessibility M, motor and voice (wave 5 R4, slice AX-M)

Branch `flow/w5-axm` from `flow-completeness` (d5a26ff7). Worktree `.claude/worktrees/w5-axm`. Scope: docs/plans/wave-5.md
AX-M; accessibility-excellence.md section 2.1 (Voice Control, reorder, Switch Control), section 2.5 (interruptions,
2.2.5) and section 5 round 2 M; the leftovers AX-F2 left for TS-06 (docs/agent-notes/w5-axf2.md): F2-04, F2-10, the
onboarding half of F2-09, the lock keeping an open sheet's text. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| `ReorderActions` (DesignSystem/Accessibility: `ReorderStep`, `ReorderMenuItems`, `.reorderActions`) in the 7 reorderable lists: Services, Add-ons, Tags, Record fields (her own), Suggested answers, Personalization, Client knowledge | done | a2bbc1d4 | ReorderStepTests; ServicesUITests.testMovingAServiceWithTheLongPressMenuKeepsTheOrder |
| Swipe twins: every `.swipeActions` also in the row's long-press menu (Availability days off, Credentials, Products, Record fields both sections, Services, Add-ons, Personalization; ClientRowActions' preview) | done | a2bbc1d4 | check-accessibility.sh (baseline empty of AX-M lines) |
| `check-accessibility.sh`: `.reorderActions(` counts for the reorder and the swipe rules; self-test case added | done | a2bbc1d4 | --self-test |
| Keyboard: Escape on every sheet toolbar Cancel / Close (50 sites) and on `SheetHeader`'s close, Return on the 15 Save / Add / Done | done | a2bbc1d4 | build; device pass H23 step 4 |
| F2-09 onboarding: first service's Service and Duration menus are `MenuRow`s | done | a7ff4fbc | OnboardingUITests (batched run) |
| F2-10: no flag in About you's region menu | done | a7ff4fbc | OnboardingUITests |
| F2-04: Sign in shows the mark alone (named "Bello Hub") at the accessibility sizes | done | a7ff4fbc | audits (coordinator) |
| F2-04, F2-09, F2-10 entries removed from `AccessibilityFindings.known` | done | a7ff4fbc | audits (coordinator) |
| The lock keeps an open sheet's text: `LockCoverPresenter` (Screens/Main/Support), `RootGate.showsApp` / `appWasOpen` | done | ee377a47 | RootGateTests (2 new); LockUITests.testTheLockKeepsAnOpenSheetAndWhatSheTyped (new `-uiBiometrics cancelSecond`) |
| P4 Voice Control: short input labels "Add", "More", "Remove" on long-named icon buttons outside AX-V's screens | done | ee377a47 | build |
| P6 custom actions and values | done as part of the above (Move up / down / to top, swipe twins); the one custom control (before/after slider) already had its value; no other custom control found | | |
| Recovery phrase paste (excellence section 5 M): the system `PasteButton` under the 12-word field (its own words, no pasteboard prompt) | done | 7df63030 | build |
| Week grid 24 pt, glove targets | already done by AX-F1 (1b512019) and AX-F2 (169a95e2); nothing to do | | |

## Decisions taken (small, reversible)

1. **Move to top only from the third row**: on the second it repeats Move up. The long-press menu keeps its shape (Move
   up and Move down always, disabled at the ends; Move to top from a list of three); the named accessibility actions
   list only the steps that move the row (an action that does nothing is noise in the VoiceOver rotor).
2. **Client knowledge rows get named actions only, no long-press menu**: each row is a text field, and a long press there
   places the cursor. Sighted Dwell or Switch Control users still have Switch Control's menu with the named actions.
3. **The long-press menu carries the swipe actions first, then the move steps**, so one menu serves both twins (one
   `.reorderActions { rowActions }` instead of two context menus).
4. **Suggested answers and Tags got a Delete / Remove in the long-press menu** too (their delete was the system swipe of
   `.onDelete`, which the gate does not see, but Voice Control users could not reach it). Tags still asks first.
5. **The lock is a window above the app, not a stage**, when the app was open in this session (the plan's "the lock is
   an overlay"). A SwiftUI overlay cannot cover a sheet (UIKit presents sheets above the root view), and the stage switch
   tore the app down, so a half-typed client was lost after Face ID. The vault keys still leave memory at the lock
   (`KeyManager.lock`), the services stop and clear as before (the stage still changes), the app's window is hidden
   from VoiceOver and Switch Control (`accessibilityElementsHidden`) and its keyboard is put away (`endEditing`).
   Trade-off, written for the security review: what the screens under the lock already hold (an open record, a list)
   stays in the app's memory while locked, as it does while the app is in the background inside the grace period;
   nothing is read from the vault while locked. Revert: `RootGate.showsApp` returning `stage == .app`.
6. **Return on Save / Add / Done** of sheet toolbars, Escape on Cancel / Close: Full Keyboard Access and a Bluetooth
   keyboard. A text field keeps its own Return (UIKit gives text input priority over key commands); to confirm by hand
   in H23 step 4 with a multi-line note.
7. **No app-wide keyboard shortcuts beyond Return and Escape** (no ⌘N on the + buttons): the iPhone shows no shortcut
   list, and a pushed screen under another (Services under Add-ons) would register a second ⌘N. Full Keyboard Access
   reaches every control by Tab already.
8. **Voice Control aliases are generic verbs** ("Add", "More") added after the full name, never instead of it (the
   first input label is the one "Show names" draws). Clients, Calendar, Home, Inbox, Alerts and Quick access icon
   buttons are left to AX-V (their label lines are AX-V's this round): the Calendar "New appointment" +, the profile ⋯
   and the guest remove in New appointment are the next candidates.

## Found, not fixed (for the coordinator)

- **The privacy cover may not cover an open sheet in the app switcher**: `PrivacyCover` is drawn in RootView's ZStack,
  and a sheet is presented by UIKit above the root view, so the snapshot of a backgrounded app with a record sheet open
  could show it. Not verified on a device. `LockCoverPresenter` is the mechanism that would fix it (a cover window
  shown on `.inactive` without taking key status); not done here because it changes every inactive moment (Face ID
  sheet, Control Center). Suggest a SEC row and a device check.

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-axm.json, English drafted, 12 localizations hand-written, needs_review):

- `reorder.moveUp` "Move up", `reorder.moveDown` "Move down", `reorder.moveToTop` "Move to top": long-press menu items
  and VoiceOver / Switch Control / Voice Control actions on a reorderable row.
- `voiceControl.add` "Add", `voiceControl.more` "More": Voice Control input labels only (never on screen), after the
  control's full name. Translator: these are what a person says to Voice Control, one common word per language.

Changed: none. Removed: none. Reused: `common.remove` (Suggested answers' Remove, the guest remove alias),
`tags.editor.delete` (Tags' Delete in the row menu).

## Files touched outside the slice's usual screens (one line each)

- DesignSystem: `Accessibility/ReorderStep`, `ReorderMenuItems`, `ReorderActions` (new), `Tokens/Icon` (moveUp,
  moveDown, moveToTop), `Components/SheetHeader` (Escape).
- Screens/Main: `RootView` (keepsAppUnderLock, lockedOverApp), `Support/RootGate` (two rules),
  `Support/LockCoverPresenter` (new).
- Managers/Lock/UITestBiometrics (`cancelSecond`, DEBUG), SupportFiles/LaunchOptions (doc comment only).
- The 50-odd sheets with a toolbar Cancel / Close: one `.keyboardShortcut` line each (also in Calendar, Inbox and
  Clients sheets: a toolbar line, not AX-V's label or rotor code).
- scripts/check-accessibility.sh, scripts/accessibility-baseline.txt (the 15 AX-M lines deleted).

## Tests

- `scripts/test.sh fast` on 7df63030 (after the merge of flow-completeness 358a3568, T7b): **3412 passed, 0 failed**,
  no warning reported; `check-accessibility.sh` and its self-test, `check-strings.sh --final` (3282 keys),
  `check-localization-sources`, `check-privacy` and SwiftLint over every changed file clean.
- One batched UI run, `scripts/test.sh only BelloHubUITests/OnboardingUITests BelloHubUITests/LockUITests
  BelloHubUITests/ServicesUITests` on e88dceb1: **18 passed, 0 failed** (build/results/test-Full-20261127-042138.xcresult),
  with the new `LockUITests.testTheLockKeepsAnOpenSheetAndWhatSheTyped` (23 s) and
  `ServicesUITests.testMovingAServiceWithTheLongPressMenuKeepsTheOrder` (147 s: XCUITest waited its 60 s for "app
  animations complete" after the long press and again after Move down; the simulator's context-menu animation never
  reports idle. Worth a look if the suite time matters; the calendar's long-press helper probably meets the same).
- Final merge of flow-completeness 2b0c3b5f (one UI test file, ClientArchiveToastUITests; its 121-character comment
  line shortened). The accessibility gate then caught `LockCoverPresenter`'s `.onMoveToWindow` as a drag reorder (the
  first fast run's gates ran before that file existed, its build waited 28 minutes for the Mac lock): renamed
  `windowDidAttach`. `scripts/test.sh fast` on that head: **3412 passed, 0 failed**, every gate green.
- Not run here (the coordinator's wave-end runs): the audit suites (the removed F2-04, F2-09, F2-10 entries are proven
  there: OnboardingAudit, the sign-in audit at AX5), ClientsUITests, smoke, full, check-warnings.

## Left

- Device pass items for H23: Full Keyboard Access (Return in a multi-line field, Escape in every sheet), Voice Control
  "Show names" on the reorder menus in en and pt-BR, the lock over a sheet with VoiceOver on.
