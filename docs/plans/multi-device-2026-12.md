# Two devices, one business (2026-12-07)

The owner runs one Bello Hub account ("Maria Bonita", user `SNc9zd…`) on two iPhones signed in to the same Apple
Account: Mansuelli iPhone 15 Pro and Mansuelli iPhone 18 Pro Max. On 2026-12-07 he hit four failures that all come
from the same design gap. This note says how two devices work today (read in the code and the docs), what breaks and
why, the options, and a recommendation. **Nothing in sections 3 and 4 is built; the owner decides first.**

Evidence comes from the code at `origin/main` (ed6ee1f3c) and from read-only copies of the app containers of both
iPhones (`xcrun devicectl device copy from`, Debug builds; no production server data was read).


## Resume here (2026-12-08, branch fix/import-save, worktree w32-import)

**Ship-round verification (2026-12-09): ready to deploy.** `scripts/test.sh full`: unit 5807 passed, 1 failed, 0 skipped (1 expected failure); the failure was `ClientRegistrationServiceTests.importTwoThousand` (68 s against its 60 s limit on a loaded Mac), which passed in 8 s on its rerun (`scripts/test.sh only`). UI 402 passed, 3 failed, 81 skipped (device and Audit tests). `FormAnswerReviewUITests` `testRememberAlwaysAsksBeforeDroppingWordsSheTyped` and `testSeveralNewAnswersOpenHistoryWithThemFirst` passed on their rerun. `RecordUITests.testHistoryCorrectsALockedRecordOnlyWithAReason` failed again: it read the lock notice and the incidents with `.exists` as soon as the overview appeared, but StaggeredStack shows them a moment later. Fixed in 0fcf50664 (`waitToExist`); RecordUITests 5 of 5 pass. `scripts/test-firebase.sh all`: lint, type check, build and audit ok; unit 1203, rules 67, use cases 508, transport 19, all passed. `scripts/check-warnings.sh`: zero warnings on simulator, device, Release and the test targets. Deploy `previewAccountDeletion` (L3) with the ship round.

**L3 done (D217, owner approved 2026-12-08):** device count in the delete confirmation (server `previewAccountDeletion.devices`, NOT deployed: the ship round deploys `previewAccountDeletion`; until then the app keeps the sentence without a number) and "Account deleted on another device" on the other device (`DeletedElsewhereView`, `-uiDeletedElsewhere`). New keys `account.delete.confirm.devices`, `deletedElsewhere.title`, `deletedElsewhere.message`, `deletedElsewhere.done` in 14 localizations (multi-device.json); copywriter pass done 2026-12-09, translator pass pending. Tests: 76 targeted (unit + 3 UI) pass, firebase unit 1203 and deletion.test.ts 12 pass.

**FI merged (2026-12-08):** flow/form-import-fidelity merged into fix/import-save (one conflict, docs/PROGRESS.md, both sides kept; the FI keys `formTemplates.askTitle`/`askHelp` fixed for tr siz, id kamu, neutral Arabic, and askTitle listed as an inline title). Fast 5802 passed, 0 failed, 0 skipped (1 expected failure); `check-warnings.sh`: zero warnings.

**Ship-round verification (2026-12-08):** `scripts/test.sh fast` first stopped at its privacy pre-check (W4's `EKCalendarItem.creationDate` matched the file-timestamp pattern, a false positive); `check-privacy.sh` now matches a file's creation-date keys only. After that fix: Fast 5786 passed, 0 failed, 0 skipped (1 expected failure); `check-warnings.sh`: zero warnings on simulator, device, Release and the test targets. Left: step 6 (install on both iPhones, clean-worktrees); L3 is done since (D217).

**Done and committed:** D215 go-online minimums (rule, routing, Home offer, UI test, D215 row; the business country and time zone in the place step are NOT done). Shared decisions carried key by key, then simplified (below). `SendQueueDeviceUITests` (device only, `--writes`; Alerts on the 15 Pro was empty, so nothing was reproduced there). Owner decision: the app has never shipped, so no migrations or carry-ins.

**Half done (WIP commit "D216 WIP"):**
- `VaultWriteActivity` (Managers/Persistence): one background task for writes in flight. `SharedValueList.enqueue` begins it at the tap. `VaultService.keepPendingWritesAlive()` is called by RootView on `.background` and awaits `ClientRecordRepository.drainWrites()`, which is new and implemented in SwiftData and InMemory.
- Send queue and follow-ups use only the vault. `SendQueueService(vault:now:)`: no UserDefaults copy, no carry-in, new `markSent`. `FollowUpQueueService(vault:sendQueue:now:)`: its decisions are the send queue's (one owner); closings are vault-only. `FollowUpDecision` is deleted. `MessageOccurrence` (Models/SendQueue) names every message for both queues; the follow-up reminder key is now the send queue's, and post-visit uses `howDidItGo:`. `SharedEntry.isCarriedOver` and the carry-in were removed. The DefaultsKey prefixes for sendQueueState, followUpDecisions and visitClosings were removed.
- Tests updated: SharedQueueStateTests, SharedQueueStoreTests (+ write survives leaving), FollowUpQueueServiceTests, VaultTwoCopiesTests, Home/List/FollowUpsToast/ClientSend/FormSendDirect. `FollowUpQueueTests.reminderGivenUpInAlerts` is fixed and enabled (step 1 below).

**Next steps, in order:**
1. ~~Fix `reminderGivenUpInAlerts`'s fixture and enable it; write the D216 row.~~ **Done 2026-12-08:** the fixture's visit is booked later today (a completed visit, or one tomorrow before the evening, is not reminder-ready); the test is enabled and the 11 suites the D216 commit touched pass (62 tests, `scripts/test.sh only`). D216 is in docs/02-DECISIONS.md. Fast and check-warnings wait for the ship round.
2. ~~Notification prefs vault-only.~~ **Done 2026-12-08:** `DefaultsNotificationPrefsStore` and `DefaultsKey.notificationPrefs` are gone. `AppStores` (Screens/Main/Support) holds the app's one `InMemoryNotificationPrefsStore`; `NotificationSettingsService.startSharing` fills it from the vault (an empty vault means `.standard`, never the last account's), and NotificationService, VaultPublishingSource and the mailbox (wired in `connected()`) read it. The permission and the lock-screen switch stay per device. Tests: NotificationSettingsServiceTests (vault only, new device reads the vault, empty vault = standard) plus the 6 connected suites, 37 pass (`scripts/test.sh only`).
3. AI preferences (`DefaultsKey.aiPreferences`) and check-in reminders into the vault through `SharedValueList`. **Check-in reminders done 2026-12-08:** `NotificationService.startSharing/stopSharing` (RootView, next to the notification settings) keeps them in `InMemoryCheckInReminderStore` fed from namespace `notifications.checkIn`, one key per client; a cancel is a removal, expired ones are forgotten; `DefaultsCheckInReminderStore` and `DefaultsKey.checkInReminders` are gone. Tests: NotificationServiceTests (shared between two iPhones, read back after sign-out, none for another account), 15 pass with the DefaultsKey suites. **AI preferences done 2026-12-08:** `VaultAIPreferencesStore` (namespace `account.aiPreferences`, through `SharedValueList.values()`); `AIPreferencesStoring.load` is async and the screen reads her vault when it opens; `UserDefaultsAIPreferencesStore` and `DefaultsKey.aiPreferences` are gone. Tests: VaultAIPreferencesStoreTests + AISettingsViewModelTests + the shared-list suites, 18 pass. Fast and check-warnings wait for the ship round.
4. ~~One-owner sweep.~~ **Done 2026-12-08:** `NotificationPlanner.remindersReady` (the fallback when the send queue's notice is off) now reads `SendQueueService.decisions` through `NotificationService.messageDecisions` (wired in MainView) and her own sent mark: a reminder given up, put off past the alert or opened from Alerts is not counted (NotificationPlannerSendQueueTests). Badges: the Alerts tab badge counts inbox, mailbox and day items only (no reminders), and there is no app-icon badge. Today cards read `FollowUpQueueSource` (the send queue's decisions already). No widget target exists. The unused `AgendaDigest.remindersToSend` (it ignored her decisions) is gone. UI tests after steps 2-3 (NotificationSettings, AI settings, TreatmentFlow reaction, More, FollowUpsToast, NotificationTap, MailboxFlow, Home reminder: 15) pass unchanged. Map rows still to add with the ship round.
5. ~~D215: business country and time zone set explicitly in the place step.~~ **Done 2026-12-08:** `BusinessTimeZones` (Models/Locale, pure) offers only her country's zones; `TimeZoneChoiceRow` (Screens/Shared/Choice) is the one row in the setup's place step (under the country) and in Language and region (which no longer offers the iPhone's zone outside her country). Both live in her profile in the vault. No new strings (the row reuses `languageRegion.timeZone`). Tests: BusinessTimeZonesTests, OnboardingWorkplaceTests (+ time zone), LanguageRegion suites (25 unit); UI: OnboardingUITests.testPlaceStepSetsTheBusinessTimeZone + MyPlace path, LanguageRegionRowsUITests, PublishUITests (11). ~~**Open, needs the owner's yes (UI):** the time-zone notice's "Use my iPhone's time zone" can still save a zone of another country.~~ **Closed 2026-12-08 (owner approved):** `TimeZoneNoticePhoneAction` (Screens/Shared/TimeZoneNotice/Support, pure) saves the iPhone's zone only when it is one of her country's; otherwise the same menu place, "Business time zone" (reuses `languageRegion.timeZone`, no new string), opens Language and region scrolled to the time zone row. Tests: TimeZoneNoticePhoneActionTests, TimeZoneNoticeViewModelTests; UI: TimeZoneNoticeUITests (5, Rome opens the row, Manaus saves).
6. Install on both iPhones (scripts/run-device.sh) and run clean-worktrees.
7. ~~D206: the client's photo lands once, on every device, and waits in Alerts.~~ **Done 2026-12-08:** a photo a client sent takes its vault id from the mailbox item (`MailboxItemUUID`, through `AvatarPhotoRepository.saveAvatarPhoto(ownerID:data:photoID:)`; the SwiftData store no longer deletes the same id as "older"), so two iPhones make one record. `ClientPhotoArrival.decide(sure:likely:…)` (pure): sure client = set or offer; a client it only looks like = "Is this {client}?" in Alerts (`MailboxPhotoRow`, existing `AlertRow` + `MailboxButtonPair`, reuses `alerts.identity.*` and `clientRecord.photoOffer.*`); nobody = wait. An offer her other iPhone answered (item gone from the server) leaves (`stillOnServer`), and a likely offer is matched again on every sync. Never on the tab badge (D67). New strings `alerts.photo.message`, `alerts.photo.likely` (copywriter pass pending). Tests: ClientPhotoArrivalTests, MailboxClientPhotoTests (+4), AvatarPhotoServiceTests, MailboxFormFilingTests (31 unit); UI ClientPhotoUITests.testTheSecondPhotoWaitsInAlertsToo (3 UI pass).
8. ~~D208: the doubled-client notice.~~ **Done 2026-12-08:** `ClientDuplicateRules.doubled(in:)` (pure: same phone, the oldest stays) feeds `ClientsViewModel.doubled`; Clients shows one `ClientDoubledLine` (the D211 `DuplicateMergeLine`, notice level 2) that asks first, then Merge opens `ClientMergeSheet` on the oldest with the copy first; Keep both is remembered by `DuplicateGroup.key` (`KeptDuplicates`, this iPhone, as D211). UI seed `-uiSeed doubledClient`. New strings `clients.doubled.line`, `clients.doubled.message` (copywriter pass pending). Tests: ClientDuplicateRulesTests (+2), ClientsViewModelTests (29 unit); UI ClientsUITests.testADoubledClientLineOpensTheMergeAndKeepBothLetsItGo. Fast and check-warnings wait for the ship round.

## 1. How it works today

| Part | What each device does | Shared through |
|---|---|---|
| **Vault seed** (the key of everything sealed) | `KeyManager.prepare(createIfMissing:)` reads the seed from the Keychain (`app.bellohub.keys` / `seed.v1`, `kSecAttrSynchronizable = true`, after first unlock). A **first sign-in** of a setup (`RootViewModel.didSignIn`) created a new seed whenever none was found, without looking at the vault. A resumed setup created one only when the vault held no client. | iCloud Keychain only (docs/06 §4.2, D63). The 12 words are the optional backup. |
| **Vault records** | SwiftData store on the device; sealed fields (`VaultFieldCodec`, AES-GCM with the vault key, AAD `kind|id|field`). A kind whose **every** item fails to open throws `VaultRepositoryError.unreadable` (so a wrong key never looks like an empty vault). | CloudKit private database (D2, D102): every device mirrors the whole vault. |
| **Form key on the booking page** (inbox X25519 key, derived from the seed, generation `n`) | Every device that is open and unlocked runs `PublishingService`; each publish sends **its own derived key** (`publishProfile.profile.inboxKey`), and the server applies it to her keyring and serves it (`applyInboxKey`). "Replace form key" (`updateInboxKey`, compromised) can run on any device; the generation number is a second synced Keychain item. | The server's account keyring; the generation via iCloud Keychain. |
| **Sealed mailbox** (forms, consents, photos, check-ins) | Every device fetches every item (`MailboxService.syncAsync`), opens it with its own keys, files it into its own copy of the vault, then acknowledges it (`acknowledgeMailboxItem` **deletes** the item and its blob on the server). An item it cannot open is kept as "undecryptable" on that device; dismissing it there also acknowledges (deletes) it. | Server mailbox until the first acknowledgement; the vault through CloudKit after. |
| **Bookings and requests** | Every device runs `BookingSyncService`: reads bookings, reschedule requests and the waitlist (on start, foreground, push, pull-to-refresh in Inbox/Week, every 90 s while running), caches the snapshot **per device** in UserDefaults, files bookings into the vault (`importIntoAgenda`: clients matched by phone, visits by booking id), and sends answers through its own `OutboundQueue`. | The server is the source of truth for every booking field and request state. |
| **Push** | Each device registers its own FCM token (`registerDevice`); the server sends to all. | Server. |
| **Free-registration counter** | Keychain count **on this device only** plus the vault ledger (D59). | Ledger through CloudKit. |

## 2. What broke, and the exact cause

**F1. Records sealed with a key the device does not hold.** 15 Pro: app installed 2026-12-05 22:59 UTC; the CloudKit
copy of the vault arrived in the first second (91 items, first transaction is `NSCloudKitMirroringDelegate.import`).
At the first sign-in no seed had arrived from iCloud Keychain, so `didSignIn` made a new one (`createIfMissing: true`;
its comment said "no record can exist yet on a first sign-in", which D102 made false). Every client in the vault was
sealed before that install (the same ciphertext byte for byte on both iPhones; the clear JSON decodes fine), and
nothing was sealed on either iPhone since 22:52 UTC that day. The 18 Pro Max was reinstalled on 2026-12-07 10:49 UTC
and cannot file bookings either (F3), so it does not hold the old key now. Most likely the new synchronizable seed
replaced the old one in iCloud Keychain. **The old records open only with the old key's 12 words, if they were saved;
they are still in the vault and in iCloud, untouched.**

**F2. "Could not save the import — check your iPhone's storage".** Consequence of F1: `knownClients()` and
`importClients()` both start with `allClients()`, which throws `unreadable`; the import mapped every error to the
storage message, and the preview showed "Duplicates couldn't be checked yet".

**F3. A booking and its reschedule never reached the agenda or the Clients list (18 Pro Max).** The inbox snapshot on
the iPhone holds booking `9sRLPoW3HNk9C0TPF0Gr` (Custom Facial, 2026-12-08 16:00 UTC = 17:00 Rome, confirmed,
`rescheduleCount 1`, request accepted), so the server read worked and the times are right. `importIntoAgenda` reads
`allClients()` before it files anything, which threw (F1), so no client and no visit were written. Not a time-zone
problem and not a cache problem.

**F4. Accepted on one iPhone, still open on the other.** The request state lives on the server; each device shows its
own cached snapshot until its next sync. The 15 Pro's snapshot read at 14:39 UTC already shows it accepted. With
notifications off there is no push, so a device that is in the background never polls; it catches up on the next
foreground (`RootView` scene phase) or launch.

**F5. Two devices file the same thing twice.** Both iPhones run `importIntoAgenda` and the mailbox on the same server
data; each dedupes only against its own copy of the vault, and CloudKit merges seconds later. Evidence: two clients
"iago Botton", same phone, same `createdAt` (2026-12-05 22:47:07), different ids. The same race can double a health
form (`importHealthForm` dedupes by item id in the local copy only) or a visit.

**F6. The form key ping-pongs (follows from F1).** Each device publishes the inbox key derived from **its** seed.
With two seeds, the page serves whichever device published last; forms sealed to one key are "undecryptable" on the
other, and dismissing them there deletes them on the server for both.

**F7. A key replaced on one device breaks the other (with two seeds).** "Replace form key" marks the old key
compromised on the server; with one shared seed the generation travels in iCloud Keychain and both stay in step, but
with two seeds the other device's key is closed and it cannot receive forms.

**F9. Accept "succeeds" while nothing is filed (both iPhones).** Bookings are not sealed mailbox items: the booking
and its client arrive as plain server data, so nothing had to be decrypted, and the server read worked on both iPhones
(both snapshots hold `9sRLPoW3HNk9C0TPF0Gr` at its new time, request accepted). Accepting is a server action
(`respondRescheduleRequest` through the `OutboundQueue`); on the server's yes, `BookingSyncService.didAnswer(request:)`
marks the request accepted and runs a sync, whose `importIntoAgenda` throws at `allClients()` (F1) **after** the
snapshot was saved. The error only lands in `BookingSyncService.errorMessage`; the request screen shows
`lastFailure` (server refusals) only, so Accept looks done. Neither iPhone ever filed the original booking or its
client (no visit with that booking id and no "Iago X. de Lima" in either vault; the phone matches the two unreadable
"iago Botton" records). Relaunching does not help: every sync stops at the same read. With the stopgap below the app
does not open with such a key, so this cannot happen silently any more; independently, a filing failure after an
answer should be said on the request and on Agenda (not built).

**F8. Agenda freshness without notifications.** Sync runs at launch, on foreground, on a push and every 90 s while the
app runs; there is no refresh when the Agenda tab is chosen and no pull-to-refresh on the day/week agenda.

The same holds for an iPad running the iPhone app on the same Apple Account.

## 3. Options

| Option | What it is | Fixes | Privacy / security | Effort | Risk |
|---|---|---|---|---|---|
| **A. One seed per account, guarded** | Keep iCloud Keychain as the only carrier, and never create a seed on a device that joins an account that already has one. The server keeps a **seed fingerprint** (hash, never the key) on the account at first creation; a device whose seed does not match (or has none) waits for iCloud Keychain or the 12 words, and does not publish, seal or file meanwhile. | F1, F6, F7 | No new secret leaves the device; the hash reveals nothing usable. | S–M | Low |
| **B. Add a device from the first one** | The new device shows a code/QR; the existing device approves and hands the seed over end to end (key agreement through a server relay, or nearby). | F1 when iCloud Keychain is off | New transfer path; needs a security review and BREACH-PLAN update. | M–L | Medium |
| **C. Same ids on every device** | Records filed from server data get ids derived from the server id (UUIDv5 of booking id, mailbox item id), so two devices write the **same** record and CloudKit merges it; clients from the page matched by phone after merge (D-merge exists). | F5 | None. | S–M | Low (migration of existing ids not needed) |
| **D. One filing device** | A server lease names the device that files bookings and mailbox items; others only read. | F5 | None. | M | Medium (lease loss, offline leader) |
| **E. Server "handled" for undecryptable items** | A device that cannot open an item never acknowledges it; only a device with the matching key id can. | F6 loss | None. | S | Low |
| **F. Freshness triggers** | Refresh when the Agenda tab is chosen and on pull-to-refresh, debounced (`syncIfStale`), plus the existing foreground and 90 s poll; silent pushes stay a bonus. | F8, F4 latency | None. | S | Low |

## 4. Recommendation

Build **A + C + E + F** in that order. A removes the cause (two seeds) and gives every other device a clear "waiting for
your key" state instead of silent failures; C and E make two devices safe even when both are online; F keeps the
agenda current without notifications. Keep B for later (only needed when iCloud Keychain is off and the words are
lost); D is not needed once C is in.

**What to do with the owner's iPhones now:** if the 12 words of the old key were saved (Backup key screen before
2026-12-05), enter them on either iPhone; iCloud Keychain then carries the right key to the other. Without them the
old sealed fields cannot be opened by anyone (by design, docs/06 §4.2); the records stay in the vault, and the stopgap
below lets him go on with the current key.

## 5. Stopgap already committed on `fix/import-save` (not installed on any device, not yet built)

All of these keep every record; none erases, re-seals or publishes anything.

1. **Key check before the app opens (D201).** `AppLockService` asks `VaultKeyChecking` at unlock, at launch with the
   lock off, after sign-in and at the end of the setup ("Open my workspace"). A key that opens none of her clients
   leaves memory; Locked says "This iPhone has another key" with the 12-word restore, and Unlock reads the Keychain
   again.
2. **"Continue without them" on that Locked card**, after Face ID: remembers this key's fingerprint; records it cannot
   open stay in the vault, sealed, and are left out of lists (`VaultReadPolicy`), so the agenda's booking import and new
   clients work again (this is what makes F3 file).
3. **No new seed at a first sign-in when the vault already holds clients** (same rule as a resumed setup): Locked waits
   for her key from iCloud Keychain or the 12 words. Still open: records arriving only after that first sign-in (option
   A closes it).
4. **Honest import messages:** `listUnreadable`, `storageFull` only for a real out-of-space error, `saveFailed`,
   `unavailable`; the choice step says it before Import; Import re-reads her list first; the false "duplicates
   couldn't be checked" line is gone; the gate logs the failure kind.

Not built, recommended as part of the stopgap: a device whose key opens none of her records must not publish the
form key (F6), and an item a device cannot open must not be acknowledged from that device (E).

9. **Risk-map rows S5, L3, W4 (2026-12-08):** S5 done (`RefusedAnswer`, `inbox.answeredElsewhere`; the server already refuses a second answer, no server change). W4 done with no UI change (`CalendarMirrorChoice`, oldest copy by creation date). L3 half done: the delete confirmation says every signed-in device is erased (`account.delete.confirm.otherDevices`). New strings drafted in all 14, copywriter pass pending (docs/PROGRESS.md). Tests: 66 unit + 2 UI pass (`scripts/test.sh only`). **Proposal for the owner (L3, not built, new UI):** (a) the confirmation names how many devices are signed in ("You're signed in on 2 devices; both are erased"), from a `devices` count added to `previewAccountDeletion` (server change + deploy); (b) the other device, when its session ends because the account was deleted (token refused, account gone on the server), opens Welcome with the existing `AccountDeletedSheet` saying "This account was deleted on another device" instead of an empty app. Needs his yes on the words and on (b) reusing that sheet.

## 6. Risk map: one account on several devices (2026-12-07)

Requested by the owner after the "teste" / "mariabonita" incident. Rows were checked in code on `fix/import-save`
(commit fce417991); "today" means the code as it is now, including D201 to D206. Two rows are read from the code's
own documentation and not traced end to end yet, and are confirmed before their fix: S5 (how the server answers a
stale request answer) and W4 (which calendar source the mirror uses). Devices: two iPhones, or an iPhone
plus an iPad running the iPhone app. Scenarios: **A** both online; **B** one offline edits and returns later; **C** a
stale device opened after days; **D** a new device; **E** a device with the wrong key; **F** a device signed out or
removed; **G** simultaneous edits; **H** both receive the same push or mailbox item; **I** devices in different time
zones. Risk: **L** data loss, **P** privacy, **2x** duplicate sent to a client, **W** wrong state, **d** duplicate
record (no client impact). Ordered by risk: data loss and privacy first, then duplicates sent to clients, then wrong
state.

### 6.1 Cross-cutting

| # | Feature | Scenario | Today (verified) | Risk | Fix | Test |
|---|---|---|---|---|---|---|
| X1 | **Two copies of one record in iCloud** (every record type: profile, booking setup, availability, record template, services, clients, visits, records, forms, consents, photos, quick replies, tags, options) | A, B, G | Two devices that write the same id before either has the other's get two CloudKit records with one id. Until fce417991, `item(kind:id:)` took whichever the store returned first, so each device could read a different copy (the "teste" vs "mariabonita" setup), and an edit updated that copy only. Lists showed both. **Fixed in fce417991:** a record by id and every list take the newest copy the key opens. The older copies remain stored. | W, L (an edit lands on the copy that then loses) | **Done (D207):** newest-readable wins; starters the app writes by itself are dated a century back so her copy always wins; deletes remove every copy. Seen in both real stores: two copies each of profile, booking setup, record template, health form and the six quick replies; the newest is the right one in each, so no migration and nothing deleted. Not done: field-by-field merge of singletons (no per-field dates; the setup gate in X4 removes the main source). | `VaultDuplicatesTests`, `VaultTwoCopiesTests` (two real stores, one key). |
| X2 | **Different random ids for the same thing** (booking importer's new client and visit, contacts import, form filing of a booking's client) | A, G, H | `BookingSyncService.importIntoAgenda` and the contacts import create `UUID()` ids on each device. Both devices import the same booking, or she imports the same contacts on both: two clients (evidence: two "iago Botton", same phone, same `createdAt`, different ids, F5). Mailbox filings already use `MailboxItemUUID` (same id from the item id), so they collapse under X1. | d, then W (a visit on one copy, the photo or form on the other) | **Done (D208):** the client and visit a booking makes take a name-based id from the booking id, so two devices make one record (X1). Contacts and spreadsheet imports keep random ids (one device imports; a phone she has is skipped; a phone-derived id would expose the number). Existing doubles: merged only by her; "Merge with a duplicate" lists the same phone first. A doubled client gets one quiet line over Clients that opens the merge (done 2026-12-08, `ClientDoubledLine`). | `BookingImporterTests.sameIDsOnEveryDevice`, `VaultTwoCopiesTests.bookingFiledTwice`, `ClientDuplicateRulesTests.samePhoneFirst` |
| X3 | **Account-level settings kept in UserDefaults (per device)** | A, B, D | Per device today: the reminder hour and notification switches (`notificationPrefs`, also sent to the server as the page's reminder hour, so two devices with different values overwrite each other), `aiPreferences`, `checkInReminders`, `registrationNudgeDismissals`, `photoPostPermission`, `hideNamesOnLockScreen`, send-queue decisions (`sendQueueState`), follow-up decisions and visit closings, `publishingOnline/Stopped` (now follows the server, D205). | W, 2x (see S1) | **Partly done (D210):** send-queue and follow-up decisions and notification choices (reminder hour, quiet hours, push switches) are in the vault. Next with the same list: AI preferences, check-in reminders. Per device by design: lock, notification permission, appearance, hide names on lock screen, photo-post permission. | `SharedQueueStateTests` (two services, one vault) |
| X4 | **First-run gates per device** (`setup.completedUserID`, `workspace.ownerUserID` in UserDefaults) | D, F | A second device runs the setup again. ENTRY-05 recognizes the server account and keeps its address, and About you waits for her records from iCloud, but every later step still writes its own defaults (services suggestions, booking setup, availability starter) into the vault, creating X1 copies of singletons. This is how the 15 Pro held "teste". | W, L (her real hours or setup lose to a starter copy) | **Done (D207):** a finished setup adds only services and tags she does not have by name and keeps her template (`SetupFold`); a returning account checks for her records again right before the setup writes and opens them instead. Seen: eight "Regular" tags and three "Glow Facial" services from seven setup runs; merging those needs her confirmation (X2). | `SetupFoldTests`, `RepositoryBusinessContractTests.setupAgain`, `OnboardingICloudRestoreTests.recordsArriveLater`. |

### 6.2 Data loss and privacy

| # | Feature | Scenario | Today (verified) | Risk | Fix | Test |
|---|---|---|---|---|---|---|
| L1 | Vault key | D, E | A device without the key waits on Locked (D201, D203). A device whose key opens none of her records offers "Continue without them"; the records stay sealed. A first sign-in creates a key only when the vault holds no client; a device that finds records sealed with another key never makes its own. Records sealed with a lost key cannot be opened anywhere. | L (records sealed with a lost key) | Steps 1-3 of this plan: one key per account with a server fingerprint; approve a new device from a known one; recovery key in Passwords. | Steps 1-3 tests (emulator, two KeyManagers). |
| L2 | Clinical records edited on both | B, G | A record is edited directly only as a draft and for 24 h after finalizing; corrections after that are new records (no collision). In that window, two saves of one record (one CloudKit record) were last-writer-wins on the whole sealed value: one version lost without a trace. (Corrected: this is a same-record conflict, not X1 duplicates; record ids are random per record.) | L | **Done (D209):** every save is stamped (revision + install id); a save over another device's newer version keeps that version sealed (`RecordConflict`) and the visit shows "Changed on two devices" with Use the other version / Keep this version. Limit: both saved offline and neither saves again: iCloud keeps the later. Next: the same stamp on client notes (allergies, important note). | `RecordConflictRulesTests`, `RecordConflictStoreTests` (two device ids over one store), `VisitConflictTests`. |
| L3 | Erase everything / delete account on one device | A, C, F | Wipe deletes every item one by one (CloudKit sends each deletion) and, for account deletion, the synced zone and the seed. The other device loses everything at its next sync, with no warning before the action. | L (expected, but surprising) | **Done 2026-12-08 (D217, server not deployed yet):** the delete confirmation says "That includes the {n} devices signed in to this account." with the server's count (`previewAccountDeletion.devices`, one per push token) when it is two or more, and otherwise every device signed in to the account is erased too (`account.delete.confirm.otherDevices`). The other device shows "Account deleted on another device" (`DeletedElsewhereView`, gate stage `deletedElsewhere`, from `userNotFound` at a token refresh); Got it erases its copy and goes to Welcome. "Erase everything" exists only for another Apple ID's workspace, whose confirmation already says the iCloud copy goes. | Unit `AccountRulesTests.devicesToErase`, `RemoteAccountDeleterTests`, `RootGateTests.deletedElsewhere`, `SessionServiceTests.deletedElsewhere`, `RootViewModelTests+DeletedElsewhere`; firebase `connectedDevices.test.ts`, `deletion.test.ts`; UI `AccountUITests.testDeletingSaysOnHowManyDevicesTheAccountIsErased`, `DeletedElsewhereUITests` |
| L4 | Mailbox item acknowledged on one device | E, H | An item that does not open on this device is set aside, never deleted (D201). An item that opens is filed and acknowledged; the server deletes it for all. Filed records use `MailboxItemUUID`, so two devices filing the same item make one id (one record under X1). | none left | Done (D201, X1). | Existing mailbox tests; add: two repos file the same item, one record. |
| L5 | Data export on one device | B, C | The export reads this device's vault; a stale or wrong-key device exports less without saying so. | P (incomplete copy she believes complete) | The export says when records were left out (sealed with another key) or when the last iCloud sync is old. | Unit test of the export summary. |

### 6.3 Duplicates sent to clients

| # | Feature | Scenario | Today (verified) | Risk | Fix | Test |
|---|---|---|---|---|---|---|
| S1 | Send queue ("To send"), reminders, WhatsApp | A, G | Decisions (sent, later, don't send) live in `sendQueueState` per device. Both devices list the same reminder; she may send it from each. The app never sends by itself (she taps), so a double send needs her to tap twice, but nothing tells her it was sent on the other device. | 2x | **Done (D210):** send-queue decisions, chat app per client and never-send kinds live in the vault, one sealed item per key; a change from the other device arrives while the app is open; each device's old copy moves in once, never deleted. | `SharedQueueStateTests.sendQueue`, `.migration`, `VaultTwoCopiesTests.sharedEntryTwice` |
| S2 | Follow-ups | A | Same as S1 (`followUpDecisions`, `visitClosings` per device). | 2x | **Done (D210):** follow-up decisions and visit closings, same as S1. | `SharedQueueStateTests.followUps` |
| S3 | Local notifications (reminders to her, check-in reminders) | A, I | Scheduled on each device from its own vault (`UserNotificationScheduler`). Two devices ring for the same visit. Not sent to clients. | W (double ring) | Accept for alarms she wants on each device; let her turn reminders off per device (a device setting). | None needed beyond the per-device switch. |
| S4 | Pushes from the server | A, H | `registerDevice` keeps one token per install; every device of the account gets the push. Generic text (no names). | none (expected) | None. | none |
| S5 | Booking requests (approve, decline, reschedule, cancel) | A, B, H | Answers go through the server; the second answer from another device is refused there. Each device shows its cached snapshot until its next sync (F4); D202 refresh triggers narrow it. An offline device's queued answer (`inbox.outbound`, per device) is sent when it returns, possibly after the other device answered differently. | W (a stale "Accept" after "Decline") | **Done 2026-12-08:** checked on the server: `respondBookingRequest` and `respondRescheduleRequest` take an answer only while the request still waits (`pendingApproval` / `pending`, in a transaction), so a stale queued answer is already refused (BOOKING_NOT_ACTIVE); no `updatedAt` precondition is needed. The app no longer shows "Your bookings could not be read" for it: `BookingSyncService.refusedAnswers` + a sync, and `RefusedAnswer` (pure) turns a refusal on a request the server shows answered into the outcome line plus "Already answered on your other device." (`inbox.answeredElsewhere`, 2.10 and 2.11); a refusal while it still waits stays a failure. | `RefusedAnswerTests`, `BookingRequestViewModelTests.answeredOnAnotherDevice`, `RescheduleRequestViewModelTests.refusedAsClosed`; UI `InboxUITests.testAnAnswerAfterAnotherDeviceAnsweredShowsThatAnswer` (`-uiInbox answeredElsewhere`) |
| S6 | Form and consent links | A, G | Links are vault records (synced). Creating one on each device makes two links (two server items); answered once, filed once (`MailboxItemUUID`). | d | Show links created on any device in the client's record (already synced); nothing more. | none beyond X1 |
| S7 | Client photo after booking (D177) | H | Handled per device (`handledPhotoItems` in UserDefaults). Two devices may each set the same photo (two avatar items, `newestPerOwner` shows one) before the acknowledgement. Unproven bookings whose own new client never got the photo: fixed (D206). | d | Avatar id from the item id (`MailboxItemUUID`), so both make one record under X1. Offers ("Use the new photo?") are in memory per device. **Done (D206, 2026-12-08):** the photo's id comes from the item (one record on two devices); the offer and "Is this {client}?" show in Alerts; an offer answered on the other iPhone leaves with its item. | Mailbox test: two repos, one avatar record. |

### 6.4 Wrong state

| # | Feature | Scenario | Today (verified) | Risk | Fix | Test |
|---|---|---|---|---|---|---|
| W1 | Booking page (address, online, paused, settings) | A, B, C, D | Fixed (D205): server's address and state on every device, read at start and every minute; a device that did not publish last never sends its copy by itself. Still open: her next change on a stale device publishes that device's whole copy. | W | X1/X4 make the copies one; then the copy is the same everywhere. | Done: `PublishingServedPageTests`, `ServedPageRuleTests`, the two-device UI test. |
| W2 | Free registrations (D59) | A, D | Count = max(vault ledger, this device's Keychain count). The ledger is synced, so two devices do not get 10 each once synced; offline at the same time, each can register up to the limit before the ledgers merge (at most 10 extra in a race). A new device starts from the ledger. | W (small revenue leak) | Accept (D59 already accepts device-side counting). | Existing tests. |
| W3 | Plan (subscription) | A, D | StoreKit 2 per Apple Account: every device with the same Apple Account sees the purchase; the snapshot is per device in the Keychain. A device on another Apple Account does not. | W (rare) | Server-side check of the original transaction (already planned) so any device of the account knows. | Existing tests. |
| W4 | Apple Calendar mirror | A | Per device switch; each device writes its own "Bello Hub" calendar on that device. If that calendar is stored in iCloud, both devices' calendars show on each: every visit twice. | W | **Done 2026-12-08 (no UI change):** checked: the calendar goes to the default account's source (iCloud for most), so it is shared, not per device; the duplicates came from two "Bello Hub" calendars made before iCloud synced, and from two copies of one visit removed by per-device identifiers. Now `CalendarMirrorChoice` (pure) keeps the calendar holding the oldest event and the writer removes the others before a write; `CalendarEventPlanner.changes` keeps the oldest copy of a visit by creation date (`CalendarEventRecord.createdAt`, the same on every device). A local-only calendar was not chosen: iOS has no local source while iCloud calendars are on, and the calendar is meant to follow her. | `CalendarMirrorChoiceTests`, `CalendarEventPlannerTests.keepsTheOldestCopy`, `CalendarWriteThroughTests` |
| W5 | Alerts dismissed or acted on | A | Most alerts come from synced data or the server and clear on both. In-memory offers (photo, setAside) and per-device stores (`mailbox.undecryptable`) do not. | W | Move dismissals of shared alerts to the vault; leave device-only ones (a key problem on this device) per device. | Two repos: dismissed on A, gone on B. |
| W6 | Time zones | I | The business time zone is the profile's; bookings carry theirs. Screens use the business zone (time-zone notice when the device differs). | none found | Covered by the go-online minimums (business zone set on purpose). | Existing. |
| W7 | Apple Intelligence / OCR | A | Results stay on the device until she saves them. | none | none | none |
| W8 | iPad running the iPhone app | all | Same code path; nothing iPad-specific found. Push registration and Keychain work the same. | none found | Run the smoke plan on an iPad simulator in compatibility mode once. | One UI smoke run. |

### 6.5 Top risks, in order

1. **X1 + X4: two copies of one record and the second device's setup** (data loss of her real settings, wrong page). Read side fixed; the write side and the setup gate are next.
2. **L2: clinical notes edited on two devices** (silent loss of a note).
3. **L1: records sealed with a lost key** (steps 1-3).
4. **X2: random ids for imported bookings and contacts** (duplicate clients; photos and forms on the wrong copy).
5. **S1/S2: send-queue and follow-up decisions per device** (the same message offered to send on both).
6. **S5: a stale queued answer to a booking request** (Accept after Decline).
7. **L3: erase or delete on one device** (no warning about the others).
8. **W4: Apple Calendar mirrored twice**.
