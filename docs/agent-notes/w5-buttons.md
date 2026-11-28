# w5-buttons: one native iOS 26 button hierarchy (BTN-1, D107)

Branch `flow/w5-buttons` (from `layout-tweaks`), 2026-11-28. Owner approved the catalog comparison; the comparison
section is removed.

## What was built

- `BelloHub/DesignSystem/Styles/BelloButtonStyle.swift` is now a `PrimitiveButtonStyle` wrapping the system's
  `.glassProminent` / `.glass` styles, the single owner of the hierarchy. Helpers kept (`.belloPrimary`,
  `.belloSecondary`, `.belloTertiary`, `.belloOnHero`, `.belloDestructive`, `.belloChip`), new `.belloLink` (compact
  text level) and `.belloDestructiveConfirm` (red prominent, final confirmation only). Nested files: `+Chip` (old
  chip look kept), `+Text` (tertiary/link), `+Solid` (Reduce Transparency fallback). `View+ButtonLoading.swift`:
  `.buttonLoading(_:)`.
- Tokens: `Palette.destructiveFill` / `onDestructive` (white on deepened red, 5.2:1 and up; 8:1 and up with Increase
  Contrast). Primary label stays `onAction`: white on the brand orange is 3.9:1.
- Glove size: the system's extra-large glass measures 52.3 pt; the label adds 2 pt each side under
  `.controlSize(.large)` to reach 56 pt.
- `AccessibilityOverrides.reduceTransparency` + `-uiReduceTransparency` hook; `EnvironmentValues.reducesTransparency`.
- `SectionHeader` action is `.belloLink`; `SheetHeader` close is round system glass; `EmptyState` takes an action
  level (`emptyStateActionStyle`), and `ScreenStateView`'s Try again is secondary.
- `View+ButtonShape.swift` (`plainLinkTarget`, `buttonShapeOutline`) removed: no caller left.
- Toolbars: ~60 Cancel/Close/Done/Save text buttons became `Button(role: .cancel/.close/.confirm)` (system ✕ / ✓);
  identifiers and keyboard shortcuts unchanged. Legal notice's Close moved to the cancellation slot.
- 106 files in 31 Screens folders: hand-built links to `.belloLink`, hand-made spinners to `.buttonLoading`,
  destructive first steps / final confirmations, destructive roles in dialogs.
- Tests: `BelloButtonStyleTests` (44 / 56 pt targets with and without Reduce Transparency, AX5 wrapping, chips),
  `ButtonContrastTests` (every label on what is behind it, four appearances, 7:1 with Increase Contrast), a new pair in
  `PaletteContrastTests`. Fast: 3484 passed.
- `NavigationTitleFitTests` lists updated to the layout-tweaks title modes (the strings check stopped the Fast run).

## One-primary demotions

- Home: "New appointment" primary (was secondary); `HomePageOfflineCard` button primary to secondary; Try again of
  the failed state secondary.
- Share your link: Save address / Go online / Share are primary one at a time, by state.

## Open for the owner

- Destructive actions without a confirmation (Undo toast instead): day off and break delete, treatment photo delete;
  no confirmation at all: waitlist "Remove", the Alerts "could not be opened" mailbox item. No strings were invented.
- Actions drawn as chips (Compare photos, Add photo, Report incident, Fill record, waitlist Offer / Choose time / Send,
  calendar day add, new tag, review "Save edit"): left as chips; one app-wide call.
- Hand-built controls kept on purpose: client hero round quick actions, appointment quick tiles, Home hero "running
  late" link, `ErrorNotice` amber action and the no-show count link (their colors are measured on their own notices),
  the hours-sheet red "remove" link, the custom back chevrons of SignIn and onboarding.
- No-show confirm stays primary (excusable, undoable); "Reset count" has no destructive role.
- Check on device: `AppointmentActionsSection` mixes links with full-width red destructive capsules in one flow.
