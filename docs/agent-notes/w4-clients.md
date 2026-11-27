# w4-clients: clients and records in the app (wave 4, 2026-11-26)

Branch `flow/w4-clients` (worktree `.claude/worktrees/w4-clients`), from flow-completeness. Stopped at the usage limit
on 2026-11-26 ~01:00 with one unbuilt WIP commit; resumed the same night: the WIP was built, its lint warnings fixed,
split into one commit per item (by file; files that serve several items went to the item they mostly serve), and
flow-completeness merged in twice (wave 3, language passes, journeys audit; then w4-work and w4-settings).

## What was done

| Item | Commit | Tests |
|---|---|---|
| CLI-04 Open existing client from another tab opens her | 09bbc339 | build + fast |
| CLI-16 Clients Try again restarts the vault watch | 8087b878 | ClientsViewModelTests (retry) |
| CLI-11 Archive never a silent no-op; CLI-13 a plan bought on the paywall continues the save | 0b3c3a16 | ClientFormViewModelTests, ClientEditViewModelTests |
| CLI-12 Delete data names the appointments to come and what happens to them | 700eb84f | ClientDeletionNoticeTests |
| CLI-09 + WORK-11 photo viewer (record Photos, Visit details) | cf18835d | PhotoViewerTests, TreatmentFlowUITests.testAVisitPhotoOpensInTheViewer |
| CLI-15 Scan paper (VisionKit), Close asks first | 9eb4d628 | ConsentRecordViewModelTests, HealthUITests.testScanThePaperAndCloseAsksFirst |
| D70 reaction note editable 24 h + JOURNEY-14 Follow up moves the reminder | 782b9ed8, cf7d41d4 (crash fix) | IncidentEditTests, RecordUITests.testIncidentFromTheProfileIsSaved (extended) |
| CLI-17 knowledge entries editable | 8529f6f1 | ClientKnowledgeViewModelTests, KnowledgeListRulesTests |
| CLI-21 quick replies on the general message, Message without a phone (its come-back wording gave way to the reviewed w4-settings one at the merge) | 52be3f6b | ClientMessageComposerTests, ClientMessageViewModelTests, BuiltInQuickReplyTests |
| CLI-19 New client in the client picker | e81613b9 | build + fast (UI covered by hand only, see Left) |
| CLI-08 health form row opens its answers | 841d513a | ClientHealthViewModelTests |
| CLI-24 row swipe / long-press: Book, Message, Call | 17e705ff | ClientsViewModelTests, ClientsUITests.testSaveAndBookOpensNewAppointmentForTheNewClient |
| CLI-07 shortcuts act, CLI-18 Save and book / booking link, CLI-20 next step | f3ac4c15 | ClientRecordNextStepTests, ClientsUITests.testSaveAndBookOpensNewAppointmentForTheNewClient |
| Strings (all items, 14 localizations), CLI-25 rest | dd5f89b6 | check-strings --final |
| CLI-06 | stale: done in b509ce8f (D62-3) | — |
| Docs: rows, DESIGN.md, these notes | see git log | — |

Test runs (after the second flow-completeness merge): fast green (2905 passed). UI only: ClientsUITests,
HealthUITests, RecordUITests, ClientRecordUITests, ClientDataDeletionUITests,
TreatmentFlowUITests/testAVisitPhotoOpensInTheViewer: all green; ClientsAuditUITests default and largest size green after
the fixes below.

Fixed while testing: a crash on Save / Cancel of a reaction-note edit (`Binding($viewModel.editDraft)` force-unwrap,
cf7d41d4); the History test scrolls to its row under the next-step buttons; the scan button is brought into view; the
audit's one-line exemption now matches the confirmation fields (D62-2, case-insensitive) and the record Details
values (identifier `clientRecord.info.value`); the History fill-in chip keeps its width and stacks at accessibility
sizes.
A third flow-completeness merge (strings prune 23b9f0c9, D72) came in after that run: fast green again (2905), no
warnings.
A fourth merge (w4-plans, w4-home; 85f1b943) kept both sides: the record's next-step buttons (CLI-20) above w4-plans'
`ClientPlansSection` (its cards replace the CLI-07 single-card link), `ClientsRoute.health(formID:)` beside
`.sessionPlan(planID:)`, `todayAppointment` beside `plans` in the snapshot, both DESIGN.md wave-4 paragraphs. Build
clean (no warnings, SwiftLint), strings check --final passed, fast green (3005), UI ClientsUITests, ClientRecordUITests,
RecordUITests, TreatmentPlanUITests, ClientsAuditUITests green (20).

## Decisions (small, reversible, taken by reason)

- CLI-20: the record's primary follows the day: Register visit on her visit day (booked, under way or just done);
  with a visit ahead, "Message about next visit" (the visit's quick replies: confirm, directions, a change); otherwise
  "Book next visit". Register visit always stays one tap away (walk-ins, old visits written now).
- CLI-18: "Save and book" only from the Clients tab; from New appointment the save already returns to the booking.
  "Send my booking link" only on a never-seen, not archived client with a booking link.
- CLI-24: archived rows get no swipe actions (out of the daily lists on purpose). Call only when the number dials.
- CLI-21: Message is always on the record; with no phone the sheet says so and shares the text another way.
- CLI-09: Share only for a photo already marked shared or portfolio and only with a photo consent in force (D2);
  the share sheet excludes Save to Photos; the file has a neutral name (the kind only) and is deleted when the sheet
  closes. Re-classification is the "Who can see it" menu, consent-gated like the visit form.
- CLI-15: one scanned page is kept as a photo, several as one PDF made in memory; nothing goes to the camera roll.
  The simulator has no document camera: `-uiCamera scripted` (DEBUG) answers with two generated pages.
- D70: the edit covers severity, what happened, where and what she did; the visit and Follow up are not part of it
  (Follow up stays editable after the lock, as decided in w3-work). After the lock the vault still refuses the save
  and the screen says the note is kept as written.
- JOURNEY-14: the reminder is one per client, so Follow up off cancels it only when no other note of hers still asks
  for a follow-up; on sets it for tomorrow 10:00 when notifications are allowed.
- JOURNEY-20 come-back reply: w4-settings rewrote the same text (copywriter-reviewed) and owns `.v1`; at the merge its wording was kept and both keys left w4-clients.json.
- CLI-12: future visits are deleted with her data without telling her (server side unchanged, CROSS-SYSTEM-11); the
  confirmation says so and points to cancelling them first.

## Shared files touched (kept small)

- `Managers/Notifications/NotificationService.swift`: `cancelCheckIn(clientID:)` (JOURNEY-14).
- `DesignSystem/Components/DataImage.swift` (`contentMode`), `DesignSystem/Tokens/Icon.swift` (`.scan`).
- `Screens/Records/Components/ActivityShareSheet.swift` (`excluded`), `RecordPhotoImage.swift` (`fit`).
- `Screens/Shared/ClientRecord/ClientPickerSheet.swift`, `ClientRecordScreen.swift`, `Screens/Shared/ClientMessage/*`.
- New `Managers/Documents/` (DocumentScanning + VisionKit and scripted implementations, PDF combiner).
- `scripts/check-strings.py`: `clientMessage.bookingLink` is client-facing (polite address).
- Batch files: keys whose English changed (CLI-25, D70) moved from client-record.json,
  health-folder.json, s4-clients-ui.json, s5-booking.json, s7-record.json into w4-clients.json.

## Keys for the copywriter (Config/Locale/strings/w4-clients.json)

Added: clientEdit.deleteData.upcoming, clientForm.error.fixFields, clientForm.saveAndBook, clientMessage.bookingLink,
clientMessage.draft.label, clientMessage.replies.title, clientProfile.chip.editHint,
clientRecord.documents.healthForm.openHint, clientRecord.info.next.openHint, clientRecord.next.book,
clientRecord.next.message, clientRecord.next.sendLink, clientRecord.photos.openHint, clients.empty.shareLink,
clients.row.book, clients.winBack.hint, consent.delete.confirm.form, consent.delete.form, consent.document.scan,
consent.save.form, health.answers.pick, health.answers.undated, incidentDetail.edit.locked,
incidentDetail.editableUntil, incidentDetail.locked, photoViewer.error.load, photoViewer.error.share,
photoViewer.position, photoViewer.share, photoViewer.share.needsVisibility, photoViewer.zoom.

Changed: incident.lockNote (D70), health.section.answers, clientProfile.knowledge.title, clientKnowledge.title
("What you remember"), exportRecord.back ("Done"), visitDetail.complete ("Complete or correct"),
clientForm.note.prompt, clientForm.error.save, clientKnowledge.error.save.

Removed: none.

## Left

- JOURNEY-14 rest: the check-in reminder's tap opens the client's profile, not the note
  (`NotificationRoute.swift` `.checkInReminder`), and open follow-ups are not listed in To reach out. Both live in
  notification routing and Home (w4-home), so they are left for that slice.
- JOURNEY-20: nothing left for clients (the come-back reply was done by w4-settings, the no-show note by w4-work).
- CLI-19 has no UI test of its own (the picker is reached from Home's Register visit).
- Copywriter review of the keys above.

## Open questions (money, legal, accounts)

- None.
