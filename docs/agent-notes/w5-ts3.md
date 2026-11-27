# w5-ts3 (wave 5, R3): toast T3, clients, follow-ups, health, products

Branch flow/w5-ts3, from flow-completeness (90e81a5f). Scope: TS-03 (docs/plans/toasts.md 2.4 rows C01 to C45, 5 T3),
the 4.3 rows C12 and C40, and the C loads that swallow errors (C02, C03, C19, C33, C34). Owned: Screens/Clients,
Screens/FollowUps, Screens/Health, Screens/Products, Screens/Records/Incident (W58 to W60 done here, since this slice
owns the folder).

## Done

- Follow-ups (C27 to C33): the seal is gone from FollowUpsContentView (ConfirmationSealModifier itself stays for TS-06).
  "I sent it" toasts only after the mark is kept; a reminder failure (also a missing visit id) is a problem toast with
  Try again; Later "Set aside" and Dismiss "Removed from the list" and non-reminder "I sent it" carry Undo
  (FollowUpQueueService.restore, then a VoiceOver "Back in the list"); Mark as done says "Marked as done" or, when this
  iPhone has no closing (complete now returns Bool), "Couldn't mark it as done". The old ErrorNotice of the reminder
  save is replaced by the toast; FollowUpQueueService.refresh sets refreshFailed and the screen shows an ErrorNotice
  with Try again (C33).
- Client form (C04, C06 to C11): ClientFormFeedback (Support, pure, tested) owns the words and kinds. Edit save: Saved
  / Saved · your booking page follows / Saved · it goes out when you're online (OutboundQueue.waitsForNetwork, new
  extension) / Check the fields marked in red (also for Archive and Restore, replacing the fixFields alert when the
  service is there). Archive: Archived + Undo (saves her back, said as undone; failure "Couldn't restore this
  profile"). Restore: Restored. New client: InlineCheck removed, success haptic kept; paywall closed without a plan:
  "Not added · choose a plan to add more"; New tag failure: toast instead of the "could not load" alert. Retry online
  booking with no phone: "Add a phone number first". NewClientView has .toastHost(inPresentation: true).
- Delete data (C12): "Deleted from this iPhone" or the waiting form; the alert gets a message; the upcoming-visit read
  no longer reads a failure as "none": ClientDataDeletionService.appointments returns nil and the dialog says
  "Booked appointments couldn't be checked…".
- Merge (C14): showOnReturn "Profiles merged"; failure (also a closed vault) is a problem toast over the sheet
  (toastHost in the sheet), the alert stays only as the no-service fallback.
- Knowledge (C16, C18): Done says Saved; "save it for next time" failure is a toast (VM saveOption).
- Client message (C20): announce "WhatsApp is open…" / "Messages is open…" (the existing appointment.opened.* texts)
  with the success haptic. Picker (C23): "Added · pick from the list". Import (C26): VoiceOver "N more imported".
- Clients list (C03): detailsFailed (services, marks, plans) shows the existing "Couldn't refresh" notice.
- Health (C35 to C41): HealthToast (Support). Consent save / delete showOnReturn Saved / Deleted; the importer failure
  and an unreadable picked photo are "Couldn't add this file" (toastHost in the sheet); patch test save Saved; Close
  asks before dropping typed text (discardChangesDialog, C40); Client forms save is announced "Questions saved".
- Products (C43, C44): editor save / delete showOnReturn "Product saved" / "Product deleted"; swipe delete is announced;
  a closed vault is a problem toast.
- Incident (W58 to W60): Save with a closed vault says the inline error; detail edit "Note saved" (toastHost in the
  sheet); the follow-up switch is announced "Follow-up on/off".
- Tests: ClientFormFeedbackTests, ClientFormToastTests, FollowUpsToastTests, Support/ToastRig, and toast tests added to
  ProductsViewModelTests, ClientMergeViewModelTests, PatchTestViewModelTests, ConsentRecordViewModelTests,
  IncidentEditTests.

## In progress

- Build, fast tests, UI tests (ClientsUITests, FollowUps), DESIGN.md and docs rows.

## Left

- C02 kept as is (reason): the empty list's share button hides when the booking setup has not loaded; the setup
  service keeps hasLoaded false on a failure, so the .task retries on the next appearance, and Add and Import stay.
- C19 kept (reason): photo thumbnails load one by one; a failed one keeps its placeholder tile. An error notice per
  thumbnail would be noise; the record itself has its own error state.
- C34 kept (reason): the visit list in Health only feeds the optional "which visit" picker (documented in the VM).
- NewAppointmentContent (T2's file) builds NewClientView without the toast service: C06 and C07 toasts do not show
  from New appointment's "new client" (default nil). One argument for T2 or the coordinator: `toasts: toasts`.
- ClientDeleteDataRow also shows in Alerts' data requests (MailboxRequestCard, T4): its toast now appears there too;
  T4 should not add a second one.

## Decisions (small, reversible; D66 rule)

1. Views read the service as an optional environment value (`ToastService?`) and view models take `toasts:
   ToastService? = nil`, like `BookingSyncService?`: previews and tests without the service keep working, and the app
   always has it from RootView.
2. "Waiting" = OutboundQueue.waitingOn == .unreachable (OutboundQueue+Network.swift). No network monitor exists
   (SyncStatusService.setOffline has no caller), so the toast never claims more than the queue knows.
3. Undo of Archive saves her back with the same form and shows "Restored" with the undone feedback; a failure says
   "Couldn't restore this profile" (Restore in Archived stays the lasting path).
4. Incident follow-up announcement says "Follow-up on/off" instead of the plan's "Reminder set": the reminder only rings
   with notifications allowed, the flag is kept either way.
5. Consent processing failures keep their inline errors (they explain, e.g. the 10 MB limit); only the two silent ones
   (importer failure, unreadable picked photo) became the toast.
6. The reminder "I sent it" offers Try again (repeating the mark is safe); the other failures have no button.

## Touched outside my files (one line each)

- Managers/FollowUps/FollowUpQueueService.swift: refreshFailed, complete returns Bool.
- Managers/Clients/ClientDataDeletionService.swift: appointments returns nil on a failed read; waitsForNetwork.
- Managers/Inbox/OutboundQueue+Network.swift (new): waitsForNetwork.
- Screens/Shared/ClientRecord/ClientRecordScreen.swift, ClientPickerSheet.swift, Shared/ClientMessage/ClientMessageContentView.swift
  (toasts.md T3 lists them).
- Config/Locale/strings/routine-a.json: removed followUpQueue.error.save (no code names it now).

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-ts3.json, English drafted, 12 localizations hand-written, needs_review):
- toast.followUps.markedSent, .saveFailed, .setAside, .removed, .markedDone, .doneFailed, .undone (VoiceOver only)
- followUpQueue.error.refresh (notice)
- toast.clients.saved, .savedBookingPage, .savedWaiting, .archived, .restored, .restoreFailed, .checkFields,
  .notAdded, .tagFailed, .needsPhone, .deleted, .deletedWaiting (61 characters in English, over the 40 rule: the
  plan's words, for the copywriter to shorten), .pickFromList, .optionFailed, .merged, .mergeFailed, .moreImported
  (plural, VoiceOver only)
- clientEdit.deleteData.upcomingUnknown (dialog), clientEdit.deleteData.errorMessage (alert message)
- toast.health.saved, .deleted, .fileFailed, .questionsSaved (VoiceOver only)
- toast.products.saved, .saveFailed, .deleted, .deleteFailed
- toast.incident.saved, .followUpOn, .followUpOff (VoiceOver only)

Changed: none. Removed: followUpQueue.error.save (from routine-a.json; the catalog drops it at the next --prune).

## Commits (2026-11-26)

- f6b960d4 code, strings, unit tests; 01d6f20a UI tests, menu ids, DESIGN.md, wave-5 / plan / flow rows;
  9c002c36 Undo outlives its screen (Archive holds the form model, follow-ups hold the shared queue) and lint;
  43ed3a7b merge of flow-completeness (docs only, no conflict); 6cc6e946 previews carry `ToastService`.
- Tests: unit tests (BelloHubTests, 3265) pass at cd9174e8. The UI tests (ClientArchiveToastUITests,
  FollowUpsToastUITests, ClientsUITests) could not run: the shared simulator shows a system "Sign in to Apple Account"
  alert (left by another slice's StoreKit tests), the scene never becomes active, so the app stays on Locked and every
  test stops at "Home did not open" (seen in the screen recording; ClientsUITests, untouched setup, fails the same way).
  Run them again once that alert is dismissed.
- Left: that UI run; NewAppointmentContent (T2) still builds NewClientView without `toasts`.
