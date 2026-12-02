# App Privacy answers (App Store Connect) and the privacy manifest

What the owner pastes into App Store Connect > App Privacy (no API, docs/14 item 8; OW-05). Re-audited against the code
on `flow/w5-st2` (wave 5 ST-02, 2026-11-27): every callable the app sends (`Managers/Booking/RemoteBookingRepository`,
`Managers/Inbox/RemoteInboxRepository`, `Managers/Account/RemoteAccountDeleter`), the Firebase products it links
(Auth, Core, Messaging only), MetricKit, the mail links of Help, and `BelloHub/SupportFiles/PrivacyInfo.xcprivacy`, which
says the same thing in machine form. If the answers here and the manifest disagree, fix both in one change;
`scripts/check-privacy.sh` fails when the manifest is missing, claims tracking, misses a required-reason API the code
uses, or declares other data types than the list in section 3.

Written true to **the launch build**: iCloud sync of the records is on (docs/02 D2, D102, LP-08), so records live on
the iPhone and in her own iCloud (CloudKit private database), sealed by the app, and inside her iPhone backup. Section 5
records what changed with sync on and why the answers stay the same.

Engineering draft, not legal advice (`LEGAL-REVIEW`, O8).

## 1. The short version

- **Tracking:** No. No advertising, no data broker, no third-party analytics or crash SDK, no IDFA, no
  `AppTrackingTransparency` prompt. The Firebase packages also resolve GoogleAppMeasurement and the Google Ads
  on-device conversion package as dependencies of the SDK, but the app links only FirebaseAuth, FirebaseCore and
  FirebaseMessaging (`project.pbxproj`, three `productName` entries), so neither is in the binary.
- **Health data: not collected.** Health answers, consents, treatment notes and photos live on her iPhone and sync to her
  own iCloud (CloudKit private database, which Bello Hub cannot access), sealed by the app with a key Bello Hub never
  holds (the key is in her iCloud Keychain, D26, D63); with iCloud Backup on they are also inside her iPhone backup,
  still sealed (D2, D102). A
  client's health form reaches the phone as a sealed envelope (HPKE) that the server stores but cannot open, and it is
  deleted as soon as the phone acknowledges it (30 days at most). Apple's definition of "collect" is data that we or
  our partners can access; we cannot, so the answer is "not collected". No voice in v1 (D53).
- **What is collected:** only what runs her account, her booking page, her clients' visits that go through the booking
  site, and push; always linked to her account, never used for tracking, only for App Functionality.

## 2. Answers, data type by data type

App Store Connect asks, for each type: collected? linked to the user? used for tracking? purposes?

| App Store Connect type | Collected | Linked | Tracking | Purpose | What it is in Bello Hub (and where in the code) |
|---|---|---|---|---|---|
| Contact Info · Name | Yes | Yes | No | App Functionality | Her name from Sign in with Apple (Firebase Auth); the display name and business name on her booking page (`publishProfile`); **a client's name** when she books a visit by hand while her page is online and the client has a phone (`registerManualBooking`, D-E: the client gets her own manage link) |
| Contact Info · Email Address | Yes | Yes | No | App Functionality | The e-mail Sign in with Apple gives Firebase Auth (often an Apple relay address), never used for marketing; **a client's e-mail**, optional, in the same `registerManualBooking` call, so the confirmation and reminder reach her |
| Contact Info · Phone Number | Yes | Yes | No | App Functionality | Her **WhatsApp for clients** number, when she sets one (`publishProfile.whatsappE164`, D62-1: the page's "message her" buttons open it); her clients' phones for the actions she takes: a hand-booked visit (`registerManualBooking`), stop online booking for one client, mark or reset a no-show, delete a client's server data (`setOnlineBookingStopped`, `markNoShow`, `deleteClientServerData`; docs/06 class O). Numbers about other people are declared, linked to her account |
| Contact Info · Physical Address | **Yes** | Yes | No | App Functionality | **Her work address**, when she adds one in Booking page > Where you work (`publishProfile.location`: lines, directions, map links). The server shows it on the public page only when she picks "Also on my booking page"; otherwise only to clients with a confirmed visit. New in this audit: the v1 draft said "no address", which stopped being true with the workplace screen |
| Contact Info · Other User Contact Info | No | | | | |
| Health & Fitness · Health | **No** | | | | Sealed on the client's device, opened only on hers; records encrypted on the iPhone (section 1). A hand-booked visit sends the service name she gave it (her own catalog), not a health answer |
| Health & Fitness · Fitness | No | | | | |
| Financial Info (all) | No | | | | No payments in the app (product rule 1); the App Store handles the subscription |
| Location (precise, coarse) | No | | | | Her region is a choice in onboarding (`ensureAccount.countryCode`), not a location reading; the app has no Core Location code |
| Sensitive Info | No | | | | |
| Contacts | No | | | | The contact picker reads the contacts she picks, on the device; the list never leaves the phone (one imported client's name and phone can later go out as a hand-booked visit: that is the Name and Phone rows) |
| User Content · Emails or Text Messages | No | | | | WhatsApp and Messages open with the text ready; the app does not send them |
| User Content · Photos or Videos | No | | | | Treatment photos stay on the iPhone and in her own iCloud (CloudKit private database), encrypted by the app, and inside her iPhone backup, sealed; the page has no profile photo upload in v1 (check before submission if that changes). Saving a finished post to Photos (D143n) is add-only (`NSPhotoLibraryAddUsageDescription`), on the iPhone, when she taps Save: the app reads nothing there and sends nothing |
| User Content · Audio Data | No | | | | No voice in v1 (D53): no microphone access and no microphone purpose string (D83) |
| User Content · Gameplay Content | No | | | | |
| User Content · Customer Support | No | | | | Help's Contact support, Send feedback and Report an accessibility problem open Mail with a subject (the accessibility one also fills in the app version, her iPhone model, iOS version, app language and the accessibility settings in use, which she sees and can edit). Mail sends it, not the app, and it meets Apple's **optional disclosure** criteria (not tracking, not ads, infrequent and optional, she sees what is sent with her own address as the sender, and she chooses to send it each time). Decision ST2-3, section 6 |
| User Content · Other User Content | Yes | Yes | No | App Functionality | Her public booking page (`publishProfile`, `publishAvailability`): services she chose to publish (prices only if she shows them), hours and busy times without any detail, booking rules and policy texts, credentials, the health-form template (questions only), the inbox public key; and the visits she books by hand or changes for a booking-site client (service, add-ons, guests, times: `registerManualBooking`, `moveBookingByOwner`, `updateBookingByOwner`, `closeBookingByOwner`) |
| Browsing History, Search History | No | | | | |
| Identifiers · User ID | Yes | Yes | No | App Functionality | Firebase Auth uid |
| Identifiers · Device ID | Yes | Yes | No | App Functionality | The Firebase Cloud Messaging token (and the Firebase installation id behind it), for push about her bookings (`registerDevice`) |
| Purchases · Purchase History | No | | | | Since D59 her plan is verified on the iPhone with StoreKit 2; no transaction, receipt or plan state is sent to our server. Apple handles the purchase itself |
| Usage Data (all) | No | | | | No analytics |
| Diagnostics · Crash Data, Performance Data, Other | No | | | | No crash SDK (Crashlytics was removed in S0). MetricKit crash and hang reports stay on the iPhone, sanitized (LP-04, `Managers/Diagnostics`); the app never sends them. Help > Send problem reports hands a file to the share sheet, to whoever she picks (optional disclosure, as Customer Support). Reports Apple itself passes to Xcode Organizer from people who chose Share With App Developers are Apple's collection, not the app's |
| Other Data | No | | | | |

### Data her clients give through the web page

The booking page is a website, not the app, so it is outside the App Privacy label. It is covered by the privacy policy
(`legal/`): client name, phone, optional e-mail, booking facts, an optional short note, and sealed envelopes the server
cannot read. Phone numbers are hashed with a server pepper for counters and blocks (`PHONE_HASH_PEPPER`).

## 3. The privacy manifest (`PrivacyInfo.xcprivacy`)

| Key | Value | Why |
|---|---|---|
| `NSPrivacyTracking` | `false` | No tracking of any kind |
| `NSPrivacyTrackingDomains` | empty | No tracking domain is contacted |
| `NSPrivacyCollectedDataTypes` | UserID, Name, EmailAddress, PhoneNumber, PhysicalAddress, OtherUserContent, DeviceID; each linked, not tracking, purpose App Functionality (PurchaseHistory removed by D59; PhysicalAddress added by ST-02) | Same as the table above |
| `NSPrivacyAccessedAPITypes` | `NSPrivacyAccessedAPICategoryUserDefaults`, reason `CA92.1` | The app reads and writes its own settings (`DefaultsKey`, `@AppStorage`); nothing is shared with other apps (no app group; the two `suiteName` uses are a UI-test suite and a preview) |

The list `scripts/check-privacy.sh` compares with the manifest (keep it in step with the table):

<!-- manifest-collected-types: UserID Name EmailAddress PhoneNumber PhysicalAddress OtherUserContent DeviceID -->

Required-reason API categories the app's own code does **not** use (checked with `scripts/check-privacy.sh`, which
fails the build the day one of them appears without a manifest entry; re-checked by hand in ST-02, including the
Diagnostics store, which keeps the day each report arrived inside the report instead of reading file dates):

| Category | Status |
|---|---|
| File timestamp (`creationDate`, `modificationDate`, `attributesOfItem`, `stat`, `getattrlist`) | Not used. The importers read `fileSizeKey` and `contentTypeKey` only, which are not timestamp APIs |
| Disk space (`volumeAvailableCapacity…`, `systemFreeSize`, `statfs`) | Not used |
| System boot time (`systemUptime`, `mach_absolute_time`) | Not used (`ContinuousClock` and `Task.sleep` are not on Apple's list) |
| Active keyboards (`activeInputModes`) | Not used |

Third-party SDKs: Firebase Auth, Firebase Core and Firebase Messaging 13.0.1 (Swift Package Manager) and what they pull
in (FirebaseInstallations, FirebaseCoreInternal, GoogleUtilities, GoogleDataTransport, nanopb, Promises,
gtm-session-fetcher). Each of those ships its own `PrivacyInfo.xcprivacy` in its package (checked in the shared
package cache, 2026-11-27); Xcode merges them into the privacy report of the archive. Before submission, open
**Product > Archive > Generate Privacy Report** and check that the merged report adds nothing that contradicts the table
above (Firebase Messaging and Installations declare the installation ID and FCM token, which is the "Device ID" row).

## 4. Before you submit (human, H14, OW-05)

1. Archive, generate the privacy report, compare with section 2.
2. Enter section 2 in App Store Connect > App Privacy, in this order: Data Collection = Yes; the seven types (Name,
   Email Address, Phone Number, Physical Address, Other User Content, User ID, Device ID); for each "Linked to the
   user" = Yes, "Tracking" = No, purpose = App Functionality.
3. Privacy policy URL: `https://bellohub.app/privacy` (AX-S, D96).
4. If a feature starts sending anything new (a profile photo upload, crash reports, a support chat), update the manifest,
   this file and the policy in the same change.

## 5. iCloud sync on (LP-08, D102)

The label answers do **not** change: CloudKit's private database is her own iCloud, which Bello Hub cannot access, so
it is not "collected" by Apple's definition (ST-02). Only the wording changed (wave 5 ICL, 2026-11-27,
docs/agent-notes/w5-icl.md):

| Where | Before (sync off) | Now (sync on) |
|---|---|---|
| Section 1, Health | "… live on her iPhone, sealed by the app … with iCloud Backup on they are inside her iPhone backup, still sealed. Bello Hub keeps no copy in iCloud while iCloud sync is off (D2, LP-08)." | "… live on her iPhone and sync to her own iCloud (CloudKit private database, which Bello Hub cannot access), sealed by the app … with iCloud Backup on they are also inside her iPhone backup, still sealed (D2, D102)." |
| Section 2, Photos or Videos | "Treatment photos stay on the iPhone, encrypted, and travel only in her iPhone backup, sealed" | "Treatment photos stay on the iPhone and in her own iCloud (CloudKit private database), encrypted by the app, and inside her iPhone backup, sealed" |
| `PrivacyInfo.xcprivacy` comment | "… travels only inside her own iPhone backup, sealed (iCloud sync of the records is off in this build, docs/02 D2)" | "… syncs to her own iCloud (CloudKit private database) and rides her iPhone backup, sealed (docs/02 D2, D102)" |
| docs/store/README.md, App Review notes | "client records stay on this iPhone, encrypted. There is no iCloud copy in this version: records travel only inside the iPhone's own backup." | "client records stay on this iPhone and sync to the user's own private iCloud (CloudKit private database), with health details encrypted by the app. Bello Hub's servers never hold them." |

Not claimed anywhere: that Apple cannot read the iCloud copy. Only the sealed parts (the sensitive tier, docs/06
section 1) are out of Apple's reach; names, contacts and visit times in the CloudKit copy have Apple's standard iCloud
protection (end-to-end only with Advanced Data Protection).

## 6. Decisions of this audit (ST-02, 2026-11-27)

- **ST2-1 Physical Address = collected.** The workplace address goes to the server with every publish once she adds one,
  whatever its visibility; declared, and added to the manifest.
- **ST2-2 Clients' names and e-mails are part of Name and Email Address.** `registerManualBooking` sends them; Apple
  asks per data type, not per person, so no new type, only the descriptions above.
- **ST2-3 Customer Support and Diagnostics stay "not collected"** under Apple's optional-disclosure criteria (feedback
  sent by her own action through Mail or the share sheet, infrequent, optional, seen before sending). Reversible: if
  the owner prefers the conservative label, declare User Content · Customer Support and Diagnostics · Other Diagnostic
  Data (linked, App Functionality) and add `NSPrivacyCollectedDataTypeCustomerSupport` and
  `NSPrivacyCollectedDataTypeOtherDiagnosticData` to the manifest and to the list in section 3.
