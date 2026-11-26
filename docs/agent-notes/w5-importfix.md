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
- [x] Merged flow-completeness (af1b34c2) into the branch (conflict in docs/flows/clients.md CLI-25: kept theirs, added
  CLI-26); `fast` on the merged head: 3037 passed
- [x] Fixed build (merged head) installed and launched on "Mansuelli iPhone 15 Pro" with scripts/run-device.sh
- [ ] Device UI run of `ContactsImportUITests`: blocked twice with "Timed out while enabling automation mode" (the
  runner cannot turn on UI automation on that iPhone; needs Settings > Developer > Enable UI Automation and the
  passcode when the iPhone asks). Owner steps in the final report.

## Decisions

- Keep the system picker (no Contacts permission, no ContactAccessPicker): it is the most private option and needs
  no permission state handling; only "restricted" (Screen Time / MDM) is explained, as before.

## Keys for the copywriter

None: no visible string added, changed or removed.
