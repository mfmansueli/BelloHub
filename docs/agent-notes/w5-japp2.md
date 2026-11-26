# w5-japp2 (wave 5, R1, J-app2): FT-05..12

Branch `flow/w5-japp2` from `flow-completeness` (af1b34c2). Owns `Screens/Clients` (not `Import/`), `Screens/FollowUps`,
`Screens/Alerts`, `Screens/Home`, `Screens/Shared/ClientMessage`, `Screens/Records/Incident`, `Screens/Services`,
`Screens/Availability`, `Models/Notifications`, `Models/FollowUps`, `Managers/Export`. Never pushed, never deployed.

## Signals agreed with J-server (docs/agent-notes/w5-jserver.md)

- **JOURNEY-08 (FT-05) needs no server signal.** The app already knows a client cannot book online: `client.onlineBookingStopped`
  (Stop online booking on the client) or her no-show count at the limit with the action "Pause online booking"
  (`NoShowEvaluator.status` + `NoShowPolicy.action == .pauseOnline`), both on the iPhone. The message sheet reads them.
  "Start the count again" in the sheet does what No-show history does (`noShowCountResetAt = now`, booking on again,
  `allowOnlineBookingAgain(phone:)`), which the server already turns into `markNoShow reset` / `setOnlineBookingStopped`,
  so J-server's clearing of `bookingAttempts` applies unchanged.
- **JOURNEY-07 (FT-08) reads J-server's two shapes as written:** `bookings/{id}.noShowLimitReached: true` (absent otherwise)
  on the synced booking, and `bookingAttempts/{id}` (owner-read) for a paused try. The app decodes both optional; an
  older server that writes neither shows nothing new (the attempts read is best effort: a rules error does not stop the
  sync). Push kind `bookingAttempt` syncs the inbox and routes to Alerts.

## Done

| Item | Commit | Tests |
|---|---|---|
| FT-12 free-registration counter (Clients line, Home card, Plan sheet) | 427c8d59 | `RegistrationNudgeTests`, `DefaultsRegistrationNudgeStoreTests`, `HomeViewModelTests.registrationCard`, UI `ClientsUITests.testTheFreeRegistrationCounterOnHomeAndClientsOpensPlan` |
| FT-10 CLI-01 rest: check-in kept in the record (vault kind `checkin`), Log a reaction prefilled, Handled asks | 8d71c4e1 | `CheckinKeepingTests`, `RepositoryCheckinContractTests` (both flavors), `MailboxAlertsTests.keepPutsItInTheRecord/keepFailureKeepsTheItem`, `VaultEncryptionTests` |
| FT-05 JOURNEY-08 app: message sheet for a paused client | d1c43ae1 | `OnlineBookingPauseTests`, `ClientMessageViewModelTests.pausedClient/stoppedClient` |
| FT-06 JOURNEY-14 rest: reminder opens the note; open follow-ups in To reach out | cd6e9e02 | `NotificationRouteTests.checkInReminderOpensTheNote`, `FollowUpQueueTests.reactionFollowUp`, `RepositoryCheckinContractTests.openFollowUps`, `IncidentFollowUpTests` |
| FT-02 parts: plans in the client list's Due to return and in the returns-due alert | cd6e9e02 | `ClientListBuilderTests.planSessionIsDue`, `NotificationPlannerFollowUpsTests.planSessionIsAnnounced` |
| FT-02 rest (from J-app1): Export all `treatment_plans.csv` | 8d064a75 | `ExportBundleBuilderPlansTests`, `DataExportServiceTests.holdsTheWholeAccount`, `ExportBundleBuilderTests.entriesAndName` |
| FT-11 Check in picks Aftercare; requests line opens a single request; missing profile Go back | cd6e9e02 | `FollowUpQueueTests.checkInPicksAftercare` |
| FT-09 SET-14 waitlist count on delete; SET-06 breaks checked + UI test | f4e29450 | `ServiceRulesTests.waitingPeople`, `ServicesViewModelTests.waitingCount`, `AvailabilityConflictsTests.breakOverAVisit`, UI `AvailabilityUITests` |
| FT-07 JOURNEY-19 rest: from → to, moved-then-confirmed | 9e7adc06 | `InboxSnapshotMovesTests`, `BookingActivityTests.lastChangeWins` |
| FT-08 JOURNEY-07 app: booking at the limit, Tried to book | 9e7adc06 | `BookingActivityTests.atNoShowLimit`, `BookingAttemptTests`, `NotificationRouteTests.bookingAttemptOpensAlerts` |
| SEC-03 forms filed only through her own visit of the server's booking id; name or booking phone is "Looks like" (D82) | 35038773 | `MailboxFormFilingTests`, `MailboxClientMatcherTests` |
| SEC-04 data requests never matched by the typed phone; it must agree with the client's or the booking's number; Tell to the number on file | 35038773 | `MailboxMatchingTests.requestByVisitNeverByTypedPhone`, `MailboxAlertsTests.likelyAndMismatch`, `DataRequestProgressTests.typedPhoneOnFileIsKept` |
| SEC-05 app half (D82): "Is this {client}?" for `phoneUnproven` link bookings; their visit only makes the client likely for the mailbox until she answers | 7c928c1c | `UnprovenBookingsTests`, `BookingSyncIdentityTests`, `MailboxClientMatcherTests.unconfirmedVisitIsLikely` |
| SET-06 UI test fix: the review row is an accessibility container | 0e0ae5b8 | UI `AvailabilityUITests` |
| Lint and test fixes | 0f8f5dc5, 6dd04f3d | fast |
| Strings | a63035db, 3a82a915, 35038773 | `scripts/check-strings.sh --final` |

## In progress

- Nothing. Last runs after the SEC-05 app half (7c928c1c): fast 3129 passed; UI `MailboxAlertsUITests`,
  `MailboxFlowUITests`, `InboxUITests`, `HomeUITests` 22 passed; `scripts/check-strings.sh --final` passed.

## Left

- SEC-05: the "Is this {client}?" card is not counted in the Alerts badge, and the calendar visit itself carries no
  mark (Calendar is J-app1's); a no-show she marks on such a visit before answering counts on that client.
- `alerts.mailbox.request.unmatched` (flow-mailbox batch) is no longer used by the code; left in its batch for the
  copywriter to drop.

- FT-11: after a merge the missing profile cannot link the kept one (nothing records which profile kept the merged
  one); it offers Go back.
- FT-07: the old start is the one this iPhone last read; a move made while the app never synced in between, or on a
  fresh install, reads only the new time. A server `previousStartsAt` would close it (J-server, optional).
- J-app1 may adopt `OnlineBookingPause.lifted` in `NoShowHistoryViewModel` (its file; same reset, one owner).
- J-server: the comment at `owner/acknowledgeMailboxItem.ts:9` still says every item was imported into her vault; for a
  check-in that is now true only when she keeps it.
- SET-23 (a question of her own) is AL-01, after launch: not in these rows. Export with blank health answers is TS-02 /
  TS-05 (R3): not in these rows.

## Decisions (owner's delegation, small and reversible)

- FT-12: the Clients line shows from the first registration until there is a plan, never before the plan is known; the
  Home card at 3 or fewer left, put away per remaining count, the used-up card back after 30 days; both open Plan as a
  sheet (`PaywallSheet(mode: .plan)`); the counter reuses the one wording of Plan and New client.
- FT-10: a new vault kind `checkin` keeps the feeling and note sealed; the photo is saved as a private photo of the
  visit (`.progress`, `.professionalOnly`); Handled asks Keep in the record / Delete without keeping (Delete when no
  client matched); the vault is written before the server copy is acknowledged; Log a reaction is prefilled with the
  client's words and dated when they were sent; no symptom is inferred (organizer, not clinical).
- FT-05: the sheet hides the booking page for a paused client and offers the reset with the No-show history wording and
  confirmation; the health-form message keeps the client's own link (a pause does not close it).
- FT-06: open follow-ups are a queue reason under "After visits" that cannot be set aside (the note's own switch is
  the one owner); the reminder carries the note id (`noteId`) next to the client id, ids only.
- FT-07: the "from" time is remembered on the iPhone (`InboxSnapshot.movedFrom`), kept from the first unseen move.
- FT-08: a booking at the limit under "Just tell me" is a Booking activity card (peach); a request at the limit stays a
  request; Start the count again goes to No-show history, where the reset asks first; a try is marked seen per try.
- FT-09: the waitlist count includes people waiting or offered a time, matched by the service id in any case; a new
  break over a visit is raised (the old note said breaks were her own choice; the plan asked for them).

- SEC-03 / SEC-04 (coordinator, D82): sure means her own visit of the booking the server tied to the item; the booking's
  phone and an older form's name are only "Looks like {name}" with It's {name} / Choose the client (one component,
  `MailboxLikelyClient`, for forms, check-ins and requests); a request's typed number must be the client's on file or
  the booking's, the same digits, else the card answers nothing; Tell uses the number on file, and after a deletion the
  typed number only when it was hers (`DataRequestProgress.typedPhoneOnFile`, a flag, no number stored). She can
  still choose a client by hand when nothing matched.

- SEC-05 app half: an unproven booking on a known number still goes into the calendar on that client (the time is
  held, and early on every returning client who books by e-mail code is unproven until her address is known, so a
  new client per booking would fill her list and her free registrations, which count client ids); what is filed by
  itself waits: the mailbox treats its visit as likely. "No, somebody else" makes the new client then. Answers are
  kept by booking id in the inbox snapshot (`identityAnswered`).
- FT-08 needed nothing more after J-server's merge: the app already reads `noShowLimitReached` and `bookingAttempts`
  in the shape of w5-jserver.md, and the push kind `bookingAttempt` (`push.booking.attempt` is J-server's key).

## Keys for the copywriter

Added (all in `Config/Locale/strings/w5-japp2.json`, every localization written): `alerts.activity.bookedAtLimit`, `alerts.activity.movedFromTo`, `alerts.attempt.cause.noShows`, `alerts.attempt.cause.stopped`, `alerts.attempt.title`, `alerts.attempt.tries`, `alerts.mailbox.checkin.delete`, `alerts.mailbox.checkin.delete.message`, `alerts.mailbox.checkin.delete.title`, `alerts.mailbox.checkin.deleteWithoutKeeping`, `alerts.mailbox.checkin.keep`, `alerts.mailbox.checkin.keep.error`, `alerts.mailbox.checkin.keep.message`, `alerts.mailbox.checkin.keep.title`, `alerts.section.attempts`, `clientMessage.paused.noShows`, `clientMessage.paused.stopped`, `clientMessage.paused.title`, `clientProfile.missing.back`, `clientRecord.history.checkins`, `followUpQueue.action.openNote`, `followUpQueue.reason.reaction`, `registration.nudge.fewLeft.message`, `registration.nudge.fewLeft.title`, `registration.nudge.notNow`, `registration.nudge.seePlans`, `registration.nudge.usedUp.message`, `registration.nudge.usedUp.title`, `services.delete.waitlist`, `alerts.mailbox.likely`, `alerts.mailbox.likely.confirm`, `alerts.mailbox.request.numberMismatch`, `alerts.mailbox.request.from`, `alerts.mailbox.request.noClient`, `export.csv.plan`, `export.csv.sessionsDone`, `export.csv.sessions`, `export.csv.interval`, `export.csv.started`, `export.csv.ending`, `export.csv.endedOn`, `alerts.identity.title`, `alerts.identity.message`, `alerts.identity.yes`, `alerts.identity.no`, `alerts.identity.error`.
Reused: `noShowHistory.reset.*`, `alerts.activity.message`, `alerts.mailbox.imported.done`, `common.cancel`,
`registration.limit.counter`. Moved (same key and words): `alerts.mailbox.checkin.good/okay/irritated/reaction` now
live in `CheckinFeeling+Title.swift`. Override added: en-GB `services.delete.waitlist` ("waiting list"). No longer used: `alerts.mailbox.request.unmatched`
(replaced by `.noClient`, since a typed number no longer names a client).
