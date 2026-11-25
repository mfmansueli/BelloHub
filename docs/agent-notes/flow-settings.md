# Agent notes: flow/settings (flow-completeness, 2026-11-25)

Worktree .claude/worktrees/flow-settings, branch flow/settings. Slice: the business-settings backlog of
docs/flows/business-settings.md that needs no owner decision, plus D62 items 1, 5, 11 and 13 (added by the coordinator).
Strings of this slice: Config/Locale/strings/flow-settings.json (merged with scripts/merge-strings.py; existing keys
edited in their own batch files). Privacy, the lock and the recovery key were not touched (flow-lighter).

## SET-02 Notifications: no switch may lie (done)
Verified: newBookings, cancellations, clientCheckIns, followUpsDue were read by nothing; quiet hours only by the local
planner; check-ins (sealed mailbox, silent push) raised no alert at all.
- New bookings and Cancellations switches are HIDDEN. Booking pushes come from the server, which does not read her
  choices. In their place a line: "Bookings, requests, changes and cancellations from your page always reach you as
  they happen." (`notificationSettings.fromPage`). The model keeps both fields (and her stored values) for the server
  change below.
- Client check-ins: WIRED in the app. `MailboxService` raises a generic local alert ("Check-in received" / "A client
  sent a check-in after a visit.") once per check-in when the switch is on (ids remembered per user in its Stored blob,
  pruned to what the server still lists, so an unlock does not ring again). Tap opens Alerts (`NotificationRoute.checkInKind`).
- Follow-ups due: WIRED. New local kind `followUpsDue` (`NotificationPlanner.followUpsDue`): at 10:00 on each coming
  day on which at least one client's return falls due (`FollowUpPlanner.dueFollowUps`, nothing booked), "Follow-ups
  due / N clients are due to come back."; tap opens Follow-ups on Returns. Clients already overdue are not announced
  again. NotificationService reads the whole visit history and the services only while the switch is on.
- Quiet hours now also hold the mailbox alerts (form and check-in: `MailboxNotification`, `LocalAlert.deliverAt`, a
  time trigger in `UserNotificationPoster`). Copy rewritten to say exactly what waits (this iPhone's reminders) and what
  does not (alerts about bookings from the page), pointing to a Focus for full silence. "Silence alerts ... on days
  off" removed (there was no days-off behaviour).
- Client reminders copy no longer reads as automatic sending (SET-13 part): "Reminders for your clients", "Bello Hub
  gets them ready; you send each one by WhatsApp", "Ready the day before at".
- Tests: NotificationPlannerFollowUpsTests (new), NotificationPlannerTests.noNames covers the new kind,
  NotificationRouteTests, MailboxServiceTests (check-in alert, once, switch off, quiet hours). AccountAuditUITests
  now opens Notifications on the check-ins switch.

SERVER CHANGE (not done, firebase/ is another agent's): to bring the two booking switches back and make quiet hours
cover pushes:
1. A callable `setNotificationPrefs({ newBookings: boolean, cancellations: boolean, quietHours?: { fromMinutes,
   untilMinutes } , timeZoneID })` writing `owners/{uid}.notificationPrefs` (owner-only, validated with zod).
2. `push/notifyOwner.ts`: read it; skip `booking.new` when newBookings is false (keep `booking.request`: it needs
   her answer), skip `booking.cancelled` when cancellations is false unless the visit is today; inside quiet hours
   (in timeZoneID) send non-urgent alerts with `interruption-level: passive` (no sound, no lighting the screen) instead
   of active; `bookingLate` and same-day cancellations stay time-sensitive.
3. App part then: call it from `NotificationSettingsService.save` (behind InboxRepository or a new repository) and show
   the two switches again (`notificationSettings.newBookings*` / `cancellations*` were pruned from the catalog; re-add).

## SET-03, SET-16, SET-04 Booking page: rows that open the fix, View my page (done)
- Readiness: the "Offered services" row is a NavigationLink to MoreRoute.services; a new "Your hours" row (summary of
  her week, "Suggested hours. Check them before clients book." while `BookingSetupService.isStarterAvailability`)
  opens MoreRoute.availability (BS-18: informative, never blocking). Every readiness row now opens its screen. The
  section is an accessibility container (its identifier used to replace the rows' own).
- SET-16: with an address but no active service (`BookingSettingsViewModel.needsServiceToGoOnline`, only once services
  were actually read) the link card's main button is "Add a service" (MoreRoute.services) instead of a "Go online"
  that fails into a notice.
- SET-04: "View my page" on the link card (Booking page and Home quick access, once live) and on Share your link,
  opening her live page in `SafariView` (SFSafariViewController, full-screen cover, Done closes; SwiftUI's openURL
  leaves the app and iOS 26 has no in-app variant in the SDK).
- Copy (SET-13 part): "Store location" -> "Where you work"; "Your store has all required information" -> "Your page
  has everything it needs."
- Tests: BookingSettingsReadinessTests (new); PublishUITests: testReadinessRowsOpenWhatFixesThem (new) and the go-online
  flow now opens and closes the live page (the browser's own "Done" is the only element found by label).

## D62-1 (SET-01) WhatsApp for clients (done)
- `BookingSetup.clientWhatsAppE164` (nil: not chosen, her sign-in phone stands in; "": none; else her number) and the
  pure rule `ClientWhatsApp` (published / prefill / isShown, E.164 check). Published as
  `publishProfile.profile.whatsappE164` (already accepted by contracts/profile.ts and returned by getPublicPage through
  profileView; the web already builds wa.me links from it: no server or web change needed).
- `PublishInputs.signInPhoneE164` from the session (`VaultPublishingSource(signInPhone:)`, wired in AppDependencies).
- UI: Booking page, section "How clients reach you", row "WhatsApp for clients" -> ClientWhatsAppView (field prefilled,
  checked with PhoneNormalizer in her business region, Save, "Don't show a number", notice of what clients lose).
- Account's phone fact is now labelled "Sign-in phone" (it was "WhatsApp number" for a number never published).
- Tests: PublishWhatsAppPayloadTests, ClientWhatsAppViewModelTests, ClientWhatsAppUITests.
- Coordinator: verify end to end on the emulator that a published number shows the WhatsApp exits on the page.
  Copy that says "can write to you" (pause sheet, policies) is now true when a number is shown.
