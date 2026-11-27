# w5-ts4 (wave 5, R3): toast T4, inbox, Home, Alerts, Quick access

Branch flow/w5-ts4, from flow-completeness (90e81a5f). Scope: TS-04 (docs/plans/toasts.md section 5 T4, rows I01 to
I40, the false successes I13 and I14, section 4.3 row I40). Reads the T1 contract (Models/Feedback,
Managers/Feedback/ToastService, docs/agent-notes/w5-toast1.md). ConfirmationSealModifier is left for TS-06 (its two
inbox uses and the waitlist's are gone here).

## Done

| Row | What | Where |
|---|---|---|
| I01, I04 | 2.10 Approve / Decline: seal removed; `announce` with the success haptic when her answer reached the server (`.sending` to `.accepted` / `.declined`), naming the e-mail only when the client gave one; a suggested time (also a decline) says nothing more | `Inbox/Support/RequestOutcomeAnnouncement`, BookingRequestViewModel.phaseChanged, BookingRequestContentView |
| I03 | The local count reset fails with a problem toast + Try again (was two `try?`) | BookingRequestViewModel.resetLocalCount |
| I05 | Suggest a time that passed: error line in the sheet (was silent) | BookingRequestViewModel.suggestAsync |
| I07 | Message with no WhatsApp link, or WhatsApp not opening: problem toast | RequestNextStepsRow |
| I08, I09 | 2.11 Accept / Decline: seal removed, announcement as I01 ("Visit moved · …") | RescheduleRequestViewModel.phaseChanged |
| I11 | Offer: announce "Time offered"; failure a problem toast with Try again (the list's ErrorNotice removed) | WaitlistViewModel |
| I12 | Offer to everyone: one sent toast "Offered to N people" (plural), or the failure | WaitlistViewModel.offerAllAsync |
| I13 | FALSE SUCCESS fixed: the chosen-time sheet closes only on `.offered` (a failure or a skip used to close it); a past time says so in the sheet; success is `showOnReturn` (sent) and the sheet is a toast host | WaitlistViewModel.offerChosenTimeAsync, WaitlistOfferTimeSheet |
| I14 | FALSE SUCCESS fixed: `sent` and "Chat opened" only on `.opened`; the share card alone leaves Send; guard failure is a problem toast; seal removed | WaitlistViewModel.sendAsync, WaitlistContentView |
| I15 | Remove: done toast; a removal refused for good calls back (`removeWaitlistEntry(id:onRefused:)`) and is a problem toast | BookingSyncService+Waitlist |
| I18 | Mark all as seen: done toast with Undo (`markAllSeen` returns the old marks, `restoreSeen` puts them back) | BookingSyncService+Seen, AlertsViewModel |
| I19, I23, I28 | Mark as handled / dismiss: done toast (handled, "Moved to answered requests", "Removed"); an acknowledgement refused for good calls back (`markHandled(messageID:onRefused:)`, `dismissUndecryptable(id:onRefused:)`) and is a problem toast | MailboxService+Answers, `Alerts/Support/AlertsToastLine` |
| (FT-10) | Keep in the record: "Kept in the record" | AlertsViewModel.keepAsync |
| I21 | Choose the client of an item that went: `assign` returns false, problem toast | MailboxService+Answers, AlertsViewModel.choose |
| I22 | Unmatched form attached: "Added to the record" | AlertsViewModel.attachAsync |
| I26 | Data deleted for a data request: announce "Deleted from this iPhone" | MailboxRequestCard |
| I27 | FALSE SUCCESS fixed: "told" noted only after `openURL` accepted; announce "Chat opened"; failure a problem toast | MailboxRequestCard.tellButton |
| I31 | Notifications refused: problem toast (needsAttention) with Settings, on Home's Today card and the booking page's offer | HomeViewModel.turnOnNotificationsAsync, Shared/NotificationOffer/NotificationOfferSection |
| I32 | Use my iPhone's time zone: "Time zone changed" | Shared/TimeZoneNotice/TimeZoneNoticeViewModel |
| I34 | Copy link: announce + success haptic | QuickAccessViewModel.copy |
| I35 | Go online: announce "Your page is online"; error a problem toast with Try again | QuickAccessViewModel.goOnlineAsync |
| I38 | Paywall closing itself after a purchase: "Plan active" (`showOnReturn`; the sheet is a toast host) | Shared/Registration/PaywallSheet |
| I40 | Home's hours read and Quick access's booking settings read now show an ErrorNotice with Try again (`home.hoursError`, `home.quickAccess.loadError`) | HomeViewModel, QuickAccessViewModel, HomeContentView, QuickAccessSheet |
| (misattribution) | BookingSyncService no longer turns every refused queue action into `lastFailure` (the 2.10/2.11 error line): only answers to requests are | BookingSyncService.didFinish |

Rows with no toast by the plan (I02, I06, I10, I16, I17, I20, I24, I25, I29, I30, I33, I36, I37, I39) are unchanged.

## Tests

- New: `RequestOutcomeAnnouncementTests`, `AlertsToastLineTests`, `WaitlistToastTests` (I11-I15, the two false
  successes), `BookingSyncSeenTests` (I18 and the Alerts Undo through AlertsViewModel), `QuickAccessViewModelTests`
  copy announcement; test helper `BelloHubTests/Fakes/ToastRig.swift` (real ToastService, recording announcer, manual
  scheduler).
- UI: `InboxUITests.testBookingActivityIsShownAndCanBeMarkedSeen` now checks the toast and its Undo
  (`-uiToastHold`).
- Run (one xcodebuild, merged head 33c322b3 with flow-completeness f0c040e8, docs-only upstream): `scripts/test.sh only
  BelloHubTests BelloHubUITests/InboxUITests BelloHubUITests/HomeUITests BelloHubUITests/MailboxAlertsUITests`: 3274
  passed, 0 failed (unit, plus Home 8, Inbox 7, MailboxAlerts 1 UI); no compiler warning; result bundle
  build/results/test-Full-20261127-002743.xcresult. `check-strings --final` green, SwiftLint clean on every touched
  folder.
- After the run: three SwiftLint line-length warnings in Screens/Help (AX-S's files, seen in the run) fixed by re-wrapping
  two doc comments and moving one interpolation into a local (same key text); not rebuilt (speed rule), the
  coordinator's wave-end run covers it.

## Decisions (small, reversible)

1. Approve / decline / move are `announce` (the plan's I01-I09), and only on `.sending` to the outcome, so opening an
   already answered request says nothing. "the client gets an email" only when the request carries an e-mail
   (`IncomingBooking.client.email`); otherwise "Request approved" / "Request declined" / "Visit moved".
2. I03's server half stays where it is shown today (Edit client, `onlineBookingFailures`); only the local write
   gets the toast.
3. I05 and I13's past time are an in-sheet error line, not a toast: the sheet stays open (toasts.md 1.16, forms that
   stay open keep their notice). One key, `inbox.error.timePassed`, for both sheets.
4. I09's "ask first like 2.10" (HOME-04) is not added here: it is a behaviour change beyond toasts; left in the
   backlog row.
5. I11: the list's ErrorNotice for a failed offer is replaced by the problem toast (the row may be far from the top);
   `errorMessage` stays for the chosen-time sheet and stops Offer to everyone.
6. I22 and I28 have no Open button: the Alerts stack has no programmatic path to the client's health section or to
   Privacy's answered list. The card's destination is named in the words instead.
7. I32 has no failure toast: `alignAvailability` is best effort and, by its own contract, a failure changes nothing she
   sees (every reader reads her hours in the business zone).
8. I40: BookingRequest's and Reschedule's `try?` reads (history, cancels-often chip, the calendar line) and the
   waitlist's chip read stay silent by design (a missing hint never blocks an answer); the two reads whose failure made
   a screen look unset (Home's hours, Quick access's booking settings) now show an ErrorNotice.
9. Problem toasts for refusals that arrive later through the queue (I15, I19, I23, I28) are raised by a closure the
   view model passes to the service (`onRefused`), kept in memory by action id: the service never raises a toast
   itself (toasts.md 1.15). After a relaunch the next sync shows the truth.
10. QuickAccessViewModel takes the toast and publishing services per call: the sheet owns it with a parameterless
    `@State`, and the services live in the sheet's environment.
11. "Plan active" uses `showOnReturn` from the paywall, which is a toast host now; a plan bought from Plan in More (not
    a sheet) shows nothing new.
12. Refused acknowledgement / removal call `syncNow()` so the item comes back at once.

## Touched outside my folders (one line each)

- Managers/Inbox/BookingSyncService.swift (+Seen, new +Waitlist): refusal handlers, Undo for seen marks, the
  `lastFailure` scope.
- Managers/Mailbox/MailboxService.swift (new +Answers, +DataRequests): refusal handlers; `messages` / `undecryptable`
  setters internal (set only in the file and +Answers) to keep the file under 400 lines; `pendingWriteIDs` moved to
  +DataRequests.
- Screens/Shared/TimeZoneNotice, Screens/Shared/NotificationOffer, Screens/Shared/Registration/PaywallSheet: the plan's
  T4 rows I31, I32, I38.
- Config/Locale/overrides/en-GB.json: "waiting list" for the two waitlist toasts.
- Screens/Help/Rows/AccessibilityFeedbackRow.swift, Screens/Help/Support/AccessibilityFeedbackMail.swift: SwiftLint
  line length only (zero-warnings rule).
- DESIGN.md: section "Toasts on Inbox, Home, Alerts and Quick access".

## Left

- Copywriter and translator passes on the keys below (T7).
- HOME-04 decline question on 2.11 (backlog).

## Keys for the copywriter

Added (batch Config/Locale/strings/w5-ts4.json, English drafted, 12 localizations hand-written, needs_review):
- toast.waitlist.offered "Time offered", toast.waitlist.offerFailed "Couldn't offer this time",
  toast.waitlist.offeredAll (plural) "Offered to %lld people", toast.waitlist.removed "Removed from the waitlist"
  (en-GB "waiting list"), toast.waitlist.removeFailed "Couldn't remove from the waitlist" (en-GB "waiting list")
- toast.inbox.chatOpened "Chat opened", toast.inbox.chatFailed "Couldn't open the chat"
- toast.inbox.approved.emailed "Approved · the client gets an email", toast.inbox.approved "Request approved",
  toast.inbox.declined.emailed "Declined · the client gets an email", toast.inbox.declined "Request declined",
  toast.inbox.moved.emailed "Visit moved · the client gets an email", toast.inbox.moved "Visit moved"
- toast.bookingRequest.resetFailed "Couldn't start the count again"
- inbox.error.timePassed "That time has passed. Choose a later one."
- toast.alerts.allSeen "All marked as seen", toast.alerts.handled "Marked as handled", toast.alerts.handleFailed
  "Couldn't mark it as handled", toast.alerts.kept "Kept in the record", toast.alerts.answered "Moved to answered
  requests", toast.alerts.removed "Removed", toast.alerts.removeFailed "Couldn't remove it", toast.alerts.attached
  "Added to the record", toast.alerts.attachFailed "Couldn't attach it", toast.alerts.deletedHere "Deleted from this
  iPhone"
- toast.quickAccess.linkCopied "Link copied", toast.quickAccess.online "Your page is online",
  toast.quickAccess.onlineFailed "Your page didn't go online", quickAccess.loadError "Your booking page could not be
  read."
- home.hoursError "Your working hours could not be read.", toast.home.notificationsOff "Notifications are off"
- toast.timeZone.changed "Time zone changed", toast.plan.active "Plan active"

Changed: none. Removed: none (the list's `waitlist.error` identifier is gone; its key `appointment.error.dismiss` is
still used elsewhere).
