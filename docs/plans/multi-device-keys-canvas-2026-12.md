# Multi-device step 6: her keys on a new iPhone (canvas, 2026-12-10)

Canvas: `design/prototype/aparelhos-chaves-2026-12/index.html` (branch `design/multi-device-keys-canvas`). It is
waiting for the owner. Nothing is built.

It replaces the 12-word phrase (removed in D203) with the direction the owner approved on 2026-12-07 (memory "Simpler
recovery"; docs/plans/multi-device-2026-12.md, risk L1, "steps 1-3"):

1. **iCloud Keychain carries the vault seed.** This is how it works today (docs/06 §4.2). It needs no step from her.
2. **Approve a new iPhone from one she already uses.** She checks a 6-digit number and approves with Face ID.
3. **An optional recovery key in Apple's Passwords app.** It is saved with one tap and used with one tap through AutoFill.

The base is the last approved canvas (`formularios-fluxos-2026-12`, worktree w36-forms-canvas): the same CSS, icons,
phone frames and flow-map script. The flow map is at the top. All UI copy is a **pt-BR draft**: the
`bellohub-copywriter` and `bellohub-translator` passes come before any build.

## Screens (23, codes K1 to K23)

| Group | Codes | What it shows |
|---|---|---|
| 1. New iPhone, happy path | K1 sign in (unchanged), K2 restoring your data, K3 all here | The key is already in iCloud Keychain, so she sees no security step. K2 shows progress and has "Open now" so she doesn't have to wait. |
| 2. New iPhone, no key | K4 approve on your other iPhone, K5 approved | K4 replaces today's Locked "No key on this iPhone". It shows the number big, lists the devices that can approve, and offers "Use recovery key" and "I don't have another device". If the Keychain key arrives first, K4 moves on by itself. |
| 3. The iPhone she already uses | K6 lock-screen notice, K7 request sheet, K8 Face ID (system), K9 approved, K10 refused | The notice names the event only (D67, generic push). K7 shows the device, how it signed in, and the number to compare. "It's not me" refuses the request and signs that device out in one tap. |
| 4. Recovery key (optional) | K11 offer, K12 iOS "Save password?" sheet, K13 saved, K14 use it on the new iPhone (AutoFill over the system keyboard) | K11 is offered once and can be skipped. Nothing to write down. |
| 5. Settings | K15 Privacy and security with a new "Devices and key" section, K16 devices (swipe to remove), K17 device detail (Find My link), K18 native confirmation, K19 removed | The device list comes from the server. |
| 6. Edge cases | K20 the number expired, K21 not approved (new iPhone), K22 no device and no key (the honest screen), K23 "Start with a new key?" | K22 lists what stays: the booking page, bookings and requests, and the Pro plan. Records, health answers, consents, notes and photos stay sealed in her iCloud and open again if the key turns up. She can always go on (today's "Continue without them", D201). K23 is the one confirmation on the whole path, because it is the only step that can't be undone. |

How it works (also on the canvas, "Como funciona por dentro"):

- **The approval number is for comparing, not a secret.** The new iPhone makes a temporary X25519 key pair and posts
  its public key in a request. Both iPhones compute the 6 digits from `requestId` and that public key, so a key
  swapped in the middle shows a different number on the old iPhone.
  - She never types it. The digits are grouped (482 913) and there is no field, so it doesn't look like the 6-digit SMS
    sign-in code.
  - After Face ID, the old iPhone seals the seed to that public key (HPKE, the suite of docs/06 §3.1). The server
    relays an envelope it cannot open.
  - The new iPhone keeps the seed only if it opens her existing records (`VaultKeyChecking`) and matches the
    account's seed fingerprint (plan option A).
- **The Passwords item travels with the same iCloud Keychain.** It helps in three cases:
  - the seed item was replaced (incident F1);
  - she has Passwords on a Mac or iPad;
  - she keeps it in another password app.

  It does not help if she loses her Apple Account and has the key nowhere else. The canvas says so.
- **Removing a device doesn't take the key back.** It signs the device out, stops its pushes, and erases its local copy
  the next time it opens. For a lost iPhone, the Find My app locks or erases the iPhone itself, so K17 links to it.

## Open questions for the owner (5)

1. **What the recovery key is and where it lives.** Recommended: the key *is* the vault seed, written as a long code
   and saved as a password for bellohub.app. No copy goes anywhere else, so nothing new leaves her devices.
   - Alternative: a random key that unlocks a sealed copy of the seed kept on our server. The server can't read that
     copy, and the key can be changed later. But it is one more copy of something sealed on our servers.
2. **Passwords only, or a way out of Apple too?** As drawn, the key lives only in Passwords. She can share or export it
   from the Passwords app herself. Do we add "Copy" or "Print", for someone who wants it outside Apple? Recommended:
   no, because it brings back the paper ceremony.
3. **What "Remove device" promises.** As drawn: signed out, no more notices, its copy erased when it opens again,
   plus Find My for a lost iPhone. It does not change the vault key. Changing it would mean sealing every record again
   (heavy, and the lost iPhone may already hold the key). Recommended: accept this, and say it plainly in the
   confirmation.
4. **The approval window.** As drawn: a number lasts 10 minutes, any of her signed-in devices can approve (an iPad
   running the iPhone app too), and "It's not me" signs the device out at once with no second question. Keep these?
5. **When to offer the recovery key.** As drawn: once at the end of the setup (K11), then only in Settings (K16).
   Alternative: never in the setup (the first run stays free of any security step), and offer it once after her first
   records exist, when there is something to protect.

## What the build would touch

- **Server (firebase/functions, rules, emulator tests):**
  - Key requests: create, read the pending one, answer with an envelope or a refusal; a 10-minute TTL; rate limits per
    account and per IP.
  - A generic push "A new iPhone wants to open your records" (no data).
  - The device list: model name, first sign-in and last use, added to `registerDevice`; `removeDevice` (revoke the
    session and the token).
  - The account's seed fingerprint (option A of the multi-device plan).
  - Security review and a BREACH-PLAN update for the new transfer path (plan option B says so).
- **Managers:**
  - `KeyManager` / `KeychainKeyStore`: import a seed from an envelope, compute the fingerprint, write the recovery
    code.
  - A new `DeviceApprovalService`, with a `DeviceApprovalRepository` protocol and a remote implementation: request,
    poll or listen, approve, refuse, expiry.
  - A `RecoveryKeyManager` that saves through the iOS AutoFill password save and reads through AutoFill. Check which
    API still shows the sheet on iOS 26. It needs `webcredentials:bellohub.app` in the entitlements and in
    apple-app-site-association (web/).
  - `AppLockService` / `UnlockFailure.keyMissing` route to K4. A restore-progress source for K2.
  - The device list in a `DevicesService` or in `SessionService`.
- **Screens:**
  - `Screens/Locked/`, or a new `Screens/DeviceAccess/`: K4, K5, K14, K20 to K23.
  - `Screens/Shared/DeviceApproval/`: K7 to K10, presented from MainView on push or foreground through a
    `Notification.Name`.
  - `Screens/Privacy/Devices/`: K15 to K19.
  - The onboarding ready step: K11, K13.
  - The RootView gate: K2, K3.
- **Copy and docs:**
  - New strings in 14 localizations through the copywriter and translator agents.
  - docs/06 §4.2 and §4.3 (scenarios table), D-rows in docs/02, DESIGN.md (screen inventory), the flow map in
    docs/flows/.
- **Tests:**
  - Known-answer test for the 6-digit derivation.
  - Two `KeyManager`s exchanging a seed through HPKE.
  - Expiry, refusal, a mismatched fingerprint, a seed that opens none of her records.
  - Emulator tests for the requests and rules.
  - UI tests per flow, with launch arguments such as `-uiDeviceApproval`.

## Approved 2026-12-10
The owner approved the canvas (https://claude.ai/artifact/Kzu3R8M1m28REvThPdfSTq) after asking whether the recovery key is mandatory (answer: no, optional, offered once). The five open questions take the recommended answers: (1) the recovery key is the vault key itself saved as a password, no server copy; (2) Passwords only, no Copy/Print; (3) "Remove device" signs it out of the account, stops its notices and erases its copy of the records when it next opens; locking or erasing the phone stays with Apple's Find My; (4) a 10-minute number, any of her devices approves, "It's not me" signs the new device out; (5) the key is offered once at the end of setup and then only in Settings; "Not now" never asks again. Next: record these as D-rows on the build branch, then the copywriter and translator pass on the canvas copy, then build MD step 6.
