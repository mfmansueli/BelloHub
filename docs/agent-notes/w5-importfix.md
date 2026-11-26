# Agent notes: w5-importfix (owner bug 2026-11-26: importing phone contacts into Clients does not work)

Branch `flow/w5-importfix` from `flow-completeness` (bee252b1).

## Root cause

`CNContactPickerViewController` was shown as the *content* of a SwiftUI `.sheet` (`ContactPickerSheet`, a
`UIViewControllerRepresentable` returning the picker). The picker dismisses itself when she taps Done (or Cancel).
Embedded in a hosting controller it is not the presented controller, so its dismissal went to the controller below and
closed **the whole import sheet**: she ticked her contacts, tapped Done and was back where she started, with nothing
imported and no message. Reproduced on the simulator with the real picker (screenshots in the first exploratory run):
after Done the Ready screen showed again.

Nothing else on the checklist was the cause: the picker needs no Contacts permission (runs out of process, the
"Private Access to Contacts" banner says so), so not-determined / denied / limited / full make no difference;
`NSContactsUsageDescription` is set in `Config/App.xcconfig`; `ContactCandidateMapper` reads every key behind
`isKeyAvailable`; the registration gate only runs after the choice step. The UI tests never caught it because
`-uiContacts four` (FixtureContactsImporter) never shows the picker.

## Fix

- `Managers/Import/ContactPickerHost.swift` (replaces `ContactPickerSheet.swift`): an empty, hidden
  `UIViewController` sits behind the import (`.contactPicker(for:)` now uses `.background`) and presents the picker
  with `present(_:animated:)`, so the picker's own dismissal closes only the picker. The coordinator answers exactly
  once for Done, Cancel or a swipe (`presentationControllerDidDismiss`), and logs counts only (os.Logger, category
  `import`: "Contact picker shown", "returned N contacts", "cancelled", "swiped away"; never names or numbers).
- `Managers/Import/ContactPickerPresentation.swift`: the pure rule (present / dismiss / none) the host follows.
- `SystemContactsImporter.finishPicking` ignores a second answer.

## Tests

- Unit: `ContactPickerPresentationTests` (4), `SystemContactsImporterTests` (4: chosen contacts arrive, cancel then
  pick again, second answer ignored, second request while open).
- UI: `ContactsImportUITests` through the **real** picker. Simulator: cancel keeps the import and the picker opens
  again; tick 2 sample contacts, Done, the choice step lists 2, import, result says 2. Device
  (`scripts/test.sh device "Mansuelli iPhone 15 Pro" BelloHubUITests/ContactsImportUITests`): signed-in workspace,
  Clients, Import, Phone contacts, cancel, open again, tick 1, Done, choice step shows, then Back and Cancel (nothing
  saved). Screenshots that would show her contacts are kept only on failure; notes record counts only.
- `scripts/test.sh device <iPhone> [test ids...]` now runs the given ids instead of DeviceCheckUITests.

## Status

- [x] Root cause found and reproduced on the simulator
- [x] Fix + unit tests + UI test (simulator)
- [ ] Device run (in progress)
- [ ] fast, merge flow-completeness, install on the iPhone

## Decisions

- Keep the system picker (no Contacts permission, no ContactAccessPicker): it is the most private option and needs
  no permission state handling; only "restricted" (Screen Time / MDM) is explained, as before.

## Keys for the copywriter

None: no visible string added, changed or removed.
