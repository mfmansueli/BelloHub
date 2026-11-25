# Audit: Entry, lifecycle and account (ENTRY-ACCOUNT)

Auditor scope: RootView/RootViewModel/RootGate, MainView, AppDelegate + PushEvent/PushService, Welcome, SignIn, Onboarding (all steps + resume), Locked, RecoveryKey (+RestoreKeySheet), More hub, Account (+DeleteAccountSheet), Plan/Paywall, Privacy, ExportAll, Help, Integrations, AISettings, Team, NotificationSettings, LanguageRegion, Personalization. Managers: Session, Account, Subscription, Lock, Vault (KeyManager, RecoveryKeyService, KeychainKeyStore), Permissions, Notifications, Push.
Method: read-only code trace (View -> VM -> Service). Nothing built or run. The coordinator's budget alert shortened this pass; see "Not covered".

## 1. Flow map (short form)

| Screen / element | Destination / effect | Purpose reached? |
|---|---|---|
| Welcome: Sign in with Apple | SessionService.signInWithApple -> RootViewModel.didSignIn -> setup or app (RootViewModel.swift:59-69) | yes (first sign-in only, see 02) |
| Welcome: phone | hidden in Release (FirebaseAuthProvider.swift:17); SignIn screen is reachable only in DEBUG -devLogin | n/a (honest) |
| Onboarding About/Profession/Services/Ready | OnboardingViewModel.finishAsync -> ProfileService.saveOnboarding -> completeSetup (OnboardingViewModel.swift:195-212) | yes on first run; partial after a relaunch (02) |
| Onboarding back on step 1 | signs out with no confirmation (OnboardingView.swift:51-53, RootView.swift:253) | partial |
| Ready: Import clients | ImportClientsView sheet (ReadyStepView.swift:37-41) | yes on first run; fails after a resumed setup (02) |
| Ready: booking link card | static "Ready once you go online" (ReadyStepView.swift:77-93); not a link | partial (spec 1.10 wants link + copy) |
| Locked: Unlock / Use passcode | AppLockService.unlock (LockedView.swift:94-109); both buttons do the same thing | yes / partial (17) |
| Locked: Restore with recovery key | RestoreKeySheet -> RecoveryKeyService.restore -> unlock (LockedView.swift:27-34) | yes when she has the words; dead end otherwise (08) |
| More rows (Services ... Help, Account, Lock now) | every row is a NavigationLink to a real screen (MoreTab.swift:30-82, MoreView.swift) | yes (no dead row) |
| Account: Save / Language and region / copy link | ProfileService.saveProfile; MoreRoute.languageRegion; clipboard | yes |
| Account: Sign out | confirmationDialog -> RootViewModel.signOut (AccountContentView.swift:49-57) | partial (07, 03) |
| Account: Delete account | offer -> export -> confirm (Apple re-auth) -> server -> wipe -> done -> Done = sign out | partial (09) |
| Plan: buy / restore / manage / Terms / Privacy | SubscriptionService (StoreKit) | yes |
| Paywall (NewClient, Import, BookingRequest) | PlanView(mode: .paywall) in a sheet | partial (06) |
| Privacy: lock switch, lock after, hide names, export all, recovery key, legal | AppLockService / NotificationSettingsService / routes / LegalNoticeSheet | yes, with honesty gaps (04, 16, 20) |
| RecoveryKey: reveal / save to Files / print / I saved it | Face ID -> words; ShareLink; printer; date stored | yes |
| ExportAll: prepare / share / start over | DataExportService -> ZIP -> ShareLink | partial (11) |
| NotificationSettings: allow / Settings / 9 switches / quiet hours / reminder time | permission flow works; 4 switches and server-side quiet hours have no effect | partial (05, 15) |
| Integrations: Apple Calendar switch / Settings / Instagram / Import | CalendarIntegrationService; BookingSettings; ImportClients | yes (Google "Coming soon", honest) |
| AISettings | toggles saved to UserDefaults; features deferred (D53, owner decision 2026-10-11) | deferred |
| Team | static "later" (D5) | deferred, honest |
| Help: questions / write to support / feedback | expand rows; mailto | yes, no fallback without Mail (22) |
| Push / local notification tap | AppDelegate posts PushEvent -> PushService.handle -> sync only | **no** (01) |

## 2. Findings (most severe first)

### ENTRY-ACCOUNT-01 · P1 · Tapping any notification never opens the item it is about
Evidence: AppDelegate.swift:57-64 posts `PushEvent(wasOpened: true)` (falls back to `.mailbox` when the payload has no `kind`). PushService.swift:19,92-98 stores `lastEvent` and only syncs. Nothing in the app reads `lastEvent` or `wasOpened` (rg finds no reader), and nothing changes `MainNavigation.selection` from a push. Local notifications carry no userInfo at all: UserNotificationScheduler.swift:20-27 (next visit, birthday, daily summary, reminders ready, records to write) and MailboxService.swift:215-223 ("Health form received"). PushService only listens while the stage is `.app` (RootView.swift:155-176 starts it, and lock or sign-out stops it), so a tap on a cold start or while the app is locked posts to nobody and is lost.
Impact: "New booking request" tapped from the lock screen opens the app wherever she last was (or Home), not the request. "Reminders ready" does not open the list of reminders to send. "Health form received" does not open the client's folder.
Fix: a `PushRoute` (pure: kind + id -> MainTab + AgendaRoute or record route) in Screens/Main/Support. A `PendingNotificationRoute` handle set by AppDelegate (a singleton is allowed, CLAUDE.md §2) that keeps the last tapped event until the stage reaches `.app`. MainView applies it to `MainNavigation` (selection plus a new path per tab). Give every local notification `userInfo` (`kind`, `id`): UserNotificationScheduler, UserNotificationPoster and PlannedNotification.kind. Size M. Dependencies: none (the server already sends kind and id).

### ENTRY-ACCOUNT-02 · P1 · A resumed setup (relaunch mid-onboarding, or a reinstall) opens the app with no vault keys
Evidence: `keyManager.prepare` is called only in RootViewModel.didSignIn (RootViewModel.swift:59-69, the only call site besides UITestSeeding.swift:50). RootViewModel.start (lines 38-45) handles only `hasCompletedSetup == true`. A restored session without setup (app killed during onboarding, or a reinstall: Firebase keeps the user in the Keychain while `setupCompletedUserID` in UserDefaults is gone) goes to `.setup` and then to `.app` with an empty VaultKeyHolder (VaultKeyHolder.swift:40-48 throws `VaultError.locked`). Every sealed write (clients with a sensitive part, records, photos, codec at SwiftDataClientRecordRepository.swift:92) and the publishing source fail until the next cold launch. The `try?` in didSignIn also swallows a Keychain failure. UI tests miss this because the in-memory store is always seeded.
Impact: she closes the app on step 2, comes back, finishes the setup and adds her first client: "could not save". The import offered on Ready fails the same way.
Fix: RootViewModel.start must call `keyManager.prepare(createIfMissing: false)` when the session is signed in without setup. On `.needsRestore`, offer the restore sheet in the setup stage (or route to Locked with restore). Surface prepare errors instead of `try?`. Add a unit test in RootViewModelTests with a fake store and a resumed session. Size S-M. Confidence: confirmed in code; the exact symptom needs a device.

### ENTRY-ACCOUNT-03 · P1 · A second Apple ID on the same iPhone inherits the first professional's clients and records
Evidence: one SwiftData store for the whole app (VaultContainerFactory.swift:21-30, `.standard`), one Keychain seed for the phone (KeychainKeyStore.swift:18-19, account `seed.v1`, not per user). Sign-out keeps both (RootViewModel.swift:82-87). For user B, SessionService.refreshSetupFlag (SessionService.swift:101-107) says "setup not done", and didSignIn then loads A's seed (`prepare` finds it). B's onboarding writes over A's profile in the same vault, and B sees and can decrypt A's clients. If A signs back in, A has to go through setup again (one `setupCompletedUserID`) and overwrites B's profile.
Impact: a salon iPhone shared by two professionals, or a phone handed on after a sign-out: clinical data crosses accounts.
Fix (owner decision on the policy): either one store file and one seed account per uid (VaultContainerFactory `.file(url per uid)`, `KeychainKeyStore(account: "seed.v1.<uid>")`, with a migration of today's single store to the first uid), or block a different uid while a vault exists (offer "export and wipe" first). Size L for per-user vaults, M for the block.

### ENTRY-ACCOUNT-04 · P1 · The app promises an iCloud copy that does not exist (CloudKit is off)
Evidence: `VaultService.live(keyManager:)` is called without `cloudKitContainerID` (AppDependencies.swift:53; VaultService.swift:23-25 says sync stays off until H2). User-facing text still says the data is in her iCloud: `privacy.where.icloud` ("In your iCloud · A private copy"), `more.signOut.confirmMessage` ("Your records stay on this iPhone and in your iCloud"), `account.delete.offer.message`, `help.topic.whereData.answer`, `recoveryKey.done.message`. D2 and docs/06 §4.3 describe a new iPhone restoring through CloudKit.
Impact: she trusts the backup she was shown. A lost phone without an encrypted iTunes or iCloud device backup means every record is lost, and the 12 words restore nothing on a new iPhone.
Fix: either finish H2 and pass `iCloud.com.bellohub` (with the two-iPhone checks of H3), or change the copy now so it says "this iPhone only" until sync is on, and add an export nudge. Size S for the copy (14 localizations), M+ for enabling sync. Dependencies: owner decision, H2/H3.

### ENTRY-ACCOUNT-05 · P2 · Four notification switches and server-side quiet hours do nothing
Evidence: NotificationSettingsContentView.swift:79-86 saves `newBookings`, `cancellations`, `clientCheckIns` and `followUpsDue`, but nothing outside Settings reads them (rg). NotificationPlanner.swift:40-47 reads only birthdays, dailySummary, clientRemindersEnabled and recordsToWrite. Prefs never reach the server: fcmMessage.ts and registerDevice.ts send every booking, cancellation and waitlist push, and quiet hours apply only to local notifications. MailboxService.swift:215 posts "Health form received" regardless of the check-ins switch.
Impact: she turns off "New bookings" and still gets them at 23:00.
Fix: send the relevant prefs and quiet hours with `registerDevice` (locale already travels) and filter in notifyOwner (backend change). Gate the mailbox alert on `clientCheckIns`. Until then, hide the four switches or label them. Size M (web/backend + app).

### ENTRY-ACCOUNT-06 · P2 · The paywall does not continue the action it interrupted
Evidence: PaywallSheet.swift:12-26 has only Close. After a purchase, PlanContentView.swift:143-149 switches the primary button to "Manage subscription". NewClientView.swift:74 and BookingRequestContentView.swift:31 present it with no `onDismiss` retry (only Import retries, ImportClientsFlowView.swift:38). After buying, she must close the sheet and tap Save or Approve again. After a dismiss without buying, nothing tells her the client was not saved.
Fix: `PaywallSheet(onUnlocked:)`. When `SubscriptionService.hasActivePlan` becomes true, show "Continue" (dismiss + retry `persist` / `approve`). On dismiss without a plan, keep the draft and show the limit note. Size S-M.

### ENTRY-ACCOUNT-07 · P2 · Sign-out never unregisters the push token, so her pushes keep coming to this iPhone
Evidence: RootView.swift:186-192 calls `push.clearForSignOut` (PushService.swift:81-87 enqueues `.unregisterDevice`) and then `bookingSync.clearForSignOut`, which wipes the same queue (BookingSyncService.swift:127-131 -> OutboundQueue.swift:77-80). By then the session is already nil, so no ID token is available either. Devices are stored per uid on the server (registerDevice.ts), with no de-duplication across users.
Impact: after sign-out (or when the next professional signs in), "New booking" alerts for the old account still arrive and open the Welcome screen or the other workspace.
Fix: `await push.unregister()` inside RootViewModel.signOut before `session.signOut`, with a short timeout. Server: registerDevice removes the same token from other uids. Size S + backend S.

### ENTRY-ACCOUNT-08 · P2 · Locked with no key and no words: no way out
Evidence: LockedView.swift:56-66 offers only Unlock (which fails again) and Restore. There is no sign out, help, or "start again" on this screen, and StorageUnavailableView.swift:10-16 has no action either.
Impact: iCloud Keychain off and no saved words leaves her stuck on the lock screen forever.
Fix: on `.keyMissing`, add "I don't have my words" with an explanation (docs/06 §4.3: unrecoverable), contact support (mailto), and sign out or start a new workspace after an explicit confirmation. Size S-M. Owner decision on "start over".

### ENTRY-ACCOUNT-09 · P2 · Delete account: the session ends only when she taps Done
Evidence: DeleteAccountSheet.swift:48 disables swipe-dismiss only while deleting. On the done step a swipe calls `send(.cancelled)`, which is ignored in `.done` (AccountDeletionFlow.swift:29-41). `signOut()` runs only from the Done button (AccountViewModel.swift:161-164). If the app is killed on the done screen, the next launch restores the cached Firebase user with no setup flag and no seed, so she lands in onboarding as a deleted account (see 02).
Fix: end the session in `deleteAccountAsync` right after the wipe and show the done screen from Welcome (or as a cover over it). Add `.interactiveDismissDisabled` on done. Size S.

### ENTRY-ACCOUNT-10 · P2 · "Sign in again" errors with no sign-in action (7.11 "Session expired" missing)
Evidence: BookingSyncService+ErrorText.swift:21-24 and PublishStatusText.swift:64-65 tell her to sign in again. No screen detects an invalid session or offers re-authentication. The only path is Account > Sign out > Apple.
Fix: SessionService marks `.expired` on `unauthenticated` from the server. RootGate shows a re-auth sheet (Apple button) that keeps the vault. Size M.

### ENTRY-ACCOUNT-11 · P2 · "Export all my data" is not everything
Evidence: ExportBundleBuilder.swift:123-126 writes clients.csv, appointments.csv, records.csv and summary.pdf (plus photos). Health forms, consents, incidents, session plans, services and products, credentials and message logs are left out, while `export.subtitle` says "Everything in your Bello Hub account". Data portability matters for LGPD/GDPR.
Fix: add healthForms.csv (answers are decrypted on the device), consents, incidents, services.csv and products.csv. Or change the copy. Size M.

### ENTRY-ACCOUNT-12 · P2 · The business time zone cannot be set; the time-zone notice sends her to a screen without it
Evidence: TimeZoneNoticeContent.swift:107-110 opens Language and region. LanguageRegionDraft and LanguageRegionViewModel have no time-zone field, and changing the region keeps the old zone. The only writers are onboarding and "use my iPhone's zone" (TimeZoneNoticeViewModel.swift:64-69).
Fix: a time-zone menu in Language and region (the preset's zones first), saved with the profile so the booking page republishes. Size S-M.

### ENTRY-ACCOUNT-13 · P2 · Client reminder copy suggests automatic WhatsApp sending
Evidence: `notificationSettings.reminders.subtitle` reads "By WhatsApp, before each appointment" and `.time` reads "Sent the day before at". The app only schedules "reminders ready" for her to send by hand (RemindersReady.swift:30-46; automation deferred, D57).
Fix: "Get a reminder to send them (WhatsApp opens with the text)" and "Ready the day before at". Size S (strings).

### ENTRY-ACCOUNT-14 · P2 · Recovery key: no prompt outside More > Privacy
Evidence: the only nudge is the Privacy row subtitle (MoreView.swift:236-239). Nothing appears at the end of setup, on Home, or before sign-out or deletion. Combined with 04, most professionals will never save it.
Fix: a dismissible Home card after the first clients, plus a line on Ready. Size S.

### ENTRY-ACCOUNT-15 · P3 · Account "Phone" row is always "—" for Apple accounts
Evidence: AccountViewModel.swift:59 reads `session.user?.phoneE164`, which is nil for Apple (FirebaseAuthProvider.swift:64). Spec 7.1 lists WhatsApp, e-mail and city fields. Fix: hide the row or show the business WhatsApp number from the profile.

### ENTRY-ACCOUNT-16 · P3 · "Hide names on the lock screen" says notifications, but only changes calendar event titles
Evidence: PrivacyContentView.swift:131-136, CalendarIntegrationService.swift:144 (the only reader). Notifications are always generic. Fix: the copy "Apple Calendar shows 'Bello Hub appointment'".

### ENTRY-ACCOUNT-17 · P3 · "Use passcode" runs the same Face ID prompt
Evidence: LockedView.swift:94-109. Fix: remove the button, or use an LAContext with biometrics disabled.

### ENTRY-ACCOUNT-18 · P3 · Onboarding navigation edges
Evidence: Ready has no back button (OnboardingView.swift:22, `progressPosition` nil). Back on About signs out without confirmation (lines 51-53). Fix: a back button on Ready and a confirmation dialog on exit.

### ENTRY-ACCOUNT-19 · P3 · Plan and paywall do not show "x of 10 used" (HANDOFF adjustment 9)
Evidence: PlanContentView.swift:57-69. RegistrationLimitNote exists and could be reused.

### ENTRY-ACCOUNT-20 · P3 · Privacy: "Export or delete one client's data" is static text, and the lock can be turned off with no Face ID
Evidence: PrivacyContentView.swift:151-152 (no link to Clients). PrivacyViewModel.swift:47-50 (no authentication before disabling the lock).

### ENTRY-ACCOUNT-21 · P3 · Help mailto has no fallback
Evidence: HelpView.swift:98-101; `openURL` fails silently without Mail. Fix: copy the address or show a share sheet.

### ENTRY-ACCOUNT-22 · P3 · Two inconsistent hand-offs
Evidence: the Integrations "Instagram bio link" row opens all of BookingSettings, not ShareLink 6.8 (IntegrationsContentView.swift:99). The AISettings "Record fields" link opens `RecordTemplateView(profile:)` without `services` (AISettingsContentView.swift:144-146), while the same screen opened from More gets them (MoreTab.swift:55).

### ENTRY-ACCOUNT-23 · P3 · Release check
Evidence: `aps-environment` is hard-coded to `development` in SupportFiles/BelloHub.entitlements. Verify that the App Store export signs with `production` (needs a device or archive check).

### Deferred, honest (not counted as bugs)
- Team (TeamView, D5) is static and honest. To make it a non-dead-end: a "Tell us you need this" feedback link.
- AISettings (D53, owner decision 2026-10-11) has working toggles for features that do not exist. Status shows "Not available yet". Keep as decided.
- Google Calendar shows "Coming soon" (H9) and is honest.
- Phone sign-in is hidden in Release (H20) and is honest.

## 3. Completeness improvements (ranked)
1. Notification routing end to end (01): the biggest gain in "every alert leads somewhere" with no backend change.
2. Key and session robustness (02, 08, 09, 10): resume setup safely, a way out of the lock screen, deletion that ends the session, re-auth.
3. Honest data-location copy plus a recovery-key nudge (04, 14), or turning CloudKit on (H2).
4. Paywall continuation (06), so the 11th registration becomes a smooth purchase-and-continue.
5. Notification prefs that actually filter server pushes (05) and honest reminder copy (13).

## 4. Open questions for the owner
- Multiple professionals on one iPhone (03): support them with separate vaults, or block a second Apple ID until the first workspace is exported and wiped?
- CloudKit sync (H2): enable before launch, or ship "this iPhone only" with honest copy?
- Locked without key or words (08): may she start a new workspace (losing the old records) from the lock screen?
- Should notification prefs filter server pushes (needs a backend change and deploy)?

## Not covered (second pass)
- Exhaustive per-element tables for LanguageRegion (region presets, currency, page languages, previews), Personalization (rename, reorder, archive) and ExportAll's error states.
- The StoreKit edge states (pending/Ask to Buy, refund via Transaction.updates while the paywall is open, grace period UI).
- Deep links and universal links: none exist (no `onOpenURL`); not assessed further.
- RecoveryKey screenshot/capture behaviour, print flow, and restore-sheet behaviour on a phone that has a different seed.
- Interface-language switch while sheets are open (routine-a covered it with UI tests; not re-traced).
- DESIGN.md state inventory against these screens.
