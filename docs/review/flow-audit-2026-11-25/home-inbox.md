# Flow-completeness audit: Home, Alerts, Follow-ups, Inbox (HOME-INBOX)
Audited at main fc50aa8, read-only. Paths are relative to /Users/iagoxavierdelima/Desktop/Projects/BelloHub.

## 1. Scope and flow map (short form)

Main files read: Screens/Home/* (HomeContentView, HomeViewModel, Cards, Rows, QuickAccess, Support), Screens/Alerts/*, Screens/FollowUps/*,
Screens/Inbox/* (BookingRequest, SuggestTimeSheet, RescheduleRequest, Waitlist, Components, Support), Screens/Shared/{Agenda, Digest,
ClientMessage, TimeZoneNotice, States, Confirmation}, Managers/Inbox/BookingSyncService.swift, Managers/Mailbox/MailboxService.swift,
Managers/Push/{PushService,PushEvent}.swift, SupportFiles/AppDelegate.swift, Managers/FollowUps/FollowUpQueueService.swift,
Managers/Messaging/MessageService.swift, Models/Inbox/{InboxSnapshot,WaitlistBoard,IncomingBooking}.swift, and the server functions
respondBookingRequest, respondRescheduleRequest, suggestBookingTime, offerWaitlistSlot, expireRequests, handleBookingWritten.

| Screen / element | Destination / effect | Purpose reached? |
|---|---|---|
| Home: New appointment (HomeContentView.swift:71) | AgendaSheet.newAppointment | yes (NewAppointment belongs to another auditor) |
| Home: Register visit (:77) | ClientPickerSheet, then TreatmentFlow | yes |
| Home: avatar (:109) | QuickAccessSheet, rows go to More routes (QuickAccessSheet.swift:196) | yes |
| Home: time-zone card (TimeZoneNoticeCard) | use phone zone / keep / Language and region | yes (P3 path inconsistency) |
| Home: next visit: Before you start / Open / Running late (HomeNextVisitCard.swift:31,100,103) | sheet / push / sheet | yes |
| Home: Today: booking requests (HomeTodayCard.swift:35) | switches to the Alerts tab only | partial |
| Home: Today: reminders / unfinished (:44, :50) | FollowUps(.reminders/.visits) | yes |
| Home: Today: turn on notifications (:70) | system prompt, reschedule | yes |
| Home: records owed rows / See all (HomeRecordsCard.swift:28,37) | TreatmentFlow / Alerts tab | yes |
| Home: rest of today row (HomeVisitRow.swift:18) | Appointment | yes |
| Home: To reach out preview rows (HomeReachOutCard.swift:39) | not tappable | partial |
| Home: To reach out open / Week row | FollowUps(.all) / WeekGlance | yes |
| Home: empty day (HomeContentView.swift:150) | EmptyState with no action | no (spec gives "Share your link") |
| Home: pull to refresh (HomeViewModel.swift:88) | digest and logs only, no inbox or mailbox sync | partial |
| Alerts: request / reschedule / waitlist cards (AlertsContentView.swift:116,132,147) | push 2.10 / 2.11 / 2.9 | yes |
| Alerts: check-in card "Mark as handled" (MailboxAlertCards.swift:43-54) | ack only; no client name, no link, no "Log a reaction" | no |
| Alerts: data request "Mark as handled" (:55-61) | ack only; no link to the client | partial |
| Alerts: imported forms "Got it" (:34) | clears count; no link to the forms | partial |
| Alerts: unmatched / unopened "Dismiss" (:62-71) | acknowledges on the server (form is lost), no confirmation | partial |
| Alerts: records, upcoming, reach out cards | TreatmentFlow / BeforeYouStart / FollowUps | yes |
| Alerts: permission notice (NotificationPermissionNotice) | prompt / Settings | yes |
| 2.10: Approve / Decline (RequestAnswerBar; BookingRequestViewModel.swift:159-168) | queued, server e-mails the client | partial (no next step; no WhatsApp for an unverified request; Decline has no confirmation) |
| 2.10: Suggest another time (SuggestTimeSheet) | server declines and holds; ShareLink | partial (the link can be lost) |
| 2.10: See plans (needsPlan) | PaywallSheet | partial (a paying user is blocked, see HOME-INBOX-05) |
| 2.10: See history | NoShowHistory | yes |
| 2.11: Accept / Decline (RescheduleRequestViewModel.swift:48-56) | queued | partial (on Decline the client is never told) |
| 2.9: Offer / Offer to everyone / Send / Remove (WaitlistViewModel) | hold, then WhatsApp | partial (the hold key lives only in memory) |
| 2.7 queue: primary / I sent it / Book / Later / Dismiss / Bring back / Mark as done (FollowUpRowCard, FollowUpAction) | sheets and decisions | yes |
| ClientMessage sheet: Open (ClientMessageViewModel.swift:95) | WhatsApp, SMS or share, MessageLog | yes (P3: no "I sent it" or "Book" in the sheet) |
| Tap on any push or local notification (AppDelegate.swift:59-63) | sync only, no navigation | no |

## 2. Findings (most severe first)

### HOME-INBOX-01 · P1 · Tapping a notification lands nowhere (push and local)
Evidence: AppDelegate.swift:59-63 posts `PushEvent(wasOpened: true)` and, for a local notification (no `kind`), falls back to `.mailbox`. PushService.swift:92-98 only syncs. `wasOpened` and `lastEvent` are never read by any view (rg: no UI reader). MainView.swift has no listener, although the AppDelegate comment says "the UI opens the inbox". UserNotificationScheduler sets no userInfo.
Impact: "New booking request" arrives. She taps it and the app opens on whatever tab was last. She has to find Alerts and then the request. Reminders-ready, next-visit, birthday, late-client and check-in alerts behave the same way.
Fix: a `PushRoute` (pure: kind+id+event to MainTab plus AgendaRoute) and a navigation path per tab in `MainNavigation` (homePath/alertsPath like `morePath`). MainView listens to `PushEvent.notificationName` where `wasOpened`, waits for unlock, then selects Alerts and pushes `.bookingRequest(id)` / `.rescheduleRequest(id)` / `.waitlist` / `.appointment`. Local notifications set `userInfo` (`kind`, appointment id) in UserNotificationScheduler and route to the appointment or to FollowUps(.reminders). Size M. Deps: none (iOS only).

### HOME-INBOX-02 · P1 · Check-ins (incl. "Reports a reaction") are anonymous, silent and unactionable
Evidence: MailboxAlerts.Item.checkin carries no client (MailboxAlerts.swift:15, 60-66), although MailboxMessage has `bookingId` (MailboxMessage.swift:20). The card shows only feeling, note and photo, and its one action is "Mark as handled" (MailboxAlertCards.swift:43-54). The mailbox push is silent (functions push/PushSender.ts:42,70). MailboxService posts a local alert only for health forms (MailboxService.swift:215), never for check-in or data requests (:184-190). Spec 2.4: "Renata answered her check-in … Log a reaction".
Impact: a client writes "cheeks red since morning". No notification appears. When the professional happens to open Alerts she sees "Reports a reaction" without a name, and can only dismiss it. This is a clinical-safety chain that breaks.
Fix: resolve bookingId to the linked appointment (`linkedAppointments`) and its client in MailboxService, and add clientID/appointmentID/name to the item. The card gets the name and the service date, plus actions: "Log a reaction" (RecordSheet.incident(clientID:appointmentID:)), "Reply" (AgendaSheet.message with the check-in quick reply), "Open client", then Mark as handled. Post a generic local alert ("A client answered her check-in", no name) for check-in and data request. Size M.

### HOME-INBOX-03 · P1 · "Suggest another time": the offer link can be lost for good
Evidence: the hold key exists only in `BookingRequestViewModel.suggestion` (BookingRequestViewModel.swift:28, 143). The server sends no e-mail ("No email: the message comes from her", suggestBookingTime.ts:21) and sets the request to declined (:70). After the sheet closes the screen shows "Declined" with no re-share, and the request leaves Alerts. When `link` is nil (slug captured at VM build, BookingRequestView.swift:22) the "sent" state shows no Share button at all (SuggestTimeSheet.swift:83).
Impact: she proposes Friday 10:00 and closes the sheet before sharing, or WhatsApp fails. The request is declined, the time sits held for 180 minutes (OFFER_DEFAULT_MINUTES), and the client never hears anything.
Fix: persist the suggestion (bookingId, holdKey, expiresAt, startsAt) in InboxSnapshot (or a small store in BookingSyncService) until it expires. Show "Suggested: <time>, held until …" with Send again on 2.10 and as an Alerts card. Send through MessageService (WhatsApp to the request's phone, MessageLog) like the waitlist does, instead of a bare ShareLink. Resolve the link lazily from BookingSetupService. Size M.

### HOME-INBOX-04 · P1 · Waitlist offer: the link is lost when leaving the screen; an "Offered" person is stuck forever
Evidence: `results` (holdKey) is in-memory VM state (WaitlistViewModel.swift:23, 102). Send requires `result == .offered` (WaitlistPersonRow.swift:45). After leaving, the row shows only "Offered" (:80). Offer requires `entry.isWaiting` (WaitlistViewModel.swift:93, row :40). No server job reverts `offered` to `waiting` after the hold expires (only offerWaitlistSlot.ts:63 writes it; expireTemporary only deletes old entries). The server would allow re-offering (it refuses only `booked`).
Impact: she taps "Offer to everyone" (3 holds), sends one, and goes back. The other two can never receive their link, and once the holds expire nobody can be offered that or any later time.
Fix: persist offers (entry id, holdKey, until) in the snapshot. Allow "Offer again" when `offeredAt + hold` has passed (server: offerWaitlistSlot already accepts; optionally a job resets status). "Offer to everyone" should only hold, then list Send for each. Size M. Deps: optional backend reset job.

### HOME-INBOX-05 · P1 · Paying professional past 10 server registrations cannot approve any new-client online request
Evidence: the server still applies D42 with a plan it never learns of since D59 (rules.ts:158-159 approvalReason `freeRegistrationsUsed`; respondBookingRequest.ts:64-67 `needsSubscription`). The app shows "cannot be approved online for now. Add the client and the visit by hand, then let them know" (BookingRequestContentView.swift:198-203; string bookingRequest.planOnDevice.message) with no button to do it. A verified request never expires (only unverified ones have pendingExpiresAt). Decline sends "declined" to the client. Known in docs/agent-notes/plan-on-device.md "Server follow-up (not done)".
Impact: from the 11th client on, every new client who books online waits forever and the professional cannot confirm her. The core booking funnel breaks for exactly the customers who pay.
Fix (backend): drop the `freeRegistrationsUsed` branch in approvalReason and the `needsSubscription` branch in respondBookingRequest (the app gate ClientRegistering already counts), and update the shared rules fixture, then deploy. Interim app fix: "Add by hand" opens NewAppointment prefilled (client name/phone, service, startsAt), then a silent close of the request. Size S (server) + S (app). Deps: backend deploy, owner OK.

### HOME-INBOX-06 · P1 · Declined reschedule: the client is never told
Evidence: respondRescheduleRequest.ts:45-48 (decline) sends no e-mail, and only accepted mails (:80-87). The manage page hides the notice once the request is no longer pending (web/src/routes/manage/ManagePage.tsx:43). RescheduleRequestViewModel.decline (:54) offers no message.
Impact: Camila asks to move Friday to Saturday and the professional declines. Camila sees nothing, may assume Saturday, and becomes a no-show either way.
Fix: server sends a "rescheduleDeclined" e-mail (template plus 14 locales), and/or after Decline/Accept the screen offers "Message <client>" (AgendaSheet.message for the linked appointment, with the Reschedule quick reply). Size S-M. Deps: backend template.

### HOME-INBOX-07 · P1 · Link bookings that overlap a visit she booked by hand are detected and never shown
Evidence: `BookingSyncService.conflicts` is computed (BookingSyncService.swift:22, 223) and documented "the inbox points it out so she can move one" (Models/Inbox/BookingConflict.swift:8-10). No view reads it (rg in Screens: none). 2.10 also has no local overlap check before Approve.
Impact: a client books 15:00 online while she had just added a manual 15:00 offline. Both sit silently in the calendar and she finds out when two clients arrive.
Fix: an Alerts card "Two visits at the same time" (both names, Open each, Reschedule), and on 2.10/2.11 a warning from SchedulingWarningEngine against local visits and blocks before Approve/Accept. Size M.

### HOME-INBOX-08 · P1 (cross-boundary) · D58 "Confirm on WhatsApp" can never happen: the app never publishes her WhatsApp number
Evidence: rg `whatsappE164` in BelloHub: no match (PublishProfileRequest.swift). The web offers the fallback only when it exists (web/src/routes/booking/VerifyStep.tsx:58), and the server refuses without it (bookingCreate.ts:191). The same applies to every client WhatsApp button on the web (ManagePage.tsx:112, CancelPage.tsx:87, BookingHome.tsx:40). Already noted in docs/agent-notes/client-messages-location.md 1.4 as open.
Impact: a client whose e-mail code never arrives has no way to book. The whole unverified-request UI on 2.10 (UnverifiedRequestBadge) is unreachable in production.
Fix: a WhatsApp number field (default: her profile phone) in Booking settings, published as `whatsappE164` in PublishPayloads.profile. Size S. Owner of Booking settings auditor.

### HOME-INBOX-09 · P2 · Approving an unverified (WhatsApp) request ends with no message to the client
Evidence: approve only queues (BookingRequestViewModel.swift:159-163). The server e-mails "bookingConfirmed" to an address that is precisely the one that failed (respondBookingRequest.ts:101-113). The accepted outcome has no CTA (RequestOutcomeNotice.swift:30).
Fix: after accept/decline of an unverified request, show "Tell <name> on WhatsApp" (MessageService to the request phone, with the confirm quick reply and the manage link via mintManageLink). For every request: "Open visit" / "Open calendar" after approval (spec 2.10 "Open calendar"). Size S.

### HOME-INBOX-10 · P2 · Client actions from the web never surface in the app's lists (late, confirmed, cancelled, new booking)
Evidence: `InboxSnapshot.unseenChanges` and `markSeen/markAllSeen` are unused (InboxSnapshot.swift:33; BookingSyncService.swift:278-288). `lateByMinutes` is shown only on the appointment detail (AppointmentContentView.swift:161), not on HomeNextVisitCard or Alerts. Spec 2.4 lists "Camila is running late · Reply", "Helena cancelled · Offer the time", "New booking", "New client".
Impact: a "client is running late" push shows on the lock screen. Inside the app nothing says who. A cancellation with an empty waitlist leaves no trace except the calendar.
Fix: an Alerts section "Booking activity" from `unseenChanges` (new, moved, cancelled, confirmed, late with Reply, cancellation with "Offer the time" or Waitlist), marked seen on open. A late line on the Home hero card. Size M.

### HOME-INBOX-11 · P2 · Stale requests stay answerable
Evidence: InboxAlerts.make filters only by `answering` (InboxAlerts.swift:26-27), and `now` is unused for requests. Verified requests never expire on the server. respondBookingRequest has no `startsAt < now` check (respondBookingRequest.ts:43).
Impact: a request for yesterday 10:00 still counts on Home and in Alerts. Approving it e-mails "approved" for a past visit.
Fix: treat requests whose start has passed as "expired" (pure rule in InboxAlerts/InboxRequestPhase, an "expired" phase with Decline-silently), plus a server guard or a job declining past pending requests. Size S. Deps: backend for the job.

### HOME-INBOX-12 · P2 · Decline is one tap with no confirmation, reason or message
Evidence: RequestAnswerBar.swift:19 calls decline directly (BookingRequestViewModel.swift:165, RescheduleRequestViewModel.swift:54). It is irreversible and e-mails the client.
Fix: a confirmationDialog ("Decline Ana's request? She gets an e-mail.") with "Suggest another time instead". Size S.

### HOME-INBOX-13 · P2 · Reschedule request lacks spec parts: suggest another time, local free check, path after slotTaken
Evidence: RescheduleRequestContentView has no suggest action. On slotTaken only Decline is left (RescheduleRequestContentView.swift:70-76, 91). Spec 2.11 has "Suggest another time", "Your calendar is free on Saturday at 11:00", "Open calendar". The server comment points to `moveBookingByOwner` as the path after slotTaken, but there is no UI hand-off.
Fix: an "Choose another time" button opening AgendaSheet.reschedule for the linked appointment (which already calls moveBookingByOwner), and a local free/busy line. Size S-M.

### HOME-INBOX-14 · P2 · Waitlist board: one open time only, wrong service, nothing to do for the others
Evidence: WaitlistBoard.openTime picks only the earliest cancellation (WaitlistBoard.swift:50-57). The offer always uses the cancelled booking's service (WaitlistViewModel.swift:100), not the person's `serviceId` (WaitlistRequest.swift:23), which contradicts D56 point 4. People with no open time have only "Remove" (WaitlistContentView.swift:82-85), while the Alerts card still says "People waiting: N" (AlertsContentView.swift:138-151). The screen is reachable only from Alerts (no entry from CancelAppointment or Calendar, unlike spec 2.9).
Fix: list every open time (or let her pick one, or an arbitrary free slot via FreeSlotsCalculator), offer the person's own service, add "Message" / "Book" for anyone waiting, and an "Offer to the waitlist" hand-off after she cancels a visit. Size M.

### HOME-INBOX-15 · P2 · Offline and sync errors are invisible on Home and Alerts
Evidence: BookingSyncService.errorMessage and MailboxService.errorMessage are read only by the Waitlist empty state (WaitlistViewModel.swift:62). `OfflineBanner` is used only in the design catalog, and `SyncStatusService` is never instantiated (rg). Home refresh does not sync the inbox (HomeViewModel.swift:88-92).
Impact: offline, Alerts shows the cached requests as if current, with no "last updated" and no retry.
Fix: an inbox status line in Alerts (and on Home's requests row): "Last updated 10:42 · Could not reach the server · Try again". Home refresh also calls inbox/mailbox syncAsync. Size S.

### HOME-INBOX-16 · P2 · Mailbox secondary cards end without their purpose
Evidence: data request "Export or delete the data from the client's profile" with no link (MailboxAlertCards.swift:107-114). Imported forms "Got it" with no list of whose (HealthFormImport has clientID/formID; MailboxService.swift:213). "Dismiss" on unmatched acknowledges on the server, so the sealed form is gone for good (MailboxService.swift:141-145), with no confirmation, although the text promises it will be imported later.
Fix: match the phone to a client and add "Open client" (export / Delete data rows exist); the imports card lists names with a link to the health folder; confirm before dismissing an unmatched form, or offer "Choose the client" to import it manually. Size M.

### HOME-INBOX-17 · P2 · No badge for waiting requests
Evidence: no `.badge(` or app badge anywhere (rg). Requests are visible only on Home's Today card or in Alerts.
Fix: `.badge(count)` on the Alerts tab from InboxAlerts plus the mailbox items. Size S.

### HOME-INBOX-18 · P2 · Empty Home (first day after setup) has no forward path
Evidence: EmptyState without action (HomeContentView.swift:150), string "New bookings will show up here." Spec 2.1: "Your day is clear … Share your link". There is no hint when the booking page is offline.
Fix: an action "Share your link" (ShareLink route, or the QuickAccess link card), or "Put your page online" when PublishingService is offline. Size S.

### P3 polish
- HOME-INBOX-19: Home "booking requests" row and the FollowUps requests row only switch tabs (HomeTodayCard.swift:35, FollowUpsContentView.swift:96). With one request, push it directly.
- HOME-INBOX-20: Home reach-out preview rows are not tappable (HomeReachOutCard.swift:39); open the queue filtered or the client's message.
- HOME-INBOX-21: Language and region path differs: TimeZoneNoticeContent.swift:108-109 `[.languageRegion]` vs QuickAccessItem.swift:37 `[.account, .languageRegion]` (Back leads to different places).
- HOME-INBOX-22: The Alerts request card does not show "Not verified" or the expiry (AlertsContentView.swift:105-120).
- HOME-INBOX-23: The suggestion is shared via ShareLink with no MessageLog, while waitlist/follow-ups use MessageService (inconsistent; see 03).
- HOME-INBOX-24: The ClientMessage sheet has no "I sent it" or "Book" after opening the chat (ClientMessageContentView.swift:101-118). She must go back to the queue.
- HOME-INBOX-25: Waitlist/BookingRequest capture the booking link at VM init (WaitlistView.swift:22, BookingRequestView.swift:22). If BookingSetup is not loaded yet, Send/Share never appear for that screen visit.
- HOME-INBOX-26: Waitlist "Remove" is only in a long-press menu with no confirmation (WaitlistPersonRow.swift:54-59).

No Release problems found in scope: UI-test seeds and fixtures (HomeUITestSeeding, UITestInbox*, UITestNotificationScheduler, UITestMessageSender) are in #if DEBUG. Previews are in #if DEBUG. One exception: HomeCountRow.swift:79 has a #Preview outside #if DEBUG (with verbatim English; harmless in Release).

## 3. Completeness improvements (ranked)
1. Notification-tap routing plus per-tab paths (01): turns every push into a one-tap flow. It is also the base for deep links.
2. Actionable client mailbox (02, 16): check-in card with name, visit, "Log a reaction", "Reply"; data requests with "Open client".
3. Persistent offers and suggestions (03, 04): one "offers in flight" model (hold key, until, person) shown on 2.9, 2.10 and Alerts with Send again or Offer again.
4. Booking activity feed in Alerts from the existing `unseenChanges` plus conflicts (07, 10): new, moved, cancelled, confirmed, late, overlaps, each with its action.
5. Close the request loop (05, 06, 09, 12, 13): confirmation before Decline, "Message client" after any answer, "Choose another time" on reschedules, and the server fix for D42 after D59.

## 4. Open questions for the owner
- D42 after D59 (05): may the server stop gating approvals on registrations, leaving the gate to the iPhone? (needs a deploy)
- Declined reschedule (06): e-mail from the server, WhatsApp from her, or both?
- Stale requests (11): auto-decline past pending requests silently, or ask her?
- Lock-screen details stay generic (push-messages.md option 3). Should the in-app check-in alert stay generic too? (recommended yes)
- Waitlist (14): may she offer a time she chooses (not only a cancellation), and for the person's own service?

## Not covered (second pass)
- RunningLate, BeforeYouStart and MessageClient internals (Screens/Appointments, other area); only their entry points from Home and the queue were checked.
- WeekGlance, NewAppointment, TreatmentFlow internals (other auditors).
- NotificationService/NotificationPlanner content (which local alerts exist and their clearing after handling) was not traced in depth, only their tap routing.
- OutboundQueue retry and failure surfacing for respond actions in detail; multi-device answer races beyond the phase logic.
- Exhaustive per-element tables for QuickAccess rows and the TimeZone notice (spot-checked only).
- Accessibility and localization of the cards were not reviewed.
