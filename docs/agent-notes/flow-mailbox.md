# Agent notes: flow/mailbox (what clients send reaches its purpose; after a visit the next step is one tap)

Worktree: .claude/worktrees/flow-mailbox, branch flow/mailbox (from flow-completeness ee84e72). App code only;
firebase/ and web/ untouched. Strings: Config/Locale/strings/flow-mailbox.json (merge with
`python3 scripts/merge-strings.py`; `--prune` was run once because two keys left s8-inbox-unopened.json).

## Items 1-3 · HOME-INBOX-02/16, CROSS-SYSTEM-05/06, CLIENTS-HEALTH-03/04/09 (done)
- One rule names the client of a sealed item: `Models/Inbox/MailboxClientMatcher` (visit of the booking -> booking
  phone -> phone the client typed, exact or unique ending of >= 8 digits -> for an old schema-1 form a unique name).
  `MailboxClientResolver` (Managers/Mailbox) feeds it from the vault and the booking snapshot. The old inline intake
  matcher in MailboxService is gone (same behaviour, plus the visit is checked first).
- `MailboxMessage.match` (memory only, like the message). Messages without a match are matched again on every sync;
  `MailboxService.assign(messageID:to:)` when she picks the client herself.
- Alerts "From your clients" (`MailboxAlerts` now has `Who`, `Imported`, `.unmatched(id:isForm:)`):
  - check-in card: "Name · Service, day", feeling, her note, photo. Reaction/irritation: Log a reaction
    (RecordSheet.incident with the visit), Book a check visit (.reactionCheck + the visit's service); always
    Message <first name> (ClientMessageRequest .general), Open record, Mark as handled. No match: Choose the client.
  - data request: Export her data (RecordSheet.exportRecord), for a deletion ClientDeleteDataRow right on the card
    (its own confirmation; after the deletion the request is marked handled), Open record, Mark as handled.
  - each imported health form is its own card "Health form from <name>" -> See her answers (new
    `AgendaRoute.clientHealth` -> ClientHealthView) and Got it, per item (`markImportSeen(id:)`).
  - unmatched health form: Choose the client -> ClientPickerSheet -> `MailboxService.attach(itemID:to:)` opens the
    envelope again and imports it into that record; Dismiss now asks first (the form is gone from the server).
- Lock-screen alert (after the merge with flow-completeness, see "Copy review"): every check-in posts the settings
  slice's generic "Check-in received" / "A client sent a check-in after a visit." (`MailboxNotification.checkIn`)
  while "Client check-ins" is on, held by quiet hours, once per item (ids kept in the mailbox
  store, last 50). Payload local=checkIn,id=<item> -> `NotificationRoute.mailboxItem` -> Alerts tab scrolled to
  the card (`AlertsFocus`, `MainNavigation.alertsFocus`; waits while the mailbox is still opening it).
- Export (CLIENTS-HEALTH-09 + owner decision D62-3): every health form with its answers (HealthAnswerSummary
  against the form's version, who filled it in, minor's name), the patch-test log, and preferences / recurring
  requests. Forms and patch tests follow the "Health history" switch (its subtitle now says so); preferences are
  always in. Existing privacy rules unchanged (important note only in a health professional's copy, internal
  notes never in the client's copy, no signed-paper document).
- Tests: MailboxClientMatcherTests, MailboxMatchingTests (visit match, reaction rings once with no name and routes,
  typed phone + assign, later match, attach, import seen one by one), MailboxAlertsTests (who, imports, focus),
  NotificationRouteTests/NotificationDestinationTests (checkIn, recordsOwed focus), RecordExportCompleteTests.
- ASSUMPTION-1: "irritated" rings too (same urgency family as reaction); good/okay never ring.
- ASSUMPTION-2: a data request is matched by phone only (never by the typed name): a wrong match would export or
  delete the wrong person.
- ASSUMPTION-3: the client's preferences/recurring requests are in every export (D62-3 "everything about her");
  her private stop reason and the professional's important note keep their current rules.

## Item 5 · RECORDS-TREATMENT-10 (done with item 1)
- `.recordsOwed` now resolves to Alerts with `AlertsFocus.recordsOwed`: the tab scrolls to "Visits to close" /
  "Records to complete" (anchor before those sections).

## Item 4 · RECORDS-TREATMENT-03 + BS-06 (done)
- New word `{aftercare}` (QuickReplyVariable): the service's standard aftercare text (`Service.aftercareTemplate`),
  never the record's own aftercare field; on lines of its own, removed with its line when empty
  (`QuickReplyRenderer.without(_:in:)`). In the visit message it falls back to general advice
  (`clientText.aftercareGeneral`, the old built-in's advice) so the line is never empty there.
- Built-in Aftercare reply rewritten: "Hi {name}! After your {service}:\n{aftercare}\nIf anything feels off, message
  me. In a day or two, tell me how you feel in one tap:\n{link}". Old wording kept as
  `quickReplies.default.aftercare.text.v1` in `previousTexts`, so QuickReplyUpgrade updates replies she never edited.
- `{link}` for Aftercare / Check-in: `<client's own link>/checkin` when `ClientLinkService` gives the manage link
  (`ClientLinkPlan.messageLink`, once the visit has ended), else the booking page as before.
- `AgendaSheet.message(appointmentID:suggested:)` (default nil); `MessageClientViewModel(suggested:)` picks that reply
  first and loads the service's aftercare text. Saved step card "Send aftercare" (`SavedFollowUpCards`) for a visit
  that has an appointment.

## Item 6 · RECORDS-TREATMENT-14 (done)
- Saved step, when the result is Reaction or the reaction field is filled: "You noted a reaction at this visit." +
  Log a reaction (RecordSheet.incident with the visit and record; `TreatmentFlowHost` now presents record sheets),
  Book a check visit (`.reactionCheck`, same service), Remind me tomorrow (only with notifications allowed).
- Reminder: `CheckInReminder` (client id + time, tomorrow 10:00 business zone, one per client) in
  `DefaultsKey.checkInReminders` (also in clearedOnAccountDeletion; cleared by `NotificationService.removeAll`),
  planned by `NotificationPlanner` as `LocalNotificationKind.checkInReminder` (quiet hours hold it; no switch, she
  asked for it), generic text "Time to check in" / "You asked to see how a client is after her visit.", tap ->
  `.client(id)` (her record).
- ASSUMPTION-4: the reminder is not tied to a notification-settings switch (she pressed it herself).
- ASSUMPTION-5: the store is device-wide, not per user id (cleared on sign-out and account deletion instead).

## Tests run
- `scripts/test.sh fast`: 2683 passed, 0 failed (after merging flow-completeness at e8d918e). One earlier fast run had
  74 timeouts while the Mac's load average was ~500 (other worktrees); the rerun with --no-build passed clean.
- `scripts/test.sh only` MailboxFlowUITests (5 new), MailboxAlertsUITests, NotificationTapUITests: 7/7 passed;
  after the merge MailboxFlowUITests + MailboxAlertsUITests + NotificationTapUITests 8/8 passed again;
  TreatmentFlowUITests 5/5 (incl. new testAReactionOffersItsNextSteps). The four older TreatmentFlowUITests first
  failed in `dismissKeyboard`: the simulator kept the software keyboard below the screen (return key not hittable);
  the helper now skips a return key it cannot tap.
- `scripts/check-strings.sh --final`: passed (neutral Arabic, siz in Turkish fixed by rewriting).
- check-warnings / full / ui not run, per the owner's test cadence (2026-11-25).

## Copywriter review
- All keys in Config/Locale/strings/flow-mailbox.json; changed values: `exportRecord.health.detail` (s7-record.json),
  `quickReplies.default.aftercare.text` (s5-booking.json, new wording with {aftercare} and {link}).

## For the coordinator (server / web, not done here)
- Check-in link after the visit: `mintManageLink` refuses bookings that ended or are not active, so after the visit
  the aftercare message falls back to the booking page instead of `/m/<token>/checkin`. Needed: allow minting
  (contract `{bookingId}`) for a completed/ended booking during a check-in window (e.g. 7 days after endsAt).
  Manual visits (registerManualBooking) have the same need.
- `getFormContext` does not return `checkIn.available`, which web CheckInPage expects: add it.
- docs/06 §8 says messages never carry aftercare details; the aftercare message carries only the service's standard
  aftercare text (business text, the same for every client of that service), never the record. Needs the owner's OK
  or a docs/06 §8 wording update.

## Copy review (bellohub-copywriter, 2026-11-25)
- Merged flow-completeness. Conflicts resolved: the check-in alert now follows the settings slice (switch "Client
  check-ins", quiet hours, `LocalAlert`) and keeps this slice's routing (tap -> its card, `.mailboxItem(id)`).
  `MailboxAnnouncement` and its three keys (`push.mailbox.checkin.*`, "A client reports a reaction...") are gone:
  the lock screen names the event only, never what the client answered, so a reaction rings with the same words as
  any check-in (ASSUMPTION-1 replaced: good and okay ring too while the switch is on, as the switch's subtitle says).
- One link rule: `AppointmentMessageComposer.link` removed; `ClientLinkPlan.messageLink` sends Aftercare and Check-in
  to `/checkin` once the visit has ended (the aftercare text asks the client to tell how they feel).
- Language lead's pending rows applied for s7-record.json (170) and s8-inbox-unopened.json (14); LANG_PENDING is empty.
  The 8 rows for alerts.mailbox.imported.message / request.message had no key any more (removed by this slice);
  their successors in flow-mailbox.json were rewritten to LANG-01/02.
- flow-mailbox.json rewritten to LANG-01 (no she/her in en, no feminine client in pt/es/fr/ar) and LANG-02 (client
  record = ficha / Akte / müşteri dosyası / berkas klien; health form = ficha de saúde / ficha de salud / scheda
  sanitaria / fiche santé / Gesundheitsfragebogen). Dismissing an unmatched form now says Delete (it is deleted for
  good). The Saved step names the source: "Send this service's aftercare and a check-in link."
