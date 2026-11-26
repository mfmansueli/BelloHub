# w3-entry (wave 3): Home, Alerts, Locked, Privacy, entry

Branch `flow/w3-entry`, merged with `flow-completeness` after w3-server, w3-settings, w3-lang and w3-work. Not pushed,
nothing deployed.

## Done

| Item | Commit | Tests |
|---|---|---|
| HOME-01: Home card while the page is not online | dddcdb95 | `HomePageOfferTests`, `HomeBlockIDsTests.pageOfferLeads`; UI `HomeUITests.testPageNotOnlineCardOpensTheBookingPageAndLeavesOnceLive` |
| ENTRY-02: notifications offered at Go online / Share | baabac9a | `NotificationOfferTests`, `HomePendingTests`; UI `PublishUITests.testGoingOnlineOffersNotifications` |
| HOME-02 app side (D67): no double ring | 515b7dc6 | `MailboxLocalAlertTests`, `PushEventTests`, `MailboxAlertTests`, `NotificationRouteTests` |
| HOME-03: mailbox items in the Alerts badge; data-request alert | 0505a6e5 | `BookingActivityTests.badgeCountsTheMailbox`, `MailboxAlertTests` (rings once, switch off) |
| HOME-04: Decline asks first; Open visit and Message after an answer | 4d594f43 | `RequestNextStepsTests`, `BookingRequestViewModelTests`; UI `InboxUITests` (approve opens the visit, decline asks) |
| ENTRY-04 app side: the delete offer step says how many visits will be canceled | 08969775, 1b56c57f | `RemoteAccountDeleterTests.previewCount` (contract), `AccountViewModelTests.deletionPreview`, `AccountRulesTests`; UI `AccountUITests.testDeletingSaysHowManyOnlineVisitsWillBeCancelled` |
| ENTRY-06: one unlock button on Locked | e6adb46c, 62815016 | UI `LockUITests.testAFaceThatDoesNotMatchStaysLockedAndSaysSo` |
| ENTRY-08: Storage unavailable, Try again and Write to support | 31d284c2 | `VaultServiceTests`; UI `LockUITests.testStorageUnavailableTriesAgain` |
| PRIV-03: Privacy row opens the client picker, then Edit | 81bfa079 | `MainNavigationTests`; UI `AccountUITests.testPrivacyOpensOneClientsDataActions` |
| PRIV-01, PRIV-02, PRIV-05, ENTRY-09: copy | 5de8acde | strings check |
| CLI-10 status in clients.md (fixed by flow-mailbox b509ce8; w3-work had not marked it) | docs commit | n/a |

## Decisions and assumptions

- HOME-01: no card for a page she stopped herself (`.stopped`): she knows, and More says "Offline". The card shows for
  `.notOnline` and for a first publish that is on its way or failed.
- ENTRY-02: the offer on Booking page and Share your link appears only once the page is live (never before, never at
  launch); Home offers it too once the page is live, even with no visit yet.
- HOME-02: the server push carries `alerted=1`, but a killed or locked app may never see that payload. So the app
  learns per user that the server rings (any alerted push, or an alerted notification still in Notification Center)
  and from then on posts no local alert for check-ins or health forms; before that, it skips any item whose server
  alert is still delivered. The local alert is only the fallback.
- HOME-03: the badge counts every unhandled mailbox message (check-ins and data requests until "Handled") plus every
  item that did not open or match (a health form waiting for its client). The data-request alert follows the
  "Client check-ins" switch and quiet hours, like a check-in, and never says the name or whether it is a copy or a
  deletion. It rings only as the fallback of the server alert (D67).
- HOME-04: after Approve, "Open visit" appears once the visit is on her calendar (after the next sync). "Message
  <name>" goes to 3.6 about the visit, otherwise to her client, otherwise (a declined new person) to a WhatsApp chat
  with the number of the request. A malformed number gives no button.
- ENTRY-04: the count is read when the offer step opens. Offline or zero: nothing is said (no wrong number). We do not
  show `cancelledBookings` after deletion: the session ends at once and the done screen is about the account.
- ENTRY-06: removed rather than a passcode-only LAContext: `.deviceOwnerAuthentication` already lets the Face ID
  sheet fall back to the passcode, and iOS has no passcode-only policy.
- ENTRY-08: Try again re-runs the launch path (`RootViewModel.start`) once the store opens. The setup's own use of
  the screen (the bundled catalog did not load) shows support only, since trying again cannot help.
- PRIV-02: the stored key `notifications.hideNames` and the property names stay as they are (no migration). Only
  the label and the comments change.

## Keys for the copywriter (drafts)

New, in `Config/Locale/strings/w3-entry.json`:
`home.pageOffline.title`, `home.pageOffline.message`, `home.pageOffline.action`,
`push.mailbox.dataRequest.title`, `push.mailbox.dataRequest.body`,
`bookingRequest.next.openVisit`, `bookingRequest.decline.confirmTitle`, `bookingRequest.decline.confirmMessage`,
`bookingRequest.decline.suggestInstead`, `account.delete.upcoming.title` (plural), `account.delete.upcoming.message`.

Changed, in their owning batch files:
- `s10-account.json`: `privacy.where.icloud`, `privacy.where.icloud.subtitle`, `privacy.where.phone.subtitle`,
  `privacy.hideNames`, `privacy.hideNames.subtitle`, `privacy.perClient.subtitle`, `account.signOut.subtitle`;
- `s3-entry.json`: `onb.permissions.notifications.text`;
- `s3-shell.json`: `locked.title` (no full stop); `locked.usePasscode` removed (pruned);
- `s3-setup.json`: `onb.ready.title` (no full stop).

Reused, unchanged: `bookingSetup.retry` (Try again), `help.contact`, `messageClient.title`, `inbox.decline`,
`onb.permissions.notifications.*` (the offer card).

## Left, and for the owner

- PRIV-01 in the legal texts (Privacy Policy: the iPhone backup carries the sealed records) belongs to w3-legal.
- ENTRY-09's `plan.status.none.subtitle` (no count of what is used) is SET-07, w3-settings.
- `home.empty.message` was left as is: with the HOME-01 card above it, the clear day has a next step.
- The other owner items (pt-BR client form, aftercare wording, whether every check-in rings) were already decided in
  D66/D67.
- D71 (decided 2026-11-25): a data request rings even with "Client check-ins" off, quiet hours still hold it, generic
  text, always on Alerts with the badge. Built on both sides: the server filter lets it through (documented, unit and
  emulator tests), the app's fallback alert no longer reads the switch, and the switch's subtitle says data requests
  always reach her. Key changed for the copywriter: `notificationSettings.checkIns.subtitle` (s10-account.json).

## Copy review (copywriter, 2026-11-26)

English settled first, then every localization. Honest e-mail claims: Decline and the delete offer say clients are
e-mailed only if they gave an e-mail (a request confirmed on WhatsApp may have none). The iCloud row says "No Bello Hub
copy in iCloud" and that the iPhone backup includes the sealed records. "Hide names in Apple Calendar" says the name and
the service are replaced. `notificationSettings.privacy.note` no longer says names can be hidden on the lock screen.
Record words per LANG-02 in tr (müşteri dosyası) and id (berkas klien) on the keys of this slice; `storage.unavailable.*`
and `locked.help.message` aligned. Privacy Policy 2026-11 already states the backup fact in all 14 localizations: no
legal change. Left for w3-legal or the owner: the policy still lists "recordings" among what she keeps (PRIV-05 removed
it from the app, voice notes are deferred, D53).
