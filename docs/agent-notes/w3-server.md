# w3-server (wave 3): server calls and their app call sites

Branch `flow/w3-server`. Nothing pushed or deployed. Server under `firebase/functions`, client web under `web/`,
and the app call sites of each new server call.

## What was done, commit per item

| Item | Commits | Tests |
|---|---|---|
| 1 SET-02: `setNotificationPrefs`; `notifyOwner` follows New bookings / Cancellations and quiet hours; the switches are back | 782fa3b (docs 5b396b8) | unit `notificationPrefs`, integration `notificationPrefs`; app `BookingSyncNotificationPrefsTests`, `ServerNotificationPrefsTests`, `NotificationSettingsServiceTests`, `RemoteInboxRepositoryTests`; UI `NotificationSettingsUITests` |
| 2 Check-in link after the visit: `getFormContext` answers `checkIn.available` (7 days, hand-added visits too) | 99fbb29 (+ 5b84650 for the app side of hand-added visits) | unit `clientLinks`, integration `manageLink`; web `api.test.ts` |
| HOME-02 (D67): a new mailbox item rings with a visible generic alert | 1d99874 | unit `messaging`, integration `notificationPrefs` |
| ENTRY-04: account deletion cancels and e-mails confirmed visits to come; `previewAccountDeletion` | 21bd4ef | integration `deletion` |
| 3 `markNoShow` `unmark` | server 78b667f, app b6a8bc7 | integration `ownerUndo`; app `LinkVisitChangeTests`, `BookingSyncUndoTests`, `AppointmentViewModelTests`, `RemoteInboxRepositoryTests` |
| 4 `restoreBookingByOwner` + Undo cancellation for a link visit | server 78b667f, app b6a8bc7 | unit `ownerRestore`, integration `ownerUndo`; app `AppointmentActionRulesTests`, `BookingSyncUndoTests`; UI `BookingStatusUITests.testHerCancelOfALinkVisitIsUndoneAndStaysOpen` |
| 5 `updateBookingByOwner` + service unlocked in Edit visit | server 78b667f, app b6a8bc7 | integration `ownerUndo`; app `BookingServiceChangeTests`, `AppointmentEditRulesTests`, `EditAppointmentViewModelTests`, `BookingSyncUndoTests` |
| 6 WEB-08 first half: the personal link on Bk-10 | 6d77038, DESIGN.md 9de4bb9 | e2e `booking.spec.ts` (Bk-10 approval) |
| 7 Health-form link for clients with only hand-added visits (D62-6) | 5b84650 | app `ClientLinkPlanTests`, `ClientLinkServiceTests` |
| 8 E2E of the published WhatsApp buttons | fd03100 | integration `publishedWhatsApp`; e2e `whatsapp.spec.ts` (Chromium, WebKit) |

Items 3 to 5 share the same files (contracts, registry, `LinkVisitChange`, `OutboundAction`), so the server is one
commit and the app one commit for the three.

Runs: `scripts/test.sh fast` green (2761); `scripts/test.sh only` for `NotificationSettingsUITests`,
`AppointmentUITests` and the two `BookingStatusUITests` link-visit tests green; functions unit 1036 green, each new or
touched integration file green on the emulator; `scripts/test-web.sh quick` green; Playwright `booking.spec`,
`a11y.spec`, `whatsapp.spec` green. Final runs: `scripts/test-firebase.sh static`, `unit` (1036) and `emulator` (67 rules,
369 use cases) green, `scripts/check-server-contract.sh` in sync, `scripts/test-web.sh quick` green.

## Decisions and assumptions

- **Server push delivery (`lib/notificationPrefs.ts`, `pushDelivery`).** A late cancellation, and a booking or change
  for today, always rings (time sensitive). A switched-off "New bookings" or "Cancellations" is not sent at all. Inside
  quiet hours a push is delivered passive (no sound); outside, an alert. With no prefs stored, everything rings as
  before. A new visit she added by hand is never echoed back to her.
- **D67 mailbox push.** Visible generic alert, loc-key `push.mailbox.new` ("Something new from a client"), no name,
  no service, nothing from the envelope. It keeps `content-available` so the app still wakes and opens the item. It
  is held by quiet hours like the rest (passive). With "Client check-ins" off, a check-in push stays silent (wakes
  only). **For w3-entry (app side):** a visible mailbox push carries `data.alerted = "1"`; when the app sees it, the
  system already showed an alert, so it must not post its own "Check-in received" / "Health form received" local alert
  for that item (avoid ringing twice). A push without `alerted` (older server, or silent) keeps today's behaviour.
- **`interruption-level`** is now a direct `aps` key (the old nesting under `customData` was ignored by APNs).
- **ENTRY-04.** `deleteAccount` first marks every **confirmed** booking still to come `cancelledByPro` (so a deletion
  that runs again never e-mails twice) and sends `bookingCancelledClosed` (new template, twelve written languages,
  no link: her page and the links go with the account; "contact {professional} the way you usually do"). The answer
  gains `cancelledBookings`. New owner call `previewAccountDeletion {} -> { upcomingBookings }` for the offer step.
  ASSUMPTION: requests still waiting for her (`pendingApproval`) are released by the cascade without an e-mail (the
  client never had a confirmed time). **For the account slice (app):** call `previewAccountDeletion` when the delete
  offer step opens and say the count ("N upcoming online visits will be cancelled and those clients told by e-mail");
  `RemoteAccountDeleter` can read `cancelledBookings` (it decodes only what it needs, so nothing breaks today).
- **Undo window.** The app keeps 15 minutes (D66). The server accepts `restoreBookingByOwner` for 60 minutes after her
  cancel (`OWNER_RESTORE_MINUTES`) so an undo queued offline still lands; only her own cancel (`cancelledByPro`), never
  the client's, and only before the visit ends. When the time was taken meanwhile it answers `CONFLICT` and the next
  sync shows the visit cancelled again (no extra message in the app).
- **Undo of a link-visit cancel in the app** is offered only when the visit says `cancelledBy == .professional`. If she
  recorded "the client asked" in the cancel sheet, no undo is offered (the server would restore it, but the app cannot
  tell that cancel apart from one the client made on her page).
- **`updateBookingByOwner`** changes the service, add-ons, guests and timing of a visit the server knows; the start
  stays (a time change is `moveBookingByOwner`). The length must add up as in `registerManualBooking`; occupancy is
  checked (`CONFLICT`). The client gets `bookingUpdated` with a fresh personal link. Today the app sends only a new
  service (Edit visit); editing add-ons and guests stays with WORK-07. Fixed on the way: `AppointmentEditRules.edited`
  counted only named guests, so a link visit's unnamed guests were lost from the length.
- **Removed keys** `appointmentEdit.service.locked` and `appointmentEdit.service.lockedOnPage` (pruned from the catalog
  with `merge-strings.py --prune`). New `appointmentEdit.service.onPage` under the service of a visit the booking page
  holds.
- **Hand-added visits get links on demand (items 2 and 7).** A visit she added by hand that the site does not know is
  registered (`registerManualBooking`, the same deterministic id) when a message needs the client's own link: the
  health form before the visit, the check-in and aftercare within six days after it. Only while her page is online and
  the client has a phone (`ManualBookingRegistrationRule`); never through the queue (its retry would cancel a completed
  visit); a refusal or no network leaves her booking page in the message. The sending screens ("Send health form") are
  other slices; they get this through `ClientLinkService.formLink(forVisits:)` and `choice(for:)`.
- **Bk-10 link** only on the verified request; the WhatsApp-verified request keeps its reference and message.

## Keys for the copywriter

App (`Config/Locale/strings`):
- new: `notificationSettings.newBookings`, `notificationSettings.newBookings.subtitle`, `notificationSettings.cancellations`,
  `notificationSettings.cancellations.subtitle` (w3-server.json)
- changed: `notificationSettings.fromPage` (flow-settings.json), `notificationSettings.quietHours.urgent` (s10-account.json)
- new: `push.mailbox.new` (push-alerts.json)
- new: `appointmentEdit.service.onPage`; removed: `appointmentEdit.service.locked`, `appointmentEdit.service.lockedOnPage`
  (flow-work.json)

Web (`web/src/i18n`): new `bk10.link.text`, `bk10.view`.

E-mails (`firebase/functions/src/messaging/emailTemplates.ts`): new `bookingCancelledClosed`, `bookingRestored`,
`bookingUpdated` (subject and body, twelve written languages; es-419 and en-GB follow their parents).

## What is left

- App side of HOME-02 (`data.alerted`) for w3-entry; the delete offer step text and the `previewAccountDeletion` call
  for the account slice.
- WORK-07 second half: Edit visit for add-ons and guests (the server call already takes them).
- WEB-08 second half (the status on Bk-10 after a refresh, WEB-16).
- A "Send health form" action on the client and the appointment (another slice) now gets a link for hand-added visits.
- Deploy to the bello-hub dev project after the merge (not done here).
