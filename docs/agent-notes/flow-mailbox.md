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
- Lock-screen alert: a check-in with feeling reaction or irritated posts "Check-in answered" / "A client reports a
  reaction (some irritation) after her visit." (`MailboxAnnouncement`), once per item (ids kept in the mailbox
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

## Tests run
- `scripts/test.sh fast` (SIM_UDID 0FBF1349-…): 2662 passed, 0 failed, after items 1-3 + 5 (commit "Mailbox: name the
  client…" + "Mailbox strings: gender-neutral German"). `check-strings.sh` passed.
- NOT yet run: `test.sh only` for MailboxAlertsUITests (ids changed: the imported-form card is now
  `alerts.mailbox.imported.<itemID>` / `.action` / `.open`; the test still uses the old `alerts.mailbox.imported`
  ids and must be updated), no new XCUITest written yet, `check-warnings.sh` not run.

## Stopped here (usage limit) - what is left
- UI test: update MailboxAlertsUITests ids; add a flow test with `-uiInbox mailbox` (seeding is ready:
  `UITestInboxFixtures.mailboxItems` seals Helena's reaction check-in, Camila's delete request and an unmatched form;
  ids `checkinItemID`/`deletionItemID`/`unmatchedItemID`). Card ids: `alerts.mailbox.<id>.logReaction`,
  `.bookCheck`, `.message`, `.openRecord`, `.chooseClient`, `.export`, `.deleteData`, `.action`.
- Item 4 (RECORDS-TREATMENT-03, Send aftercare) - not started in code. Plan: `QuickReplyVariable.aftercare`
  (service.aftercareTemplate only, never the record's aftercare; removed with its line when empty, generalize
  `QuickReplyRenderer.withoutAddress`); new built-in aftercare text with `{aftercare}` and a check-in `{link}`, old
  text as `quickReplies.default.aftercare.text.v1` in `previousTexts` (QuickReplyUpgrade); `MessageClientViewModel`
  gets `suggested: BuiltInQuickReply?`, loads the service, and for aftercare/checkIn with a manage link uses
  `<manage link>/checkin`; new `AgendaSheet.visitMessage(appointmentID:suggested:)`; SavedStepView card
  "Send aftercare".
- Item 6 (RECORDS-TREATMENT-14) - not started. Plan: Saved step card when the result is a reaction: Log a reaction,
  Book a check visit (.reactionCheck prefill), "Remind me tomorrow" (a persisted reminder store in DefaultsKey feeding
  NotificationPlanner as a new LocalNotificationKind with generic text, cleared on sign-out).
- DESIGN.md not yet updated for the new Alerts cards (check-in/request/form/unmatched) and the export sections.
- Copywriter review: all keys in Config/Locale/strings/flow-mailbox.json, plus the changed values of
  `exportRecord.health.detail` (s7-record.json).

## For the coordinator (server / web, not done here)
- Check-in link after the visit: `mintManageLink` refuses bookings that ended or are not active, so the check-in page
  (`/m/<token>/checkin`) cannot be linked from an aftercare message once the visit is over. Needed: allow minting
  (contract `{bookingId}`) for a completed/ended booking during the check-in window (e.g. 7 days after endsAt),
  check-in route only.
- `getFormContext` does not return `checkIn.available`, which web CheckInPage expects: add it.
- docs/06 §8 says messages never carry aftercare details; the planned item 4 sends only the service's standard
  aftercare text (business text, the same for every client). Needs the owner's/coordinator's OK or a docs/06 update.
