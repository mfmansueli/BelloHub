# Cross-system audit: backend, propagation, mechanical sweep (2026-11-25, main @ fc50aa8)

Read-only audit by code tracing. Confidence: C = confirmed in code, L = likely, D = needs device.

## 1. Scope covered

- Backend: firebase/functions/src (index.ts, owner callables, token/public endpoints, triggers handleBookingWritten / handleInboxItemCreated, jobs sendReminders / cleanup steps, push, bookingEmails, billing/appStoreHandler, deletion).
- iOS Managers: Push (PushEvent, PushService, AppDelegate), Inbox (BookingSyncService (+LinkVisits), OutboundQueue, OutboundAction, RemoteInboxRepository), Mailbox (MailboxService), Messaging (ClientLinkService), Agenda (AppointmentService), Booking (PublishingService, PublishPayloads), Subscription, Clients (ClientRegistrationService, ClientDataDeletionService), Account, Sync, Notifications.
- Screens touched at the boundary: NewAppointment, Reschedule, Appointment (manual sync notice), BookingRequest, Waitlist, Alerts/MailboxAlertCards, MainView/MainNavigation.

### Event map (end to end)

| Event | Chain | Ends where | Purpose reached? |
|---|---|---|---|
| Client books on web | createBooking -> onBookingWritten -> push booking.new/request -> PushService.handle -> BookingSyncService.syncNow -> BookingImporter -> vault | Visit in Calendar/Home; e-mail bookingConfirmed/Pending to client | Partial: tapping the push opens nothing specific (CROSS-SYSTEM-02) |
| Pro approves request | BookingRequestViewModel.approve -> OutboundQueue respondBookingRequest -> server -> e-mail bookingApproved | Confirmed, client e-mailed | No for new clients once server count >= 10 even with a paid plan (CROSS-SYSTEM-01) |
| Client moves/cancels on web | rescheduleBooking/cancelBooking set lastClientAction -> push booking.moved/cancelled (+waitlist push) -> sync | Visit updated (fix-booking-status) | Yes for the app; no confirmation e-mail to the client herself (P3) |
| Client requests reschedule (after window) | requestReschedule -> push rescheduleRequest -> RescheduleRequest screen -> respondRescheduleRequest | Accept: e-mail bookingMoved. Decline: nothing sent | Partial (CROSS-SYSTEM-09) |
| Pro cancels/moves/no-show link visit | AppointmentService.change -> LinkVisitChange -> OutboundQueue cancel/move/markNoShow -> server (+e-mail) | Server + client e-mail | Partial: a server CONFLICT on move reverts the visit silently (CROSS-SYSTEM-04) |
| Pro creates manual visit | NewAppointmentViewModel.bookAsync -> book -> registerManualBooking (manage link) -> linkManualBooking | Linked visit, manage link | Partial: pros not online get a permanent failure warning (CROSS-SYSTEM-03) |
| Reminders | sendReminders only with WHATSAPP_AUTOMATION (off, D57); app prepares reminders (ClientLinkService mints manage link) | Pro sends by WhatsApp manually | Yes (by decision) |
| Sealed intake/check-in/data request | submitSealed -> onInboxItemCreated -> silent push mailbox -> MailboxService | Intake: imported + local alert. Check-in/data request: Alerts card only | Partial (CROSS-SYSTEM-05/06) |
| Waitlist offer | offerWaitlistSlot (hold, status offered) -> Send link | Client books via offer | Partial: offered entry can never be re-offered (CROSS-SYSTEM-07) |
| Subscription purchase | StoreKit -> DeviceSubscriptionVerifier (D59), nothing to server | Unlocks in-app registrations | Partial: server never learns (CROSS-SYSTEM-01) |
| Account deletion | AccountService -> deleteAccount -> cascadeDeleteAccount | All server data gone, vault wiped | Partial: clients with future bookings not told; subscription not mentioned (CROSS-SYSTEM-10) |
| Client deletion | ClientDataDeletionService -> queue deleteClientServerData | Server data gone | Partial: future bookings deleted silently; refusal shown on the wrong screen (CROSS-SYSTEM-11) |
| Portal / aftercare (Cl-2, Cl-3 portal) | publishPortal exists, web /p/{token} exists | Never called from the app | No (CROSS-SYSTEM-08) |

### Push kinds vs iOS handlers (payload match)

Server PushKind (firebase/functions/src/push/PushSender.ts:4): booking(event new|request|moved|cancelled), bookingLate, bookingConfirmed, rescheduleRequest, waitlist, mailbox (silent). iOS PushEvent.Kind (BelloHub/Managers/Push/PushEvent.swift:12-19) has the same six raw values; data keys kind/id match (fcmMessage.ts:12-13 vs PushEvent.swift:30-35). data.event is ignored by iOS (fine for sync, but it is lost for routing). All kinds trigger a sync only (PushService.swift:92-98). Loc-keys are covered by push-keys.json tests. Payloads match; the landing does not exist (CROSS-SYSTEM-02).

## 2. Findings (most severe first)

### CROSS-SYSTEM-01 · P0 · Paying professional can never approve a new online client; buying the plan does not unlock web approvals (C)
- Evidence: D59 moved the plan to the iPhone (SubscriptionService.swift:9-13, StoreKitSubscriptionProvider purchase sets no appAccountToken, syncPlan never called: no Swift caller of "syncPlan"/"reserveRegistration(s)"). Server still gates on accounts.plan: createBooking marks new phones pendingApproval with freeRegistrationsUsed once account.registrations.count >= 10 (lib/bookingCreate.ts:196-207, rules.ts:95-96); respondBookingRequest answers needsSubscription (owner/respondBookingRequest.ts:65-70). The server count only grows from web bookings (bookingCreate.ts:273-280), so it diverges from the device count. iOS shows "Your plan is active ... cannot be approved online for now. Add the client and the visit by hand" (BookingRequestViewModel.swift:65-67, BookingRequestContentView.swift:196-203). "Suggest another time" re-enters createBooking with the same reason, so it loops. Not paying: paywall -> buy -> "approve again" -> same refusal -> planOnDevice notice. Known and deferred in docs/agent-notes/plan-on-device.md:60-79.
- Impact: after 10 web clients, every new client who books online waits forever (no expiry for verified requests, see 12). The professional has paid and still has to retype the booking by hand. The client gets "pending" and then nothing.
- Fix: server side. Either (a) drop the registration/plan gate from approvalReason and respondBookingRequest (D59 accepts that the plan is decided on the device), or (b) have the app send a verified-plan flag with respondBookingRequest (e.g. an optional signed JWS from StoreKit, or an "ownerHasPlan" field the server trusts per D59's threat model) and have createBooking stop using registrations.count for approval. Files: lib/rules.ts approvalReason, lib/bookingCreate.ts, owner/respondBookingRequest.ts, contracts/owner.ts, RemoteInboxRepository.respondBookingRequest, BookingRequestViewModel (remove planOnDevice). Size M. Deps: backend deploy, owner decision (D59 follow-up).

### CROSS-SYSTEM-02 · P1 · Tapping any notification lands nowhere: push and local notifications have no deep link (C)
- Evidence: AppDelegate posts PushEvent with wasOpened=true (SupportFiles/AppDelegate.swift:58-64). Only PushService observes it, and only syncs (PushService.swift:63-66, 92-98). PushService.lastEvent is never read by any Screen (rg: no Screens use of PushEvent/lastEvent/wasOpened). MainNavigation.selection is never set from a push (Screens/Main/Support/MainNavigation.swift). Local notifications (next visit, reminders ready, records to write, birthdays, health form received) carry no kind, so the tap is treated as a mailbox sync (AppDelegate.swift:62). PushEvent.swift:45 doc says "MainView" listens; it does not. CLAUDE.md section 2 Navigation requires "the UI listens".
- Impact: "A client is running late" (time-sensitive) or "New booking request": she taps, the app opens on whatever tab she left (often More or a client), she has to hunt for it in Alerts.
- Fix: MainView (or RootView) observes PushService.lastEvent where wasOpened, maps kind -> destination (booking/bookingLate/bookingConfirmed -> Appointment by bookingID via Calendar stack; booking.request -> BookingRequest(bookingID); rescheduleRequest -> RescheduleRequest(id); waitlist -> Waitlist; mailbox/form -> Alerts). Add userInfo kind to local notifications in NotificationPlanner/UserNotificationScheduler (e.g. kind "local.remindersReady" -> FollowUps/Reminders). Handle cold launch (event before PushService.startListening) by buffering the last opened event in PushService. Size M. Deps: none.

### CROSS-SYSTEM-03 · P1 · Every manual visit shows "Not on the booking site" for a professional who has not gone online (C)
- Evidence: NewAppointmentViewModel.registerManualVisit always calls registerManualBooking when ClientLinkService exists (NewAppointmentViewModel.swift:234-257; clientLinks injected from environment, NewAppointmentView.swift:31). Server throws NOT_FOUND without account.slug or published profile (owner/registerManualBooking.ts:49-53); RemoteBookingRepository.map turns notFound into .rejected (RemoteBookingRepository.swift:89); the generic catch marks .failed (NewAppointmentViewModel.swift:256). The appointment screen then shows "Not on the booking site ... Check your account, then try again" with a Retry that fails the same way (AppointmentContentView.swift:173-195). Same for a client without phone (phoneE164 ?? "" -> INVALID_ARGUMENT, ClientLinkService.swift:71) and OfflineInboxRepository (notPublishedYet). Going online is optional ("Ready once you go online", onb.ready.link.pending).
- Impact: a professional who only uses the agenda sees a warning and a useless Retry on every appointment she creates; she will think the app is broken.
- Fix: in NewAppointmentViewModel/InboxServices.retryManualBooking skip registration when PublishingService.state is not live or the client has no phone (and treat .notPublishedYet / notFound as "no online page", not .failed); re-register queued unlinked visits when she goes online (PublishingService.goOnline -> enqueue registerManualBooking for future unlinked manual visits). Size S-M.

### CROSS-SYSTEM-04 · P1 · Moving a link visit to a time the server finds occupied silently reverts it (C, needs-device for timing)
- Evidence: moveBookingByOwner now rejects overlaps with CONFLICT (owner/moveBookingByOwner.ts:45-50). OutboundQueue drops non-transient failures and reports .failed (OutboundQueue.swift:139-143); BookingSyncService.didFinish for changedBookingID just notes the ledger and syncs, deliberately without lastFailure (BookingSyncService.swift:288-294); the next import applies the server time (BookingImporter.apply sets startsAt/endsAt, BookingImporter.swift:148-156). The local check only sees what the phone has (RescheduleViewModel.canConfirm, line 106-108), not a web booking or hold that arrived meanwhile.
- Impact: she moves Ana to 15:00, sends the WhatsApp "see you at 15:00", the app shows 15:00, then after the next sync the visit jumps back to 10:00 without a word. Two people now hold different times.
- Fix: on (.moveBookingByOwner, .failed(.conflict)) keep a per-visit issue (reuse ManualBookingSyncIssue-like field, e.g. linkSyncIssue on Appointment) and show the "Time taken online, use Reschedule" notice on AppointmentContentView plus an Alerts card; same for cancel refusals other than BOOKING_NOT_ACTIVE. Size M.

### CROSS-SYSTEM-05 · P1 · A client check-in reporting a reaction raises no notification and is not tied to the client (C)
- Evidence: the mailbox push is silent (handleInboxItemCreated.ts:5-6; fcmMessage.ts silent branch). Only health forms post a local alert (MailboxService.swift:215-224); check-ins and data requests are appended to an in-memory list (MailboxService.swift:186-192). The Alerts card for a check-in has only "Handled" (Alerts/Cards/MailboxAlertCards.swift:41-52): no client name, no "Open client", no "Message client", nothing saved in the record; after Handled it is gone. The web promises "Maria will get in touch with you today" (HANDOFF 9.5). Silent pushes are throttled and not delivered to a force-quit app (D).
- Impact: a client with a burn after a peel reports it; the professional finds out days later, only if she opens Alerts, and cannot jump to the client or keep the report.
- Fix: in MailboxService post a generic local notification for check-ins (and data requests) like the form one (generic text, no name; feelings reaction/irritated use a time-sensitive level); resolve the client by bookingId as importIntake does; card actions "Open client", "Message client" (MessageService/WhatsApp), "Save to record" (add an incident or note to the visit). Optionally make the server push for mailbox non-silent with a generic loc-key (new key in push-keys.json). Size M.

### CROSS-SYSTEM-06 · P2 · Data request card does not lead to the client's export/delete (C)
- Evidence: MailboxAlertCards.swift:54-60 shows text "Export or delete the data from the client's profile, then mark this as handled" and only a Handled button.
- Fix: resolve client by phone/booking and add "Open client" -> ClientProfile (delete/export rows exist: ClientDeleteDataRow). Size S.

### CROSS-SYSTEM-07 · P2 · A waitlist person offered once can never be offered again; the offer link is lost on leaving the screen (C)
- Evidence: offerWaitlistSlot sets status offered (owner/offerWaitlistSlot.ts:69); nothing resets it when the hold expires (expireTemporary.ts only deletes expired waitlist rows). iOS shows Offer only for isWaiting (WaitlistPersonRow.swift:40, WaitlistRequest.swift:48; WaitlistBoard.swift:32,43 drop offered people from other days). The holdKey lives only in WaitlistViewModel.results (in memory), so after leaving the screen "Send" disappears.
- Impact: the client did not answer in time; next week a slot frees up and the professional cannot offer it to her; only Remove.
- Fix: server: treat offered entries whose offer hold expired as waiting (in offerWaitlistSlot allow status offered, and in getWaitlist/sync expose offerExpiresAt); iOS: show "Offer again" when offeredAt + hold has passed; persist the last holdKey/expiry in the snapshot. Size S-M.

### CROSS-SYSTEM-08 · P1 (spec gap / unreachable) · Client portal and aftercare sharing are built on server and web but the app never publishes a portal (C)
- Evidence: publishPortal callable (owner/publishPortal.ts) and web routes /p/{token}, /p/{token}/rebook (web/src/app/router.ts:84-87, App.tsx:126,158) exist; no Swift reference to "publishPortal" or a portal token. PROGRESS marks 9.2 Cl-2-Portal and 9.3 done (docs/PROGRESS.md:721-722); product problem 7 "Aftercare forgotten" maps to Tx-5-Saved -> Cl-2-Portal (docs/01-PRODUCT.md:37).
- Impact: no client can ever open "My journey"; aftercare and products the pro "shares" never reach the client through the portal; deleteClientServerData sends no portalClientRef.
- Fix: owner decision first (ship or hide). If ship: PortalService in Managers (token generation, publishPortal content from the record: next session, aftercare, products, rebook), entry from Tx-5-Saved and client profile ("Share client page"), revoke on client deletion. Size L. Deps: owner decision, handoff to treatment/client auditors.

### CROSS-SYSTEM-09 · P2 · Declined reschedule request is never told to the client (C)
- Evidence: respondRescheduleRequest decline only updates the request (owner/respondRescheduleRequest.ts:44-47) and sends e-mail only on accept (:80-87). The manage page shows the declined status only if she revisits (token/getBooking.ts pendingReschedule).
- Fix: add a "rescheduleDeclined" e-mail template (emailTemplates.ts, 12 languages) or on iOS after decline offer a prepared WhatsApp message (RescheduleRequestViewModel). Size S-M.

### CROSS-SYSTEM-10 · P2 · Account deletion silently deletes clients' future bookings and does not mention the App Store subscription (C)
- Evidence: cascadeDeleteAccount deletes bookings with no e-mail (lib/deletion.ts:139-141); no subscription/manage text in Screens/Account (rg "subscription" empty). Apple asks apps to tell users how to cancel a subscription when deleting the account (L).
- Fix: before the cascade, send bookingCancelled to confirmed future bookings with an e-mail (reuse sendBookingEmail), and in DeleteAccountSheet show "Your Bello Hub Pro subscription is billed by Apple. Cancel it in Settings" with SubscriptionService.manageSubscription(). Size S-M.

### CROSS-SYSTEM-11 · P2 · Deleting a client deletes her future server bookings silently; a refusal surfaces on the booking-request screen (C)
- Evidence: deleteClientData removes bookings with no cancel e-mail (lib/deletion.ts:89-95). A permanent failure of deleteClientServerData sets BookingSyncService.lastFailure (BookingSyncService.swift:295-296), which is read only by BookingRequest/RescheduleRequest VMs (BookingRequestViewModel.swift:82, RescheduleRequestViewModel.swift:43): the error shows on an unrelated request screen.
- Fix: warn in the delete confirmation when the client has future link bookings (and offer cancel-with-message first); route non-request failures to a dedicated outbound-failure list shown in Alerts. Size S.

### CROSS-SYSTEM-12 · P2 · Verified pending requests never expire; held time and the client wait indefinitely (C)
- Evidence: pendingExpiresAt is only set for unverified (WhatsApp) requests (lib/bookingCreate.ts:256-262); expireRequests only touches those (jobs/steps/expireRequests.ts:20).
- Impact: combined with 01, a new client's time stays blocked and she never hears back.
- Fix: give every pendingApproval an expiry (e.g. 48 h or visit start) and e-mail bookingDeclined on expiry when the address was proven. Size S.

### CROSS-SYSTEM-13 · P2 · Offline/outbound state is mostly invisible; SyncStatusService, CloudKitSyncMonitor and OfflineBanner are never used (C)
- Evidence: OutboundQueue.waitingOn/pending are read only by BookingRequest/RescheduleRequest (BookingRequestViewModel.swift:80, RescheduleRequestViewModel.swift:41) and BookingSyncService+LinkVisits (held bookings). BookingSyncService.errorMessage only on Waitlist (WaitlistViewModel.swift:62). SyncStatusService is not instantiated anywhere (rg SyncStatusService in Screens/AppDependencies: none); CloudKitSyncMonitor only referenced in its own file; OfflineBanner only in the DEBUG design catalog (DesignSystem/Catalog/CatalogComponentsSection.swift). PublishingService failures only show in BookingSettings/ShareLink (ShareLinkView.swift:67, BookingSettingsContentView.swift:87).
- Impact: she cancels Ana offline; Ana's manage page and the free slots stay "taken" with no hint that the change is waiting; a stale published availability (failed publish) is only visible deep in settings.
- Fix: one "Waiting to send (n) / Booking page out of date" banner (OfflineBanner) in Home and Calendar driven by OutboundQueue.pending.count + waitingOn + PublishingService.state + a reachability flag; wire SyncStatusService (or delete it). Size M.

### CROSS-SYSTEM-14 · P2 · Published availability is per-device and capped at 600 intervals (capacity follow-up still open) (C)
- Evidence: PublishPayloads.busy keeps prefix(600) (Models/Booking/Publishing/PublishPayloads.swift:16,140) while maxDaysAhead can be 365 (:118). PublishingService.start resumes publishing only on the device that tapped Go online (PublishingService.swift:94 wantsOnline from DefaultsKey.publishingOnlineUserID): a second iPhone or a reinstall stops sending her manual visits/blocks until she taps Go online again.
- Fix: clamp the published horizon to the last day fully covered by 600 intervals (send maxDaysAhead accordingly) or merge adjacent intervals; store "online" in the vault/server (account doc) instead of UserDefaults. Size S-M.

### CROSS-SYSTEM-15 · P3 · Pro cancellation does not wake the waitlist; client self-cancel/move gets no confirmation e-mail
- Evidence: handleBookingWritten only reacts to lastClientAction (triggers/handleBookingWritten.ts:39-49); cancelBookingByOwner writes none. token/cancelBooking.ts and rescheduleBooking.ts send no e-mail (only owner functions call sendBookingEmail).
- Fix: after cancelBookingByOwner run waitlistMatchesFor and push waitlist, or show "Offer this time to the waitlist" on the cancel done screen; add client-side confirmation e-mails. Size S.

### CROSS-SYSTEM-16 · P3 · Dead/orphan code
- HealthConsentRow (Screens/Clients/Profile/HealthConsentRow.swift) never instantiated (D60 leftover).
- SyncStatusService, CloudKitSyncMonitor (see 13).
- Server callables with no app caller: syncPlan, reserveRegistration, reserveRegistrations, appStoreNotifications (documented "unused since D59"), publishPortal (see 08). OutboundAction.reserveRegistrations kept for decoding only (OutboundQueue.swift:167-169).
- PushEvent doc comment claims MainView listens (PushEvent.swift:45) and SubscriptionStatusProviding doc still says "server re-verifies purchases" (Managers/Clients/SubscriptionStatusProviding.swift:3-4): both false since D59. UnsubscribedStatus says "until S10" but is still the default parameter.

## Previous audit F01-F08 + capacity follow-up (state on main)

| ID | State | Evidence |
|---|---|---|
| F01 double-book | Fixed (app + server); residual 04 | NewAppointmentViewModel.canBook excludes hasOccupiedTime and re-checks before save (:139-142, :216-221); RescheduleViewModel.canConfirm (:106-108); registerManualBooking and moveBookingByOwner check isOccupied under the calendar lock (registerManualBooking.ts:66-73, moveBookingByOwner.ts:45-50) |
| F02 duplicate unlinked manual visit | Fixed | linkManualBooking after registration (NewAppointmentViewModel.swift:244-245, AppointmentService.swift:57-66); importer relinks by UUID (BookingImporter.swift:149-152) |
| F03 anonymous busy + booking | Fixed | busy excludes visits with bookingID (PublishPayloads.swift:127); server skips busy entries whose appointmentId is a registered booking or excluded (lib/calendar.ts:210-213) |
| F04 offline registration silent | Fixed, with new side effect 03 | queue action registerManualBooking (OutboundAction.swift:28, InboxServices.swift:66-100); visible issue + Retry (AppointmentContentView.swift:173-195) |
| F05 metadata/snapshots dropped | Mostly fixed | server stores serviceId, addOns, guestCount, timing, policy, rulesText, noShowPolicy (registerManualBooking.ts:104-131); legacy sentinel 'manual' still used when serviceId absent |
| F06 manual reschedule invalid serviceId | Fixed | getSlots accepts 'manual' with rescheduleToken (contracts/public.ts:47-49) |
| F07 rebook loses guests | Partly fixed | guests kept when service and add-ons unchanged (token/rebook.ts:40-50); changing service silently resets to 0 guests (still undisclosed on web) |
| F08 Arabic digits | Fixed | digitsOnly uses toAsciiDigits (web/src/lib/digits.ts:31-33; YouStep.tsx:69, ManagePage.tsx:151) |
| Capacity 600 busy | Open | see CROSS-SYSTEM-14 |

## Mechanical sweep (BelloHub/, Swift)

- TODO/FIXME/XXX/notImplemented: none. "comingSoon" only for Google Calendar (Integrations, honest, non-tappable) and "other booking apps" in Import (drawn as plain text). OK by D-decisions.
- .disabled(true) constants: AISettingsContentView.swift:84 and :165 (D53, deliberate); DEBUG catalog only otherwise.
- Empty Button closures: 29 are role .cancel in dialogs (dismiss is the intended effect); the rest are in the DEBUG design catalog. No print().
- Orphan views: HealthConsentRow only. OfflineBanner used only by the DEBUG catalog.
- Notification.Name: app.bellohub.push posted by AppDelegate, observed only by PushService (UI never listens, see 02). NSSystemTimeZoneDidChange observed by TimeZoneNoticeService. CloudKit event name observed by the unused CloudKitSyncMonitor.
- DefaultsKey: 24 keys, all referenced; no raw @AppStorage/UserDefaults string keys found.
- accessibilityIdentifier heuristic: 453 Button sites in Screens, 29 cancel-role; 42 others have no identifier within 15 lines (about 10 %, some get it from a wrapper such as ActionRow). Examples: Credentials/CredentialsContentView.swift:136,161; Services/ServicesContentView.swift:147; Tags/TagsView.swift:121; Products/ProductsContentView.swift:129; Calendar/Day/VisitListRow.swift:37 and VisitBlock.swift:50 (destructive Cancel); FollowUps/Rows/FollowUpRowCard.swift:96,98; Records/Visit/VisitDetailContentView.swift:180,183; Calendar/CalendarContentView.swift:53; Personalization/PersonalizationView.swift:71,94.
- #if DEBUG: 80 non-preview blocks, all test seeding, dev login, UI-test overlays, DEBUG catalog, legal placeholder style; Release paths use real implementations (AppDependencies.makeLive). No Release-needed behaviour found behind DEBUG.

## 3. Completeness improvements (ranked)

1. Notification landing map (02): every push and local notification opens the screen it is about. Highest value, no backend.
2. Resolve the D59/server split (01 + 12): one plan truth so online approvals finish.
3. Outbound/publish status banner (13) reusing OfflineBanner, plus per-visit link sync issues (04).
4. Mailbox items as actionable records (05/06): open client, message, save check-in to the visit record.
5. Waitlist re-offer and persistent offer link (07); waitlist offer after a pro cancellation (15).
6. Client communication completeness: decline e-mail for reschedule requests (09), cancellation e-mails on account/client deletion (10/11).
7. Portal decision (08): either ship the Share-client-page entry or hide portal from PROGRESS/HANDOFF as deferred.

## 4. Open questions for the owner

- D59 follow-up: remove the server's free-registration/plan gate for online bookings, or send a device-verified plan signal to the server?
- Should verified approval requests expire (and after how long)?
- Client portal (Cl-2/Cl-3 portal): ship in v1 or defer explicitly?
- Should check-ins with "reaction" break through as a time-sensitive alert (generic text) even though D/push policy keeps pushes generic?
- On account deletion, e-mail clients with future bookings that the professional closed her account?

## Not covered (for a second pass)

- Web pages in depth (booking, manage, cancel, reschedule, forms, my data) beyond F06-F08 checks.
- Trusted device lifecycle (forgetDevice), ICS handler, getFormContext/submitSealed size and key-rotation paths (D51), keyring update, slug change and its effect on existing manage links.
- Reminders composition on iOS (AppointmentReminder, FollowUps) and the exact links they carry for manual unregistered visits.
- No-show limit round trip (markNoShow / resetNoShowCount -> web stopped client) and noShow "forgive" UI.
- Per-element flow tables for Alerts, Waitlist and Appointment screens (only boundary elements traced).
- Two-device and iCloud behaviour (needs device).
