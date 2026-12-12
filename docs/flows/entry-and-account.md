# Flow map: Entry, account, plan and privacy

Welcome, Sign in with Apple, the setup, Locked and the other gates of `RootView`, the session over time, Account,
Plan and paywall, account deletion, and Privacy and security with the backup key and Export all. Rulers, legend and
template: [README.md](README.md). Mapped on 2026-11-25 by reading `flow-completeness` at `af6afb8` (after wave 2 and
D66); docs only, nothing built or run. Re-read on `feat/w7a` (2026-12-12, W7): line numbers dropped, the removed
backup key (D203) and the Hide names move (D324) brought in. 1.11 Locked and 7.7 Privacy are being rebuilt by W6
(multi-device) and D325; that lane rewrites their tables. Paths are under `BelloHub/Screens/` unless written in full. Audit ids
(ENTRY-ACCOUNT-nn, HOME-INBOX-nn, CROSS-SYSTEM-nn) point to `docs/review/flow-audit-2026-11-25/`.

Account (7.1) and Plan and paywall (7.3) are mapped element by element in [business-settings.md](business-settings.md);
here only what that map leaves out (the gates, deletion, the paywall as a flow) and links to its rows (SET-07, SET-12).

Audit findings of this area verified as fixed in the current code (not re-reported):
- 🔧 ENTRY-ACCOUNT-01 every notification tap opens its item (7f99c60; see [home-and-alerts.md](home-and-alerts.md)).
- 🔧 ENTRY-ACCOUNT-02 a resumed setup gets its vault keys, or Locked with restore when clients exist (e89f868).
- 🔧 ENTRY-ACCOUNT-03 a second Apple ID meets "This iPhone holds another workspace" (d28d767, D-B).
- 🔧 ENTRY-ACCOUNT-07 sign-out unregisters the push token while the session exists (0222c0e; since w5-busy after
  Welcome is on screen, so the sign-out no longer waits up to 4 s for it); server pruning of
  invalid tokens exists (`firebase/functions/src/push/notifyOwner.ts:16`). Server de-dup across uids 🔧 9624cc3b (wave 5 SV-04: `registerDevice` removes the same token from any other account).
- 🔧 ENTRY-ACCOUNT-08 Locked has "Can't open it?" (support, sign out that keeps the data) (fa7993e).
- 🔧 ENTRY-ACCOUNT-09 deleting the account ends the session at once; the done sheet shows over Welcome (26d24ed).
- 🔧 ENTRY-ACCOUNT-10 the server ending the session brings "Sign in again" over the app (ce4dbaa).
- 🔧 ENTRY-ACCOUNT-04 / 14 no text claims an iCloud copy (347e904); the reminder was removed by D63 (e220fc8). The wording
  about the iPhone backup now says the backup carries the sealed records: PRIV-01 (🔧 5de8acde). D102 (w5-lp8): iCloud
  sync ships on, so the in-app texts now say "this iPhone and your iCloud" (Privacy, Help, deletions, Welcome back).
- 🔧 ENTRY-05 with iCloud (w5-lp8): a new iPhone set up without a backup waits on About you for her records from
  iCloud and offers "Open my workspace" once her profile has arrived (no second workspace).
- 🔧 ENTRY-ACCOUNT-05 / 13 notification switches and quiet-hours copy (b07b872, SET-02).
- 🔧 D61 the free allowance applies to online clients; Approve opens the paywall and approves by itself after a plan
  (602639f server, 42b0ed0 app).
- Lock: five minutes by default, never during the setup (57df4ae); the 12 words are gone (D203).

## Gates

### 1.0 Root gate  (Main/RootView.swift, Main/Support/RootGate.swift, Main/RootViewModel.swift)
Reached from: every launch, every return from the background, sign-in, sign-out, erase.
Purpose: show the one screen that fits the session, the setup, the lock and the owner of the workspace on this iPhone.
Order (pure, `RootGate.stage`): loading → signed out: Welcome (or Sign in in DEBUG) → another owner: Other workspace →
locked: Locked → no setup: Setup → App. Above all of it: `StorageUnavailableView` when the vault cannot open, the
privacy cover when the scene is not active, the "Sign in again" sheet over the app, and the "account deleted" sheet
over Welcome.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Cold launch, set-up workspace | Locked, Face ID by itself (`RootViewModel.start`, `AppLockService.prepareForLaunch`) | yes | ✅ | |
| Cold launch, setup not finished | keys prepared again; Setup resumes at its step (`OnboardingProgressStore`) | yes | 🔧 e89f868 | Missing key + clients: Locked with restore |
| Back after the grace period | Locked (`sceneDidReturn`) | yes | ✅ | Never during the setup (57df4ae). Over the open app in its own window: an open sheet and what she typed are still there after Face ID (w5-axm ee377a47, `LockCoverPresenter`, WCAG 2.2.5) · 🔧 w5-sec2 678c6d54: nothing under the cover takes VoiceOver, a touch, focus or a key; leaving the app from Locked lets the app under it go (built again after Face ID); notifications, calendar and the digest start again on unlock, a tapped notification waits for it (SEC-38, SEC-39, R4-02, R4-03) |
| App switcher, Control Center, Face ID sheet | Privacy cover (the mark) over everything, sheets and keyboard included | yes | 🔧 w5-sec2 678c6d54 | SEC-37: a window of its own shown in `willDeactivate` (`PrivacyCoverPresenter`); before, a sheet reached the snapshot; device check H23 step 13 |
| Vault cannot open | 1.12 Storage unavailable: Try again, Write to support | yes | 🔧 31d284c2 | Try again reopens the vault; the support address is shown too (ENTRY-08) · 🔧 w5-ts6: a Try again that still fails says "Still couldn't open your records", a mail link no app takes "Couldn't open a mail app" (E12, E13) |
| Server refuses her token | "Sign in again" sheet (Apple button, Not now = 15 min) | yes | 🔧 ce4dbaa | 🔧 w5-ts6: "Signed in again" toast once the sheet closes (E14) |
| Another Apple ID signs in | Other workspace | yes | 🔧 d28d767 | |
| Reinstall, or new iPhone without a backup | Setup from zero; About you says welcome back when the server knows the account, where her records are and how to restore; her address is kept | yes | 🔧 451219dd | ENTRY-05; two-iPhone case: device check |
States: loading = plain background (no spinner, first instant only).

### 1.1 Welcome  (Welcome/WelcomeView.swift)
Reached from: first launch, after sign-out, after account deletion (with the done sheet).
Purpose: start or reopen her workspace with one tap.
Next step shown: Sign in with Apple (`Shared/AppleSignIn/AppleSignInSection`) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Sign in with Apple | `SessionService.signInWithApple` → `RootViewModel.didSignIn` → Setup, Other workspace or Locked/App | yes | ✅ | The same button creates and reopens (D44) |
| Use phone number instead | Sign in (phone code) | n/a | ✅ | Shown only where the provider can send codes (`supportsPhoneSignIn`); hidden in Release (H20) |
| Preview cards, tagline | information | yes | ✅ | |
| Account deleted sheet (over Welcome) | Done → Welcome | yes | 🔧 26d24ed | Texts per outcome (`Account/Sheets/AccountDeletedSheet.swift`) |
States: Apple error → inline text under the button; cancel → nothing (`AppleSignInSection`).
Friction: none. Copy issues: none found.

### 1.2-1.10 Setup  (Onboarding/)
Reached from: the first sign-in of an Apple ID on this iPhone (or a resumed setup).
Purpose: a workspace that works today: her name, region, profession and one service, then Home.
Next step shown: Continue on each step; "Go to Home" on Ready (`Onboarding/Steps/ReadyStepView.swift`) - ✅ for the
setup; for the goal the booking-link card says what is left and Home shows "Put my page online" until the page is live (ENTRY-01 ✅ W3 track A, HOME-01 🔧 dddcdb95)
Taps from Welcome to Home: Apple sheet + 3 steps + Ready = about 5 taps when she keeps the suggestions.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| About: name (prefilled from Apple once), business name, WhatsApp for clients with a country code | draft | yes | 🔧 ONB-1 | The region row moved to Where (D115) |
| Where do you see clients?: Country, My place / Home visits / Both, address search, area | draft → booking setup on Go to Home | yes | 🔧 ONB-1 | All optional; Continue always works (D115) |
| Back on About | asks "Use another Apple ID?" / "Use another phone number?", then signs out | yes | 🔧 178b8f0 | ENTRY-07 |
| Profession | draft; tags, words and record fields follow it | yes | ✅ | 🔧 w5-ts6: turning one off that drops its service picks says so, with Undo (E07) |
| Services: six suggestions per profession for her country, the pencil (name, time, price), Add your own | draft | yes | ✅ | 🔧 w8: another country changes only untouched suggestions; says so once, or names the picks it does not offer. No hours step: the starter week goes online as is, flagged in 6.7 (SET-03) · 🔧 w5-ts6: removing her own service (inside its sheet since w8) is a toast with Undo (E10); a refused service keeps the sheet open with a problem toast (E09); W2 (D274): a checked list, one card per category, the pencil over the row's end |
| Ready: readiness checklist (link checked live, where, services, suggested hours, WhatsApp) | each row back to its step; link → Change sheet | yes | 🔧 ONB-1, w5-left | Same list as Booking page (D115); Required / Optional / Check chips until a row is done |
| Ready: Import clients | removed (owner: no import before she knows the app, D42) | - | 🔧 ONB-1 | Import stays in Clients |
| Ready: Go to Home | saves the workspace → App (Home) | yes | ✅ | Error inline: "We could not save your workspace..." with the button still there · 🔧 w5-ts6: also a problem toast with Try again (E11); a WhatsApp number or address that did not reach Booking page is a toast on Home with Open (it was swallowed); Ready announces its title to VoiceOver |
| Ready: Back | Your services | yes | 🔧 178b8f0 | ENTRY-07 |
States: saving (button busy), save error inline (`onb.ready.saveError`); catalog missing → Storage unavailable.
Friction: none in the steps. The setup never asks for the WhatsApp for clients (D62-1 wants it in Business setup;
w3-settings slice) nor offers notifications (ENTRY-02).
Copy issues: none. `onb.ready.title` has no full stop (ENTRY-09, 🔧 5de8acde).

### 1.11 Locked  (Locked/LockedView.swift)
Reached from: cold launch, return after the grace period, More "Lock now", a missing key (`requireRestore`), a Keychain error.
Purpose: open her records with Face ID, and never be stuck.
Next step shown: Unlock with Face ID (also asked by itself once per appearance) - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Unlock with Face ID / Touch ID / passcode | `AppLockService.unlock` | yes | ✅ | |
| Use passcode | removed: the system Face ID sheet offers the passcode | yes | 🔧 e6adb46c | One button, one action (ENTRY-06, ENTRY-ACCOUNT-17) |
| No key (or one that opens none of her records): K4 asks her other device; the same 6 digits on both, Face ID there; "Use spare key" (K14, AutoFill); "I don't have another device" (K22, K23 confirm, a new key) | K5 → app; K20 expired → "Ask again" | yes | 🔧 W6 (D349) | Removal by her other device or "It's not me" there: local drop, Welcome says so once (K21) |
| Can't open it? → Write to support / Sign out | mailto (address also in the text) / sign out keeping the vault | yes | 🔧 fa7993e | 🔧 w5-ts6: the dialog says how many of her changes are not sent yet and that signing out deletes them (E16; Account's sign-out says the same) |
States: not recognized → info notice; key missing or not hers → K4 (Device access). No client data on screen.
Friction: none. Copy issues: none. `locked.title` "Bello Hub is locked" has no full stop (ENTRY-09, 🔧 5de8acde).

### Other workspace  (OtherWorkspace/)
Reached from: sign-in with an Apple ID that is not the owner of this iPhone's workspace (D-B).
Purpose: protect the other professional's records and still let her start.
Next step shown: "Sign in with another Apple ID" / "Erase it and start fresh" (confirmation) - ✅ 🔧 d28d767
States: erase error inline. Friction: the erase keeps the Keychain seed (flow-session ASSUMPTION-3): the new workspace
shares the old 12 words; per-user seeds stay the full fix (noted, not a flow dead end).

### 1.12 Storage unavailable  (Main/StorageUnavailableView.swift)
Reached from: the vault cannot open (also when the profession catalog cannot load in Setup).
Purpose: say nothing was deleted and how to get back.
Next step shown: Try again (reopens the vault) and Write to support with the address - 🔧 31d284c2 ENTRY-08.

### 7.11 Sign in again  (Main/Support/SessionExpiredSheet.swift)
Reached from: the server refusing her token (401) or a refresh that fails for a non-network reason.
Purpose: sign in again without touching the vault. Next step shown: the Apple button - ✅ 🔧 ce4dbaa. "Not now" pauses
it for 15 minutes; the inline "sign in again" errors of sync and publishing point to it.

## Account

### 7.1 Account  (Account/) - see [business-settings.md](business-settings.md) 7.1
Element table there. Sign out: confirmation (kept; flow-lighter inventory lists it as a candidate to drop) → Welcome
at once (keys out of memory, profile forgotten) → push token removed in the background, with her token for that one
call, then the provider signs out; the records stay sealed on this iPhone (🔧 w5-busy).

### 7.1a Delete account  (Account/Sheets/DeleteAccountSheet.swift, Support/AccountDeletionFlow.swift)
Reached from: Account, "Delete account".
Purpose: remove her account, her workspace and every client's data, knowing what goes and keeping a copy if she wants.
Next step shown: offer → "Continue to delete" → "Delete everything?" → Apple button (fresh code, D44) → done over Welcome - ✅
Taps from Home: More, Account, Delete account, Continue to delete, Apple button + Face ID = 5.
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Keep my account (toolbar) | closes, nothing touched | yes | ✅ | |
| Export my data first | Export all (7.8) in a sheet, back to the offer | yes | 🔧 e5f0d567 | PRIV-04 |
| Continue to delete | final confirmation | yes | ✅ | Pure state machine: nothing is touched before the confirmation |
| Apple button / Delete my account | server deletion (token revoked) → wipe → sign-out → done sheet | yes | 🔧 26d24ed | Swipe blocked while deleting and done |
| Plan | with a plan: "Bello Hub Pro is billed by Apple" + Manage subscription | yes | 🔧 831fdfa | ENTRY-03 |
| Her clients' upcoming online visits | the offer step says how many are canceled; the server cancels them and e-mails each client before the cascade | yes | 🔧 21bd4ef + 08969775 | ENTRY-04 (CROSS-SYSTEM-10) |
States: deleting (progress, swipe blocked); error inline with the buttons still there ("Check your connection"); Apple
refusal inline; done outcomes: deleted / deleted without Apple revocation (with the Settings path) / device only (DEBUG
without a server).
Friction: two confirmations plus Apple: right for the most irreversible act (ruler 4).
Copy issues: none beyond ENTRY-03.

### 7.3 Plan and paywall  (Plan/, Shared/Registration/) - see [business-settings.md](business-settings.md) 7.3
The paywall as a flow (D42, D61): every way a client is created meets the same gate.
| Way in | What happens at the 11th | Continues after buying? | Status | Note |
|---|---|---|---|---|
| New client (4.2) | Save opens `PaywallSheet` (`Clients/Form/NewClientView.swift`) | yes since d939ba0 + 0b3c3a1: a plan closes the paywall and the save goes on | 🔧 d939ba0 | SET-07 / CLI-13 (ENTRY-ACCOUNT-06) |
| Import (4.6) | the first rows up to 10 are imported; "Import the other N" behind the paywall | yes: a plan closes the paywall and the rest is imported by itself (d939ba0) | ✅ | |
| Online booking from a new phone | the server holds it "waiting for approval" (flag `holdNewClients`); Approve opens the paywall | yes: approved by itself once a plan is active | 🔧 42b0ed0 | Known limit (D61): bookings before her iPhone synced the 10th are confirmed |
| Known client (same phone) | never held, never counted | n/a | ✅ | D42 (3) |
| Plan screen | Get Pro, Restore, Manage, legal; the welcome after a purchase | yes | ✅ 🔧 D178 | Her count as the status line ("9 of 10 free registrations left") and on the More row (SET-07, d939ba0) |
States: checking / none / active (renews or ends on) / grace ("Payment problem") / payment failed (billing retry: Update payment, no purchase) / refunded (the plans again); pending (Ask to Buy) kept across the screen and a relaunch for a day, and failed notices (🔧 9461b028).
Refund while the paywall is open, billing retry with and without grace, and Ask to Buy approved and declined are
traced against Xcode's local store (`StoreKitSubscriptionProviderTests`, QA-01, w5-qa1): the plan state follows the
store's updates. Not traced: expiry while the paywall is open; a lapsed plan with held online requests (the flag turns
on again at the next count read).

## Privacy and security

### 7.7 Privacy and security  (Privacy/)
Reached from: More, Privacy; Notifications "Open Privacy and security"; Help answers name it.
Purpose: know where her clients' data is, set the lock, export, and read the legal texts.
Next step shown: none by design (a settings page) - ✅
Taps from Home: 2 (More, Privacy).
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Where your data lives: On this iPhone | information | yes | 🔧 5de8acde | "Records, notes and photos, locked with Face ID" (PRIV-05) |
| Where your data lives: In your iCloud | information, the sync state | yes | 🔧 w5-lp8 | D102: the row's subtitle is the iCloud state (up to date, syncing, offline, signed out, full, error, off); a footnote says the copy is sealed by the app with the key in her iCloud Keychain; `ICloudSyncUITests` |
| On Bello Hub servers / Nowhere else | information | yes | ✅ | Matches docs/06 §2 |
| Booking form key (only while unlocked) | information, compare with the page footer | yes | ✅ | |
| Face ID lock switch | `AppLockService.setEnabled` | yes | ✅ | Off without Face ID: reversible, so no confirmation (ruler 4) |
| Lock after (Immediately ... 15 minutes) | grace period | yes | ✅ | Default 5 min |
| Photos stay in Bello Hub | information | yes | ✅ | |
| Names in the calendar | 7.6 iPhone Calendar, where the Hide names switch now lives | yes | 🔧 D324 | The switch left Privacy (D324, D325); earlier PRIV-02, ENTRY-ACCOUNT-16 |
| Export all my data | 7.8 Export all | yes | 🔧 e5f0d567 | PRIV-04 |
| Export or delete one client's data | client picker → that client's Edit (Export data / Delete data) | yes | 🔧 81bfa079 | PRIV-03 |
| How long records are kept | static text | informs | ✅ | |
| Advanced: Replace form key (only while unlocked) | confirmation, then `updateInboxKey(compromised)`; the Form key row shows the new code | yes | 🔧 e53ae9dd | SC-03 (BREACH-PLAN §4); offline and failure lines, nothing changes on a failure |
| Legal: Privacy policy, Terms (+ Impressum in German) | `LegalNoticeSheet` | yes | ✅ | Texts are being rewritten by w3-legal (2026-11 version); the de localization also lists the Impressum (`privacy.legal.impressum`, D105), 🔧 w5-imp 73c1a941 |
States: legal text missing → inline error. Lock now lives in More (and the Home quick access footer): instant, ✅.
Copy issues: none. PRIV-01, PRIV-02 and PRIV-05 fixed (🔧 5de8acde).

### 7.9 Devices and key  (Privacy/Devices/, W6)
Reached from: Privacy and security (K15). Devices (K16): this iPhone first, swipe or the detail (K17) removes another
(K18 confirms; a local drop on that device, D342; toast K19). Spare key row: "Saved to Passwords on …" or "Not
saved"; opens the offer (K11, iOS's Save password sheet). The offer also shows once after the setup (D349e). 🔧 W6
Her device, any screen: a new device's request (K7) after a tapped notice or at the next foreground; same 6 digits,
fresh Face ID, approved (K9) or "It's not me" (K10). 🔧 W6

### 7.8 Export all  (ExportAll/)
Reached from: Privacy; Delete account "Export my data first".
Purpose: everything in her account in one file, made on the iPhone.
Next step shown: Prepare my export → Save or share - ✅
| Element | Leads to | Reaches purpose? | Status | Note |
|---|---|---|---|---|
| Clients / Appointments / Treatment records (fixed) | clients.csv, appointments.csv, records.csv, summary.pdf, plus record_fields, remembered, client_fields, client_field_changes, health_forms, consents, patch_tests, reactions, services, products, credentials, messages | yes | 🔧 e5f0d567 | PRIV-04 |
| Photos switch | photos in folders per client | yes | ✅ | |
| Prepare my export | ZIP in a protected temp file | yes | ✅ | |
| Save or share / Start over | share sheet / discard | yes | ✅ | Deleted when the screen leaves |
States: preparing (button busy); error "Check that your iPhone has space"; ready notice.

## Backlog items

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| ENTRY-01 | Setup, Ready | Ready ends on "Go to Home" and its booking-link card is static text ("Ready once you go online", `Onboarding/Steps/ReadyStepView.swift`): the setup never says that the page is the next step, nor where it is. Needs: the card says what is left (address, WhatsApp for clients) and, after Go to Home, the Home card of HOME-01 takes over | P2 | ✅ track A W3: Ready says "All set to start" and "Your page goes online whenever you choose." over the shared checklist, which names each item left (link, place, services, WhatsApp) and opens its step; Booking page's "On your page" shows the same list (D286) | docs/flows/entry-and-account.md (audit ENTRY-ACCOUNT, Ready row) |
| ENTRY-02 | Notifications permission | The system prompt is offered only on Home when a visit is coming (`Home/Support/HomePending.swift`) or from the Alerts strip; on her first day the first online booking ("New booking request awaiting your approval") arrives without a sound. Needs: offer it when she puts her page online (6.7 Go online / 6.8 Share) with the same text, still never at launch | P2 | 🔧 baabac9a (Share your link and booking page settings offer notifications once the page is live; Home too) | docs/flows/entry-and-account.md |
| ENTRY-03 | Delete account | The delete sheet never mentions the App Store subscription: after deleting she keeps being billed by Apple (App Store guideline 5.1.1(v); audit CROSS-SYSTEM-10 first half; rg "subscription" in Screens/Account is empty). Needs: with a plan, a line "Bello Hub Pro is billed by Apple. Cancel it in your App Store subscriptions" and a Manage subscription button (`SubscriptionService` manage) in the offer step | P1 | 🔧 831fdfa | audit cross-system.md CROSS-SYSTEM-10 |
| ENTRY-04 | Delete account (server) | Deleting the account deletes her clients' future online bookings with no e-mail (`firebase/functions/src/lib/deletion.ts` cascade): clients turn up to a closed door. Needs: before the cascade, send the "cancelled" e-mail to confirmed future bookings; the offer step says how many upcoming online visits will be cancelled | P2 | 🔧 21bd4ef (server: confirmed visits to come canceled and e-mailed before the cascade, `previewAccountDeletion`) + 08969775 (app: the offer step says how many and that each client is e-mailed) | audit cross-system.md CROSS-SYSTEM-10 second half |
| ENTRY-05 | Reinstall / new iPhone without a backup | The setup flags live in UserDefaults (`Managers/Session/SessionService.swift`), so a reinstall or a new iPhone set up without a backup runs the onboarding from zero, as if it were her first day: nothing says her records stay only in her old iPhone or its backup, and what the new setup does to her published profile and address was not traced. Needs: when the server already knows her account (claimed address, registrations), a "Welcome back" step before the setup: "This iPhone has no records yet. Restore your iPhone backup to bring them, or start here" with the profile prefilled from the server; needs a two-iPhone check | P2 | 🔧 451219dd (About you says welcome back for an account the server knows: records on the other iPhone and its backup, how to restore, her link stays hers; the setup keeps her address; the two-iPhone case needs a device check) | docs/flows/journeys.md J5 |
| ENTRY-06 | Locked | "Use passcode" runs the same Face ID prompt as Unlock (`Locked/LockedView.swift`): two buttons, one action (ENTRY-ACCOUNT-17). Needs: remove it (the system offers the passcode after a failed Face ID) or use a passcode-only LAContext | P3 | 🔧 e6adb46c (the duplicate button is gone; the system sheet offers the passcode) | audit entry-account.md ENTRY-ACCOUNT-17 |
| ENTRY-07 | Onboarding | Back on About signs out with no word (`Onboarding/OnboardingView.swift`); Ready has no Back (no progress position) (ENTRY-ACCOUNT-18). Needs: Back on About says "Use another Apple ID?" first; a Back on Ready | P3 | 🔧 178b8f0 | audit entry-account.md ENTRY-ACCOUNT-18 |
| ENTRY-08 | Storage unavailable | "We could not open your records" has no action: no Try again, no Write to support (`Main/StorageUnavailableView.swift`). Needs: Try again (reopen the vault) and the support row of Locked (`SupportContact`) | P3 | 🔧 31d284c2 (Try again reopens the vault; Write to support with the address) | docs/flows/entry-and-account.md |
| ENTRY-09 | Copy | For the copywriter: `onb.permissions.notifications.text` "Names stay hidden on your lock screen if you prefer" (names are never on the lock screen, by rule); `locked.title` and `onb.ready.title` end with a full stop; `account.signOut.subtitle` "You can sign back in any time" (true only with the same Apple ID); `plan.status.none.subtitle` gives no count of what is used (SET-07) | P3 | 🔧 5de8acde (drafts: no "if you prefer", no full stops in the two titles, Sign out says the same account; `plan.status.none.subtitle` is SET-07, w3-settings) | docs/flows/entry-and-account.md |
| PRIV-01 | Privacy, where your data lives | "Not in iCloud / Bello Hub keeps no copy there" (`privacy.where.icloud`) while the vault store is not excluded from the iPhone backup (`Managers/Persistence/VaultContainerFactory.swift`, no `isExcludedFromBackup`): with iCloud Backup on, her sealed records are in her iCloud as part of the iPhone backup, and that is exactly how they reach a new iPhone (Help says so). Needs copy that says both: "No Bello Hub copy in iCloud. Your iPhone backup carries them, sealed; the key is in your iCloud Keychain" (and the same in the legal texts, w3-legal) | P2 | 🔧 5de8acde (app copy: the iPhone backup carries the sealed records; the legal texts are w3-legal's) | docs/flows/entry-and-account.md 7.7 |
| PRIV-02 | Privacy, lock-screen names | "Hide names on the lock screen" says notifications use "A client" (`privacy.hideNames.subtitle`), but notifications never carry names; the only reader is the Apple Calendar mirror (`Screens/Main/MainView.swift`, `CalendarIntegrationService`) (ENTRY-ACCOUNT-16). Needs: "Hide names in Apple Calendar" with the subtitle "Your Bello Hub calendar shows 'Appointment' instead of the client's name", or move the switch to Integrations next to Apple Calendar | P3 | 🔧 5de8acde ("Hide names in Apple Calendar", its only reader) | audit entry-account.md ENTRY-ACCOUNT-16 |
| PRIV-03 | Privacy, client data | "Export or delete one client's data" and "How long records are kept" are static rows (`Privacy/PrivacyContentView.swift`) (ENTRY-ACCOUNT-20): the first names a path she must walk alone. Needs: the row opens the client picker and then that client's Edit (Export data / Delete data) | P3 | 🔧 81bfa079 (row opens the client picker, then that client's Edit) | audit entry-account.md ENTRY-ACCOUNT-20 |
| PRIV-04 | Export all | "Everything in your Bello Hub account" (`export.subtitle`) but the ZIP holds clients.csv, appointments.csv, records.csv, summary.pdf and photos only (`Models/Export/ExportBundleBuilder.swift`): health forms, consents, patch tests, incidents, services, products, credentials and the message log are left out (ENTRY-ACCOUNT-11; D62-3 completed the one-client export, not this one). It is also the "export first" step of account deletion. Needs: the missing tables (health answers decrypted on the iPhone) or honest copy | P2 | 🔧 e5f0d567 (Export all adds health forms, consents, patch tests, reactions, services, products, credentials and messages; signatures and scans stay out, as the one-client export; the subtitle says what it holds) | audit entry-account.md ENTRY-ACCOUNT-11 |
| PRIV-05 | Privacy copy | `privacy.where.phone.subtitle` lists "recordings", which v1 does not make (voice notes deferred, D53; AI switches hidden, D62-11). Needs: "Records, notes and photos, locked with Face ID" | P3 | 🔧 5de8acde ("Records, notes and photos, locked with Face ID") | docs/flows/entry-and-account.md 7.7 |

Linked, tracked elsewhere: SET-07 / CLI-13 (paywall continues the save), SET-12 (business time zone, ENTRY-ACCOUNT-12),
SET-17 and SET-19 (ENTRY-ACCOUNT-22), SET-20 (Help mailto, ENTRY-ACCOUNT-21), COPY-03.

## Not covered
- StoreKit edge states end to end against the real store (🔧 9461b028 covers the states with the scripted store: pending,
  billing retry, refund; still to check in Xcode's StoreKit Transaction Manager or on a device: a refund through
  `Transaction.updates` while the paywall is open, a lapsed plan with held online requests); Sign in with Apple in production (key H22) and the phone path (DEBUG only).
- What a second setup of the same Apple ID (reinstall, new iPhone without a backup) does to her published profile,
  her address and the server count: needs a two-iPhone check (ENTRY-05; 🔧 451219dd says welcome back and keeps her
  address; the old page stays online until she goes online from the new iPhone, which then publishes its own profile).
- 🔧 w5-st2 ENTRY-ACCOUNT-23: `aps-environment` is `$(APS_ENVIRONMENT)`, production outside Debug, checked by
  `scripts/check-project-settings.sh` (confirm on the R6 archive with `codesign -d --entitlements`). Still open: the legal
  texts' content (w3-legal).
- Visual checks (Dynamic Type, dark mode, VoiceOver order, Arabic layout): nothing was run.
