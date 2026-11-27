# w5-ts2 (wave 5, R3): toast T2, daily work

Branch flow/w5-ts2, from flow-completeness (90e81a5f). Scope: TS-02 (docs/plans/toasts.md section 2.1 rows W01 to
W64, section 5 T2, and the section 4.3 rows W07, W10, W62). Owned: Screens/Calendar, Screens/Appointments,
Screens/Treatment, Screens/Records (not Records/Incident), Screens/Shared/Agenda/ToClose (W33, named in the plan's T2
files). There is no Screens/Waitlist.

## Done

| Rows | What |
|---|---|
| W02 | Calendar: a tapped blocked band that is gone raises a problem toast |
| W03 | Block time edit: `TimeBlockService.block(_:replacing:)` writes the new block, removes the old one, takes the new one back if that fails; only when both stay does it say so ("The new time is blocked, but the old block is still there"); "Nothing was changed" is now always true |
| W05, W29 | Block time "tell" and Running late: "Opened" only when WhatsApp or Messages opened (the share card was a false success); announce "Chat opened"; a client gone since gives a problem toast |
| W07 | New appointment's "Appointment booked" step: an amber line when the booking page does not hold the visit (waiting offline, or refused) |
| W08, W32 | Booking confirmation and Message client: announce "Chat opened"; no client / no text gives a problem toast |
| W10 | New appointment: Cancel asks "Discard your changes?" when she chose something since the form was ready (`discardChangesDialog`, no swipe-away) |
| W13, W15, W16, W17, W18 | Appointment: announces (Marked completed with a record, Reopened, Marked as confirmed, Marked as sent); a link visit's cancel undone is a sent pill; an undo tapped too late is a problem pill (replaces that alert); Keep current time is a done pill |
| W19 | Appointment's Try again for a visit made by hand: working pill, then sent / waiting / problem with Try again (`ClientLinkService.retryManualBookingAndWait`, from the queue's outcome) |
| W21 | Edit appointment: "Saved" on return; "Saved · the client gets an email" when a new service on a link visit reaches the booking site |
| W22, W33 | Before you start (on return) and Visits to close: "Visit completed" with Undo (`CompletionUndo`, `AppointmentService.reopen`) |
| W26, W27, W28 | No-show history: announce Forgiven and Count starts again; closed vault and no phone give problem pills |
| W30, W31 | Treatment plan: announce saved / finished / stopped / resumed; a closed vault gives a problem pill |
| W38, W39 | Visit form close: "Draft kept" / "Draft deleted" on return |
| W41, W42 | Camera and library photo: announce |
| W44 | Photo "Who can see it" on the form: done pill |
| W45 | Delete photo: "Photo deleted" with Undo |
| W46 | Save to reuse: "Saved for next time"; unreachable options give a problem pill |
| W47 | Plan link after a save: problem pill with Try again (was `try?`) |
| W48, W49 | Saved step: announce Marked completed and Reminder set for tomorrow |
| W51, W52, W53 | Visit details: Visit day changed (return) / problem in the sheet; Linked to the appointment; Correction added (return) / problem, also in Record history |
| W55, W56, W57 | Photo viewer and record history: announce Photo updated; problem pills for a closed vault and an unreadable photo |
| W62 | Export record: unreadable health questions stop the export with Try again ("nothing was exported"), only when the export has health forms |
| W63 | Organize photos: "Photo moved to the visit"; closed vault gives a problem pill |
| hosts | `agendaSheet` and `recordSheet` contents, the treatment flow cover, the photo viewer cover, Visit details' day and correction sheets, Record history's correction sheet: `.toastHost(inPresentation: true)` |
| none | W01, W04, W06, W09, W11, W12, W14, W20, W23-W25, W34-W37, W40, W43, W50, W54, W64: navigation, result steps or in-place, as the plan says |

## Left

- W58 to W61 (Records/Incident: Log a reaction, follow-up switch, save edit): not mine by scope; their owner takes them.
- Copywriter and translator passes on the keys below (round end, coordinator).
- W21's "waiting" variant (offline): the app has no per-action connectivity signal for an edit; T4 is changing the
  queue's per-action outcomes. The SyncNoticeBanner on Calendar says it meanwhile.
- W32's `try? markReminderSent` after the chat opened stays silent (the chat did open; only the "reminder opened"
  mark can be lost).
- A unit test for W03's double failure needs a repository whose delete fails once; not written (the path is three
  lines in `TimeBlockService+Replace`).

## Decisions (small, reversible; D66 rule)

1. View models take `toasts: ToastService = ToastService()` in `init` (the real type as the default, CLAUDE.md); the
   outer view passes the environment's one. A disconnected default only drops toasts, never crashes. Tests pass a
   `ToastProbe` (BelloHubTests/Fakes: real service, hand-moved time, recording announcer).
2. W45 Undo saves the same photo again instead of a deferred purge: the processed photo (no metadata) is still in
   memory, so the restore is exact, and the vault never keeps a photo she was told is deleted if the app stops before
   the toast leaves. Undo also re-creates the draft when the photo was the only thing in it.
3. "Chat opened" (one key) for every chat that opened, WhatsApp or Messages, instead of the plan's "WhatsApp is open":
   the screens already say which app in place; VoiceOver hears the fact.
4. Appointment keeps its alert for a failed action ("Not saved"); only the too-late undo became a toast, as the plan's
   row says. The old key `appointment.error.undoTooLate` is no longer used by code (it stays in w3-work.json for the
   coordinator's `--prune`).
5. W52 "Linked to the appointment" uses `show`, not `showOnReturn`: it comes from a dialog, and Visit details can sit
   inside the treatment flow cover, where on-return would wait for the cover.
6. W46: a failed save of a reused answer keeps its existing in-form notice (it names the answer); only the silent
   guard became a toast.
7. The waiting line on New appointment and the W19 waiting pill use amber (`InlineNotice.warning`, `waiting` kind).
8. To stay under SwiftLint's body lengths: Block time's "tell" moved to `BlockTimeViewModel+Tell.swift`, New
   appointment's client list to `+Clients.swift`, the treatment flow's `FieldNames` to `+FieldNames.swift`.

## Touched outside my folders (one line each)

- Screens/Shared/Agenda/AgendaDestinations.swift: the agenda sheet host.
- Screens/Shared/Agenda/Support/AgendaToast.swift, CompletionUndo.swift: new (Calendar, Appointments, Visits to close).
- Screens/Shared/Treatment/RecordDestinations.swift: the record sheet and treatment cover hosts.
- Screens/Home/Support/HomePreviewHost.swift: `ToastService` in the preview environment.
- Managers/Messaging/ClientLinkService+ManualRetry.swift, Managers/Agenda/TimeBlockService+Replace.swift: new.

## Tests

- Unit (Swift Testing): AppointmentViewModelTests (W15 too late, link cancel undone, W18), EditAppointmentViewModelTests
  (W21 done and sent), BeforeYouStartViewModelTests and VisitsToCloseViewModelTests (W22, W33 Undo reopens),
  RunningLateViewModelTests and BlockTimeViewModelTests (W05, W29 opened only on a chat; missing client),
  NoShowHistoryViewModelTests (W26, W28), SessionPlanViewModelTests (W30, W31), TreatmentFlowToastTests (W44, W45
  Undo, Undo re-creates the draft), ExportRecordViewModelTests (W62 stops; no health form exports).
- UI: AppointmentUITests.testEditABookedVisitAndWriteHerPrivateNote (Saved toast), TreatmentFlowUITests
  .testClosingKeepsTheDraftForLater (Draft kept) and .testADeletedPhotoComesBackWithUndo (W45).
- Runs (2026-11-27): `scripts/test.sh fast` 3254 passed, 0 failed; `scripts/test.sh only AppointmentUITests
  TreatmentFlowUITests` 17 passed, 0 failed. Two earlier UI runs (01:00 to 01:25) failed every test on the Locked
  screen, as w5-ts3's run did at the same time: the shared simulator, not the code; CalendarUITests was in the first
  of those runs and was not run again.
- SwiftLint: zero warnings on every changed file (and on Screens/Help, whose three line-length warnings came with the
  flow-completeness merge and are fixed here).

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-ts2.json, English drafted, 12 localizations hand-written, needs_review):
- toast.calendar.blockGone
- toast.visit.markedCompleted, .completed, .reopened, .reopenedSent, .undoTooLate, .changeFailed, .markedConfirmed,
  .markedSent, .keptTime, .saved, .savedSent, .chatOpened, .chatFailed, .pageAdding, .pageAdded, .pageWaiting,
  .pageFailed
- toast.noShow.forgiven, .countReset, .countResetFailed, .needsPhone
- toast.plan.saved, .saveFailed, .finished, .stopped, .resumed
- toast.visitForm.draftKept, .draftDeleted, .photoSaved, .photoAdded, .photoDeleted, .photoBack, .photoFailed,
  .reuseSaved, .reuseFailed, .planLinkFailed, .reminderTomorrow
- toast.photo.updated, .changeFailed, .unreadable
- toast.visitDetail.dayChanged, .dayFailed, .linked
- toast.record.correctionAdded, .correctionFailed
- toast.organize.photoMoved, .photoMoveFailed
- newAppointment.booked.pageWaiting, newAppointment.booked.pageFailed (W07 line)
- blockTime.error.oldKept (W03)
- exportRecord.error.healthQuestions (W62)

Changed: none. Removed from code: appointment.error.undoTooLate (still authored in w3-work.json).
Open points for the translator: de uses "gesperrt" for a blocked time, as blockList.title; "Visit completed" is
"Atendimento concluído" in pt (the app's word for a visit), while toast.visit.markedCompleted follows the button
("Concluir" → "Concluído").
