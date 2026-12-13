# 06 · Privacy and security

This is the most important document after the product rules. Privacy here is **architecture, not policy text**: the server is built so that it cannot read clinical data. Implement exactly what this file says; where it says "verify", write the result in `docs/PROGRESS.md`.

*Legal notes in §9 are engineering guidance, not legal advice. Everything marked `LEGAL-REVIEW` needs a data-protection lawyer before real professionals use the product (O8).*

---

## 1. Data classes

| Class | Examples | Where it may live | Rule |
|---|---|---|---|
| **S · Sensitive** | health answers, consent records (status and the photo of the signed paper), treatment notes, allergies, sensitivities, incident details, photos, audio, transcripts, client habits, private notes | iPhone vault, encrypted by the app (D26); her private iCloud through CloudKit sync (D2, D102: on at launch), sealed by the app before it leaves the iPhone (§4.5); her iPhone backup (a computer or iCloud Backup), which carries the vault sealed. In transit from a client: **sealed envelope** only | Never readable by any server, log, analytics, notification, email, WhatsApp text, crash report or third party |
| **O · Operational** | client name, phone, optional email, service, time, status, policy values, availability, busy blocks, push tokens | Firestore/Functions (D3), iPhone | Minimum necessary; deleted per D30; no PII in logs |
| **P · Public** | business name, bio, photo, city, public credentials, services the professional chose to publish, rules text, inbox **public** key | Firestore `publicProfiles`, the web page | Only what she publishes |

If you are unsure which class a field is, treat it as S.

**Home visits (D116).** Her `visitMode`, `serviceArea` and `city` are P (she publishes them). A booking's `atClientHome` is O on the server (the booking needs it) and S on the iPhone (`Appointment.atClientHome` is sealed in the vault: it says where a client is seen). **The client's address (D236) is S end to end**: the booking page asks for it only for a home visit, keeps it in memory (and in that browser's localStorage only when she ticks "Remember on this device", off by default), and sends it sealed as an `address` envelope (§3.4) after the booking exists; it is never in the booking, the server's documents, the e-mail, the calendar entry (no LOCATION for a home visit) or a push. On the iPhone it is filed on that visit only, sealed in the vault (`Appointment.visitAddress`), never on the client's record; "Open in Maps" hands the address text to the map app she picks, nothing is looked up before she taps. "Home visit" never appears in a lock-screen push, a widget or a toast.

## 2. What each party can see

| | Professional | Client | Bello servers | Apple (iCloud) | Third parties |
|---|---|---|---|---|---|
| Her records, photos, health, notes | ✔ | only what she sends (an export when the client asks); the portal is hidden in v1 (D62-5) | ✘ never | her CloudKit copy (D102) and, with iCloud Backup, her iPhone backup: both hold the sensitive part sealed by the app with a key Apple does not have (§4.5) | ✘ |
| Client's health form (while in transit) | after import | ✔ (her own input) | opaque envelope, size and timing | ✘ | ✘ |
| Booking facts (name, phone, time, service) | ✔ | ✔ own | ✔ (operational need) | ✘ | email/SMS provider sees the code/message content they deliver (no clinical content) |
| Voice and transcript | ✔ | ✘ | ✘ | ✘ (audio discarded) | ✘ (on-device AI) |
| Her Bello Hub Pro purchase (D59) | ✔ | ✘ | ✘ (verified on the iPhone; no transaction, receipt or plan state is sent) | Apple handles the purchase | ✘ |

## 3. The sealed mailbox (client → professional)

Goal: a client fills in a health form in her browser; **only the professional's iPhone** can read it; the server stores an opaque blob for the shortest possible time.

### 3.1 Cryptographic suite (do not change without a recorded decision)

- **HPKE** (RFC 9180), mode **base**, KEM **DHKEM(X25519, HKDF-SHA256)** (id `0x0020`), KDF **HKDF-SHA256** (`0x0001`), AEAD **ChaCha20-Poly1305** (`0x0003`).
- iPhone: `CryptoKit` `HPKE` with `HPKE.Ciphersuite(kem: .Curve25519_HKDF_SHA256, kdf: .HKDF_SHA256, aead: .chaChaPoly)`; the iPhone uses `HPKE.Recipient` to open (and `HPKE.Sender` in tests).
- Browser: **`hpke-js`** (`@hpke/core` + `@hpke/dhkem-x25519` + `@hpke/chacha20poly1305`), exact versions pinned, **bundled into our own JS** (no CDN at runtime), covered by SRI/CSP. No custom crypto anywhere.
- `info` = UTF-8 `bellohub/inbox/v1`.
- AAD = UTF-8 `bellohub/v1|<kind>|<itemId>|<keyId>`. This binds the ciphertext to its kind, its item id and the key, so the server cannot swap or replay envelopes.
- Plaintext is padded to a multiple of 1 KiB (a `_pad` field in the JSON) for `intake`, and to 16 KiB for `checkin` with a photo and for `avatar`, to blur sizes.
- Post-quantum: if CryptoKit and `hpke-js` both ship a hybrid KEM (e.g. X-Wing) when you reach S12, record it as a proposal in `PROGRESS.md`; do not change the suite unilaterally.

### 3.2 Keys

- The professional has an **inbox key pair** (X25519) derived from her recovery seed (§4). Public key: `inboxKey = { keyId, alg: "hpke-v1", pub: <base64url 32 bytes> }` where `keyId = base64url(SHA-256(pub)[0..<8])`.
- She publishes it to `publicProfiles/{slug}.inboxKey` and to `accounts/{uid}.inboxKeyring` (list of current and previous key ids). On rotation, old private keys (derived by generation, §4) stay available to decrypt items still in the mailbox.
- **Public-key integrity.** The app checks on **every launch and every publish** that the key served by the server equals the key it derived; if not, it republishes and shows an alert ("Your booking form key was changed. If you did not do this, contact support"). Writes to `inboxKey` are allowed only by the authenticated owner (rules) and are logged without values. The Privacy screen shows a short **fingerprint** of the key (first 8 bytes in 4 groups) so she can compare it with what the page reports (Stage S12 nice-to-have; the key id is already in the page footer).

### 3.3 Envelope (what the server stores)

```json
{
  "v": 1,
  "suite": "hpke-x25519-hkdf-sha256-chacha20poly1305",
  "keyId": "Qx9fT2mA7Hk",
  "kind": "intake",
  "itemId": "3f2a…uuidv4 generated in the browser",
  "enc": "<base64url encapsulated key, 32 bytes>",
  "ct": "<base64url ciphertext || 16-byte tag>"
}
```

Server-side metadata next to it: `ownerUid`, `bookingId`, `createdAt`, `expiresAt`, `sizeBytes`, `kind`. Nothing else.

### 3.4 Payload kinds (UTF-8 JSON before sealing)

- `intake` (≤ 256 KB): `{schema:2, bookingId, localeId, formVersion, answers:{<questionKey>:<value>}, isForMinor, minorName?, submittedAt, _pad}`. D55: no consent block, no signature, no guardian name; consents are the professional's own business; the app only records their status. (Schema 1, before D55, also carried `clientName`, `guardianName`, `consent{…}` and `signaturePng`; the app still opens one if a browser sealed it before the change.)
- `checkin` (≤ 3 MB, stored in Cloud Storage when > 200 KB): `{schema:1, bookingId, feeling:"good"|"okay"|"irritated"|"reaction", note?, photoJpeg?:<base64 ≤ 1.5 MB>, submittedAt, _pad}`
- `datarequest` (≤ 8 KB): `{schema:1, request:"copy"|"delete", name, phone, note?, submittedAt, _pad}`
- `avatar` (D177; ≤ 192 KB plaintext, so the envelope stays under 200 KB and always in Firestore, never in Storage): `{schema:1, bookingId, photoJpeg:<base64 of a 400×400 px JPEG, ≤ 120 KB>, submittedAt, _pad}`, padded to 16 KiB like `checkin` with a photo. The client's own photo of herself, offered after she booked (Bk-8, and Bk-10 for a verified request). The page draws the centre square in a canvas and re-encodes it, then removes every JPEG application segment (EXIF, XMP, colour profile) and comment, so no place, device or date goes with it. Only through a booking's personal link, only for a booking that is `confirmed` or `pendingApproval`, and at most 2 per booking ever (a count on the booking, `avatarItems`, that does not drop when the app collects them). The push for it is a silent wake only (`content-available`, no alert, no `alerted`, whatever her choices): a photo is not worth a ring (D67). The page remembers on that device that a photo was sent (`localStorage` `bh.photoSent.<first 12 hex of SHA-256 of her slug>` = "1") and does not ask when the app's link carries `f=1` (she already has a photo of this client); never the client's name, phone or photo.
- `address` (D236; ≤ 4 KiB, padded to 1 KiB): `{schema:1, bookingId, address:{country, street, extra?, area?, city, postal?, directions?}, submittedAt, _pad}`. Accepted by `submitSealed` only through the manage link of a booking with `atClientHome` that is still pending or confirmed; the push is silent (`content-available`, no alert). The app checks that `bookingId` is the item's (SEC-03), files it on that booking's visit (a newer `submittedAt` wins) and leaves the item on the server until the visit is on the iPhone.

Question keys and answer value types are defined by the professional's `FormTemplates` version; the web app receives the template (questions, localized labels) from `publicProfiles` and the app validates answers on import against the same version.

### 3.5 Flow

1. **Browser:** loads the page (client has the personal link `…/m/{token}`), fetches the template and `inboxKey`, collects answers in memory only (never `localStorage`, `sessionStorage`, URL, or analytics), builds the payload, seals it, submits `{token, envelope}` to the function `submitSealed`.
2. **Function:** verifies the App Check token, the manage token (hash lookup), the booking state, kind and size limits, and a rate limit (5 per booking per hour, 20 per IP per hour); writes the envelope to `inbox/{uid}/items/{itemId}` (or Storage + metadata for large ones) with `expiresAt = now + 30 days`; sends an FCM push that wakes the app (`content-available`) and shows a generic alert naming the event only ("Something new from a client": no name, no service, nothing from the envelope; D67), held by her quiet hours. A client's photo (`avatar`, D177) only wakes the app, with no alert. Returns `{ok:true}`. Logs: ids and sizes only.
3. **iPhone:** `MailboxService.sync()` runs on push, on foreground, and on pull-to-refresh in `Notifications`. For each item: download → find the private key by `keyId` → open → validate the schema → `ClientRecordRepository.importIntake(_, itemID:)` in one transaction (idempotent by `itemId`) → `acknowledgeMailboxItem(itemID)`. Then it raises a normal alert "A client sent her health form" (no name on the lock screen) only if the server's alert for that item was not shown, so one item never rings twice (D67). An `avatar` item (D177) never rings and never shows in Alerts: its JPEG is checked (ImageIO: a JPEG, at most 1024 px a side, ≤ 120 KB), matched to the client through the item's own `bookingId` like a form (SEC-03, a sure match only), and then either set as the client's photo through the avatar pipeline (`AvatarPhotoService`, PHOTO-1) and acknowledged, or, when she already has a photo, kept in memory as an offer on her record until the professional answers (only then acknowledged). The ids of photo items already applied or answered are kept (ids only), so a lost acknowledgement never applies one twice. One that does not open or read is acknowledged quietly.
4. **Function:** on acknowledge, deletes the item (and Storage object) immediately; a scheduled job deletes anything past `expiresAt`.
5. **Failure handling:** decrypt or schema failure → keep a local `undecryptable` record (id and time only), alert "A form could not be opened. Ask the client to send it again", leave the server item until TTL. App crash between import and acknowledge → next sync sees the id already imported, skips the import and acknowledges.
6. **Client feedback:** after submit, the page shows exactly: "Your answers were sealed and sent. Only Maria can read them. You will not be asked again for 12 months." (localized, with the professional's first name).

### 3.6 What the server learns

That a given booking has a sealed form, its size class and time. State this honestly in the privacy policy (`LEGAL-REVIEW`). It does not learn any answer.

### 3.7 A returning client's health form link: no previous answers by link (W9, D253, decided option 3)

**Decided 2026-12-10: option (3).** The link of a client who gave a health form before opens an empty form that asks
what changed since last time (the server learns only a flag, `update`, on the link: no date, no answer); the last
answers are shown and confirmed only in person through "Update here" (D252). Nothing clinical leaves the iPhone. The
analysis that led there stays below. The approved canvas (W9) shows a returning client's
health form link opening with her last answers in place. Any version of that sends the client's earlier health answers
**out** of the iPhone, which sections 1 to 3 do not allow today: clinical data lives only in the vault and arrives only
through the inbound sealed mailbox. Today the prefill exists only in person ("Update here", D252: the client answers on
the professional's iPhone in client mode; nothing leaves it). The design and options are in forms-link-contract.md 9.1.

Threat model, in short: a link is a bearer credential. Whoever holds the address (the client, anyone she forwards it
to, a WhatsApp or iCloud chat backup, which keep the whole URL with its fragment; an SMS carrier or the app behind the
share sheet) can open what it unlocks, for as long as it lives (30 days, or until answered). The server holding only
AES-256-GCM ciphertext without the key protects against the server, not against the address.

Options for the owner:

1. **Key in the address's fragment** (`#k=…`): one tap for the client; the address alone opens the previous answers,
   so every copy of the message is a copy of the clinical data for up to 30 days.
2. **Key shown separately**: the link opens the form, and a short code she gives the client another way (said aloud,
   a second message) opens the previous answers. Splits the credential, but a second message in the same chat (and its
   backup) puts both halves together again; adds a step for the client.
3. **No prefill by link** (chosen): the link opens an empty form that asks only "what changed since
   last time"; the last answers are shown and confirmed only in person, through "Update here" (D252). Nothing clinical
   leaves the iPhone.

## 4. The vault and her key

### 4.1 Key hierarchy (D22, D26)

```
entropy E (128 bits, SecRandomCopyBytes)   // the seed, in her iCloud Keychain
   │
   └─ masterKey = HKDF-SHA256(ikm: E, salt: "bellohub.v1", info: "master", L=32)
        ├─ vaultKey   = HKDF-SHA256(ikm: masterKey, salt: ∅, info: "bellohub/vault/aes256gcm/v1", L=32)   // field and photo encryption
        └─ inboxSeed_g = HKDF-SHA256(ikm: masterKey, salt: ∅, info: "bellohub/inbox/x25519/v1/g<g>", L=32) // g = 1, 2, … generation
              └─ X25519 private key (rawRepresentation = inboxSeed_g) → public key → keyId
```

- No 12-word phrase (D203, 2026-12-07): the BIP-39 encoding, its word list and every screen that showed or asked for the words were removed before any build shipped.
- Add **known-answer tests**: fixed `E` → expected `masterKey`, `vaultKey`, `inboxSeed_1`, public key, `keyId` (hard-code the values after the first run and never change them without a migration).
- Everything derived is recomputable from the seed. Nothing else is needed to recover.

### 4.2 Storage on the iPhone

- The free-registration count (D59) is a separate Keychain item: service `app.bellohub.registrations`, account
  `count.v1`, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, **not** synchronizable; it holds a number only and
  survives deleting the app on that iPhone. It is not part of the vault and is not cleared by deleting the account.
- On first launch (before the first sensitive write) generate `E` and store it in the **iCloud Keychain**: `kSecClassGenericPassword`, service `app.bellohub.keys`, account `seed.v1`, `kSecAttrSynchronizable = true`, `kSecAttrAccessible = kSecAttrAccessibleAfterFirstUnlock`. Cache derived keys in memory only; clear them when the app locks.
- **Nothing to save or write down (D63, D203).** The seed is synchronizable in her iCloud Keychain, so the common cases (a new iPhone with the same Apple Account, a restored iPhone backup) open the records by themselves. The app keeps no backup words, no "saved" status, and never asks her to save anything.
- The Locked screen, when this iPhone has no key (`UnlockFailure.keyMissing`), keeps Unlock as the only way in: it reads the Keychain again, and the key usually arrives on its own ("Check that iCloud Keychain is on, with the same Apple Account, then try again").
- When this iPhone has a key that opens none of her records (`UnlockFailure.keyMismatch`, D201), the same applies, plus "Continue without them" after Face ID (the records it cannot open stay sealed in the vault, untouched, and are left out of her lists). Every way into the app (unlock, launch with the lock off, sign-in, the end of the setup) asks `VaultKeyChecking` first, and the key leaves memory again. A first sign-in creates a key only while the vault holds no client: on her second iPhone her records can arrive from iCloud before her key arrives from iCloud Keychain (owner's iPhone 15 Pro, 2026-12-07).

### 4.3 Loss and restore scenarios

| Scenario | What happens |
|---|---|
| New iPhone, same Apple ID, iCloud Keychain on | Seed arrives with Keychain; records arrive from her CloudKit copy (D102) even with no backup, or with her iPhone backup or transfer; nothing to type. On a setup with no records, About you waits for them and offers "Open my workspace" once her profile has arrived. |
| New iPhone, iCloud Keychain **off** or Apple ID changed | Records stay sealed and Locked waits for her key. Planned (multi-device step 6, D340-D348, §4.6): approval from a device she already uses, and an optional recovery key in Apple's Passwords app; the server part is built and ships with the W6 app. Until then, without her key the data is **unrecoverable by design**; "Continue without them" lets her work on with this iPhone's key. |
| No key from iCloud Keychain and no other iPhone | Unrecoverable. Bello cannot help; said plainly but calmly in Help ("Bello Hub never sees this key and cannot recover it"), never as a warning in the everyday path (D61). |
| She rotates the inbox key (Privacy > Advanced > Replace form key, marked as a compromise, D51) | New generation `g+1` becomes current after the server took it; the generation number is a second Keychain item next to the seed (`seed.v1.inboxGeneration`, same sync), so a new iPhone publishes the same key; old generations stay for pending items; a page serving a later generation of hers is adopted before the first publish. |
| Advanced Data Protection on/off | Works either way; recommend ADP in `Privacy` help text as optional. |

### 4.4 At-rest protections on the device

- Store files with `NSFileProtectionComplete` (`completeUntilFirstUserAuthentication` for the SwiftData store, which must stay available to background sync; verify and record the choice).
- Face ID/passcode lock with a configurable grace period (0, 30 s, 1, 5 or 15 min; default 5 min, a choice she stored is kept); a cold launch of a set-up workspace always locks and Face ID starts by itself on the Locked screen. No time lock during the onboarding (no client exists yet; the setup keeps its keys); a lock there only means the key is missing or the Keychain did not answer. Content hidden in the app switcher; "Locked" screen shows no client data.
- **The app switcher and every inactive moment** (Control Center, a notification pull, the Face ID sheet) show the privacy cover, a window of its own above every window of the app (sheets, dialogs, the toast, the Locked window and the keyboard), shown inside the scene's `willDeactivate` so it is up before iOS takes the snapshot (`PrivacyCoverPresenter`, SEC-2). A cover drawn inside the app's own view tree is not enough: UIKit presents sheets above it, and a record open in a sheet reached the snapshot.
- **The lock over the open app** (wave 5 AX-M, reviewed in SEC-2): a lock while the app is open covers it with the Locked screen in a window of its own instead of tearing it down, so a sheet she was typing in is still there after Face ID (WCAG 2.2.5). The vault keys leave memory at the lock as before (`KeyManager.lock`), the services that read the vault stop, nothing is read from the vault while locked, and the app's window is out of reach: hidden from VoiceOver, Switch Control and Speak Screen, no touch, focus or key press (Full Keyboard Access, a hardware keyboard), its keyboard put away; the Locked window is the key window. **What stays:** the text the screens under the cover already show (an open record, a list, a half-typed client) stays in the app's memory while she is in front of the Locked screen. That is accepted because it is the same exposure as the grace period, which keeps exactly that state in memory while the app is in the background: reading it needs code running inside the app's process (a jailbroken or instrumented iPhone), which would read the vault keys as well while she works. It is bounded the same way: **when the app goes to the background while Locked, the screens under the cover are released** and Face ID opens an app built again, like a cold launch (`RootGate.appWasOpen(leavingWhile:)`); a sheet left half-typed behind a lock she walked away from is lost, by design. A notification tapped while locked opens its item only after the unlock. Handoff, state restoration, Spotlight and App Intents are not used, so nothing of a screen is kept outside the process.
- Temp files (PDF exports, share-sheet items) in a protected temp directory, deleted after use.
- Avatar photos (PHOTO-1: hers and her clients', in the avatar circles) are class S like treatment photos: sealed in the vault (kind `avatarPhoto`), synced only to her private iCloud, downscaled to 1024 px with no metadata, never in a push, a toast or a notification. The whole photo a square was framed from is kept beside it for reframing (PHOTO-2, D112: kind `avatarOriginal`, at most 2048 px, no metadata, sealed the same way), goes whenever the square goes, and is never published, not even for her own page (`PagePhotoPublishingTests`). **A client's avatar photo never leaves the vault**: not to our servers, not to the booking page, not in any payload (`PagePhotoPublishingTests`). The one way in from outside is the photo a client sends of herself after booking (D177): sealed in her browser as an `avatar` envelope (§3.4), opaque to the server, opened only on the iPhone, re-encoded by the same pipeline (1024 px at most, no metadata) and sealed in the vault like any avatar photo. The app's links to a client who already has a photo carry `f=1`, which says only that, so the page does not ask again. The envelope is deleted from the mailbox once the app has used or declined it.
- **Her own photo on her booking page is public by her choice** (WEB-1, D109): while "Show my photo on my booking page" is on (booking page settings, on by default), the publisher sends a copy of HER OWN avatar photo with the page profile (`publishProfile`, field `photo`): a 400 px centre square, re-encoded from bare pixels as a JPEG (no EXIF, no location), at most 165,000 characters as a `data:` URI (`PagePhoto`, `ImageIOPagePhotoEncoding`). The only photo the publisher can read is the one owned by her profile's id (`PagePhotoReader`); turning the switch off or removing the photo publishes the page without it, and the server replaces the whole public page, so the old copy goes. The copy on the server is public data like her name (anyone with her link sees it); the page serves it only as a `data:` image (CSP `img-src 'self' data:`).
- Photos never in the camera roll. **The one thing that goes to Photos is a finished post, when she taps Save in the post editor (D143n)**: the JPEG `PostRenderer` drew, with no metadata, after what she chose to hide is blurred. Access is add-only (`PHAccessLevel.addOnly`, `NSPhotoLibraryAddUsageDescription`): the app cannot read, change or delete anything there. Only `PhotoLibraryManager` may name the photo library, and only the post editor reaches it (`scripts/check-privacy.sh` 4b). Once in Photos the picture is hers and outside the vault (her iCloud Photos, if on). The pasteboard is never used for clinical text; for sharing, use `ShareLink`/share sheet with a file.

### 4.5 The iCloud copy (D102, wave 5 LP-08)

The vault syncs through SwiftData's CloudKit mirroring into her **private** database of the container
`iCloud.com.bellohub` (`VaultCloud`, one record type `CD_VaultItem`). What is in it, and who can read what:

| Part of a vault item | Protection in CloudKit | Readable by Apple? | Readable by Bello Hub? |
|---|---|---|---|
| Sensitive part (`sealed`: health answers, consents, notes, allergies, incidents, check-ins), thumbnails | AES-256-GCM by the app with the vault key (D26), **and** a CloudKit encrypted value | No | No (nothing of hers reaches our servers) |
| Photo bytes (`blob`) | AES-256-GCM by the app; a CloudKit asset | No | No |
| Operational part (`plain` JSON: client name, phone, e-mail, visit time, service, status; the index columns `textKey`, `dateA`, ...) | **CloudKit encrypted values** (`@Attribute(.allowsCloudEncryption)` on every column but `blob`): end-to-end encrypted with keys kept in her iCloud Keychain, with or without Advanced Data Protection | No | No |
| Record metadata (that the app uses CloudKit, how many records, their sizes and change times) | Apple's standard iCloud protection | Yes, as metadata | No |

Why the operational part is not sealed by the app as well: it is class O (§1), which may even live on the booking
server, and the clinical rule ("clinical data never leaves the iPhone vault or the sealed mailbox") is met because
every class-S field is sealed by the app before it reaches the store. CloudKit's encrypted values close the remaining
gap (names and visit times would otherwise sit in CloudKit readable by Apple without ADP) without moving the query
columns into the app's sealed blob. The option leaves the Core Data version hash unchanged (no migration), and a
CloudKit field cannot change its encryption after the schema is in Production, so it ships before the first deploy
(docs/14 H2). Tests: `VaultCloudSyncTests.columnsAreEncryptedInCloudKit`, `encryptionOptionNeedsNoMigration`.

Limits, said plainly in docs/14 H3 and to the texts slice: (1) the **iPhone backup** keeps the store file as the
iPhone has it, so its operational part is protected by Apple's backup encryption (end-to-end only with Advanced Data
Protection), as before D102; the sensitive part is sealed by the app either way. (2) If she resets her iCloud
Keychain's end-to-end encrypted data, the CloudKit copy cannot be read; an iPhone that still has the records sends them
again. (3) The vault syncs with **the iCloud account the iPhone is signed in to**, not with her Bello Hub account.

Deleting: every wipe deletes the items one by one, so the mirroring sends each deletion to that iCloud account
(`VaultWipeScope`). Deleting her account (7.1) also deletes the synced zone and removes the seed from her iCloud
Keychain, so anything CloudKit has not deleted yet (offline) cannot be opened. Erasing another Apple ID's workspace on
this iPhone (D-B) deletes its items from the iCloud this iPhone is signed in to (normally that professional's own): a
local-only erase cannot exist while the store syncs, since the next import would bring every record back. The
confirmation says so (`otherWorkspace.erase.confirmMessage`); the zone itself is left alone. Deleting one client's
data deletes her items, mirrored the same way.

### 4.6 Her key on a new device (multi-device step 6, D340-D348; server built, ships with W6)

- **Approval from a device she uses** (D343, D346, D348): the new device asks with a key request (10 minutes) for a
  temporary X25519 key pair it made. Her other devices get one generic push (the event only); after Face ID one of them seals the **vault seed
  and nothing else** to that key (HPKE, the suite of §3.1). The server keeps and relays an envelope it cannot open; its
  ciphertext is capped at 256 base64url characters, room for a 32-byte seed and its tag, so **no record, answer or photo
  can travel this way**. "It's not me" refuses and removes the asking device at once.
- **The number, protected even from our own server** (D348, numeric comparison with a commitment, as in Bluetooth
  pairing; exact bytes in API.md 6.9). The new device first sends only a commitment (a SHA-256 of its public key and a
  random value); her other device, on opening the request, adds a random value of its own; only then does the new
  device reveal its key and value, and her device checks them against the commitment it kept. Both show 6 digits from
  the key, both random values and the request id, for comparing only (never typed). **What is protected now:** a
  session thief, and a compromised Bello Hub server too, cannot make the two numbers match: whoever sits in the middle
  has to fix its key before seeing her device's value, and pick the value shown on the new device before seeing that
  device's key, so a swap matches once in a million, one blind try each time she compares and approves (a compromised server
  is not bound by its own rate limits; the bound is her comparing). A mismatch is "It's not me", and the seed is never sealed to a key she did not compare. **What is not:** the server can still
  refuse to relay (she waits, or uses the recovery key), and the protection holds only if she really compares the
  numbers; the screens say so ("If it's different, tap “It's not me”"). The seed derives every inbox key (§4.1), so
  this check guards the vault and every sealed envelope of hers.
- **One key per account** (plan option A): the account keeps a seed fingerprint (a SHA-256 the app computes, never the
  key). A device whose key has another fingerprint seals, files and publishes nothing and waits for the right key;
  replacing the fingerprint (K23, "Start with a new key") needs a sign-in of the last 5 minutes.
- **The recovery key is the seed itself** (D340, D341), saved as a password for bellohub.app in Apple's Passwords app,
  optional and offered once (D344). No copy of it, sealed or not, is ever kept on our server; no copy, print or export
  in the app.
- **Remove device** (D342, D345): no more pushes at once, and its key requests close; its app signs out and drops its
  copy of the records at its next call. The drop is local only (mirroring stopped, store files deleted, the container
  not opened again until a sign-in on that device): never item deletions, which iCloud would mirror to her other
  devices, and never the synced seed (the erase of §4.5 is for another Apple ID's workspace, whose records must not
  come back; it is not this path). The vault key is not changed. Limit: Firebase Auth has no session per device, so the sign-out is done by
  that app; a lost or stolen iPhone is locked or erased through Find My.
- **Security review of the transfer path (2026-12-11, before W6).** What stops each threat, what is left, and the test.
  The server fix of the review: removing a device closes its key requests (no approve, no reveal, an envelope it has
  not collected is deleted). The app's half is a checklist in docs/plans/md-app-security-notes-2026-12.md; the incident
  steps are in docs/BREACH-PLAN.md §4.

| Threat | What stops it | What is left | Test |
|---|---|---|---|
| Session thief (a copied ID or refresh token) asks for the key | The commitment and the 6 digits (D348): she compares on her own device and approves with Face ID; the seed is sealed only to the key she compared. `signedInWith` comes from the token; `model` is an Apple identifier, so no words of his reach her sheet | He can annoy and block: join her real request first (only that device can approve), fill the 3 open slots or the 10 a day, open a request under the id of one of her devices (device ids are readable), refuse her requests or remove her devices. **Removing a device must never delete her data** (app checklist 1): with that, all of this is denial of service. Containment: revoke her sessions (BREACH-PLAN §4) | `mdServer.test.ts` "commits, joins, reveals", "reveals only after a join", "is answered only by another registered device"; the number's vector in `test/unit/keyRequests.test.ts` |
| Compromised Bello Hub server | Commit before join, join before reveal: a key swapped in the middle matches once in a million, one blind try each time she compares (§4.6 above); her device checks the reveal against the commitment it kept, never one read again; the envelope is bound to its request (HPKE `info`, API.md 6.9) | It can refuse to relay, lie about `model`/`signedInWith`, push as often as it likes (no limit binds it), and lie about the account's seed fingerprint, so the new device keeps a seed only if it also opens her records when any exist (checklist 7) | the three "cannot be matched by a server that…" tests in `mdServer.test.ts` |
| A stolen unlocked phone (thief knows the passcode) approves his own device | Approve asks a fresh Face ID right before sealing, biometrics only when Face ID is set up, never the app lock's grace period (checklist 3) | A phone without Face ID set up falls back to the passcode; and that thief can already read what the open app shows. Find My erases it | W6 unit test of the gate (checklist) |
| A removed device kept offline | Nothing on the server can reach it: it keeps its copy until it calls in (then DEVICE_REMOVED, sign-out, local drop). Its open key requests close at removal | Its copy of the records, and the seed if it shares her Apple Account (iCloud Keychain): the key is not changed (D342). A device she approved while it was signed in to **another Apple ID** put the seed in that Apple ID's iCloud Keychain and mirrors her records into that Apple ID's CloudKit (§4.5 point 3); removal and the local drop leave both there. Find My erase | "closes the requests of a device she removes" (`mdServer.test.ts`, new) |
| Replay | `requestId` (server-made) and both fresh random values go into the number; a temporary key per request, in memory only; reveal and join once (a retry must be the same values); the envelope opens only for its request (`info`); answered once | An approved request keeps its envelope up to 10 minutes past the answer (useless without the temporary private key) | "reveals only after a join…", "expires after 10 minutes…" |
| Rate limits | 5 an hour and 10 a day per account, 10 an hour per IP, one open request per device, 3 per account; the other calls 120 a minute | The same limits are what a session thief exhausts (denial of service, above) | "keeps one open request per device and three per account…" |
| Push spoofing | The push carries only `kind` and `id` (no model, no number); the app treats it as a hint, fetches `getKeyRequests` itself and joins only when she opens the sheet | A thief who registers her device's id with his push token takes that device's pushes until it registers again (generic text only) | "rings even when she switched alerts off…"; the payload check in "commits, joins, reveals" |
| The recovery key in Passwords (AutoFill, iCloud Keychain) | It is the seed (D340), already in her iCloud Keychain: no new place holds it. Never on our server, no copy or print. AutoFill offers it only on the `webcredentials` domain | Anyone with her Apple Account and Keychain has it, as before; Passwords can share it to a group. **Any password field on the `webcredentials` domain could be offered it**: the booking site has none today (grep 2026-12-11) and the AASA is not published yet; checklist 9 asks for a host that serves only the AASA | W6 (checklist 9) |
| Account deletion | `deleteAccount` deletes her key requests and `devices/{uid}` (with the removed notes); the app deletes the seed from her iCloud Keychain | The recovery key in Passwords outlives the account: the app offers to delete it (checklist 8) | `deletion.test.ts` (key requests listed among what goes) |


## 5. Authentication and sessions

- **Professional:** Sign in with Apple through Firebase Auth (behind `AuthProvider`, D44); the phone code is the planned alternative, offered only by a provider that can send codes (`AuthProvider.supportsPhoneSignIn`; the v1 Firebase provider cannot, so the Welcome screen shows Apple only). The Firebase ID token is used only for the booking/mailbox functions. Face ID unlock is local. Sign-out clears the session, queues, caches and **keeps the vault** (it is her data; deleting the account is a separate, confirmed action).
- **Client:** no account. Identity = possession of the **personal link** `…/m/{token}` (128-bit random, stored hashed on the server, valid until the visit ends + 7 days) plus, for "Find my appointment", a code sent to the phone she booked with. Tokens are never logged and never ride in a query string: the calendar file is built in the browser (the old `getIcs?token=` is removed, SEC-13, D266), and a waiting-list offer key rides in the fragment (`/{slug}/time#offer=…`, SEC-22, D269; the app still writes `?offer=` until its iOS change, and the page moves such a key to the fragment). Pages set `Referrer-Policy: no-referrer`, `Cache-Control: no-store`, `X-Robots-Tag: noindex`.
- **E-mail codes and proofs** (SEC-10, SEC-27, D268): a code is per address, page and purpose; resending keeps the wrong guesses; 10 wrong guesses a day lock that address for that page and purpose; the proof a code turns into works only for that page and purpose. A trusted device (returning clients skip the code) is kept in the browser as the token and a SHA-256 of the page, the token and the address, never the address, and removed once expired (SEC-21, D269).
- **Key changes need a recent sign-in** (SEC-07, D347): `updateInboxKey`, a published profile that would make another inbox key current, and replacing the seed fingerprint need an ID token whose `auth_time` is at most 5 minutes old, so a stolen session cannot put its own key on her page. Her devices (D345): one document per app install, at most 10 per account, written only by the functions; a removed device answers `DEVICE_REMOVED` and its app signs out.
- **Portal** tokens (`Cl-2-Portal`) are per client and professional, revocable by the professional, expire after 180 days of inactivity, and expose only what she chose to publish.

## 6. Web hardening and honesty about E2EE

Controls: strict **CSP** (`default-src 'none'`; `script-src 'self'` with hashes; `connect-src` only our function origins and Firebase endpoints; `img-src 'self' data:`; `frame-ancestors 'none'`; `base-uri 'none'`; `form-action 'self'`), no CSP report endpoint in v1 (SEC-25, D269: a new public write surface for little signal under a strict policy with Trusted Types and no sinks; revisit with launch monitoring), **SRI** on any external-looking asset (there are none; fonts and scripts are self-hosted), `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Permissions-Policy` empty, **no third-party scripts and no analytics on any page that can contain a form**, dependencies pinned with lockfile and `npm audit` in CI, build is reproducible and the bundle hash is published in `/.well-known/bellohub-build.txt`.

The honest limit: **the server serves the code that encrypts.** A compromised or malicious server could serve code that exfiltrates answers before sealing. Mitigations: the controls above, the key-integrity check in the app (§3.2), published bundle hashes, minimal dependencies, and a documented path to a signed-bundle or browser-extension verifier later. **Marketing and legal copy may say "sealed in your browser, only <Name> can read it" and "Bello cannot read it". It must not say "impossible to intercept" or "unhackable".**

## 7. Server hardening

- Firestore rules deny by default; owner-scoped reads; **no client writes** to `bookings`, `inbox`, `portal`, `rescheduleRequests`, `waitlist`, `devices` (SEC-16, D345: her device list is read-only for her; the cap and the sweep of a token kept in another account cannot be skipped) or `keyRequests` (function-only, not even readable) (Functions only). A push goes to at most 500 devices per FCM call. `publicProfiles` writes only by the owner and validated by shape.
- **Rate limits** are sliding windows (this window plus the weighed share of the previous one, SEC-27, D268), so no edge lets twice a limit through. Abuse caps of the SEC track (D267): an unproven WhatsApp request takes no health form or check-in until she approves it; a check-in only while its page is open; one mailbox alert per 10 minutes and one waiting-list alert per hour per professional, the rest silent wake-ups (a data request always rings); 20 new waiting-list entries a day, within her booking horizon; client deletions 60 calls an hour. Browser calls are allowed only from `bellohub.app`, `bello-hub.web.app` (and its preview channels) and `bello-hub.firebaseapp.com` (SEC-26).
- **Owner calls:** no account is made for a uid whose Auth user is gone (a token replayed after deletion, SEC-18); handing out a client link writes an audit kind without values (SEC-19); a sealed envelope is checked against its schema before it is handed to the app (SEC-20).
- **App Check:** enforcement is **off** by decision (D43; the web page sends no App Check token by design, D46); the providers are post-v1 (docs/14 H5). Until then the e-mail code, the per-token and per-IP rate limits and approval mode are the protection (wave 5 SC-01 checks the limits against launch traffic).
- Functions: schema validation (e.g. `zod`) on every input, per-token and per-IP rate limits, generic errors, **no PII or payloads in logs**, secrets in Secret Manager, minimum IAM roles, one service account per concern.
- Backups/PITR contain operational PII: keep PITR short, document it in the privacy policy, and make sure delete cascades also remove it within the stated window. On `bello-hub` (the one project, D106) PITR is on with its fixed 7-day window and no other backup is kept, which is the "from our server backups within 7 days" of the privacy policy (legal `2026-12`); a backup schedule, if ever added, keeps at most 7 days (docs/14 H4).
- **Page preview (D280):** `createPagePreview` keeps her draft page (only what `publishProfile` would make public: no health-form questions, the address only if public) for 30 minutes in a function-only `pagePreviews/{uid}` behind a token hash; a new preview revokes the old token. `getPreviewPage` and `getPreviewSlots` answer her page and free start times only, never who holds a time; nothing can be held, booked or sent from a preview (the web refuses every other call while one is on screen). `/v/**` is `noindex, no-store`; no clinical data is involved.
- Emails: transactional provider with a DPA; content is booking facts only (what, when, link, rules). No clinical content, ever.

## 8. AI, notifications, messages

- **AI** is on-device (D23, `12-AI-AND-VOICE.md`). No transcript or text leaves the phone. There is no cloud AI in v1; the interface that could host it is disabled by a flag and any future use must ask the professional first and exclude identifying data.
- **Push and local notifications:** generic text and ids only ("New booking", "A client sent a form"; a key request says only that a new device wants to open her records, D346). Lock-screen names are never shown (also not when she turns the privacy toggle off; the toggle only controls whether names show **inside** the app's alerts list).
- **Her own forms (wave 8):** testing a form uses sample answers in memory only: never a response, a count, a write, a request, a notification or an export, gone when she leaves the test, locks or signs out. A form's draft is her own words, in the vault like her forms, never sent; it leaves memory on sign-out. Answers are counted without opening them. `PublicForm` stays the only thing published: no points, ranges, notes or results.
- **WhatsApp/SMS/email to clients:** booking facts only (service, date, time, link, rules). Never allergies, results, anything from the client's record or photos. The one exception is the aftercare text she wrote for the service itself (D66): the same words for every client of that service, never what her record says about this client. When the service has none, the message carries no care tips: the app gives no procedure advice of its own.
- **Logs/crashes:** `os.Logger` with `.private`; no analytics SDK; MetricKit only.

## 9. Regions, roles and laws (engineering view, `LEGAL-REVIEW`)

**Roles.** The professional is the **controller** (Brazil: *controlador*; EU: *responsável pelo tratamento / responsable del tratamiento*) of her clients' data. Bello Hub is a **processor/operator** for the operational data it hosts, with a Data Processing Agreement accepted in the app at sign-up. The vault is the professional's own storage; Bello does not have the keys.

| Market | Framework to design for | Notes for the build |
|---|---|---|
| Brazil | **LGPD** (Law 13.709/2018); health data is *dado pessoal sensível* | Explicit consent for sensitive data, purposes, data-subject rights (access, correction, deletion, portability) served by `Privacy`/`ExportAll`/`Cl-7-MyData`; international-transfer safeguards for Firebase; incident notification procedure. Provide a Portuguese privacy notice and consent text. |
| Portugal | **GDPR/RGPD** + **Lei 58/2019** | Art. 9 special category (health): explicit consent or health-care basis; DPA with processors; transfers outside the EEA need safeguards (Firebase region EU, D29). |
| Spain | **RGPD** + **LOPDGDD** | As above. Note stricter expectations for minors (guardian consent) and clinical record retention for healthcare professions (verify per profession). |
| Mexico | **LFPDPPP** (federal private-sector law) | Privacy notice (*aviso de privacidad*) integral/simplified/short; consent for sensitive data must be express; ARCO rights (access, rectification, cancellation, opposition). |
| United States | State laws: **CCPA/CPRA** (California), **Washington My Health My Data Act**, others (Texas, Virginia…); HIPAA generally **does not** apply to a non-covered independent beauty professional, but some aesthetic-health roles may be covered entities | Consumer-health-data notice and consent flows, deletion on request, no sale or sharing of health data. Let the professional state if she is a HIPAA covered entity (setting in `Privacy` → help text only, no feature in v1). |

Cross-cutting engineering requirements that follow:
- **Consent** (D55): consents are the professional's own business; the app only records their status. Bello Hub writes no consent, treatment-agreement, photo-consent or guardian text in the app, on the web or on the server; per client she keeps consent records (kind, label, signed yes/no, date, note, optional photo or file of the real signed paper, sealed in the vault like a treatment photo: the photo goes through the same pipeline, a file is read once from the system file importer and never kept as a path or bookmark; an export never includes the document). The only legal link on the booking page is Bello Hub's own privacy policy (as processor), which is not a consent text. **Photos (D143m):** a missing photo consent blocks nothing; sharing a photo and choosing who can see it are her responsibility, and the app shows only the tick box of D143l. A photo starts as "Only me" and an unknown value reads as "Only me". The visibility sends nothing: it never leaves her vault and no server or web page reads it; it only chooses which photos enter the client's copy of a record she exports. A photo leaves the iPhone only through the share sheet, by her tap.
- **Data-subject requests** reach the professional through `datarequest` envelopes and `Cl-7-MyData`; she fulfills them from `Privacy`/`ExportRecord`/`ExportAll`; deletion cascades (device + server).
- **Retention** per profession is a setting with a conservative default and a note that legal minimums may apply (do not auto-delete clinical records by default; warn instead).
- **Breach plan:** a documented one-page procedure in `docs/` for the owners (what to log, who to notify, how to revoke tokens and rotate keys).
- **Minors:** the form asks whether the visit is for someone under 18 and the young person's name (D17, a status). A consent the professional sends by link (D188 G, D191, plan 12.3) is signed by the parent or guardian: the page names who will be seen, asks the guardian's full name and "You are" (mother, father, other guardian), and the guardian draws the signature and, where the consent asks for it, takes the selfie; all of it is sealed in the browser and filed in her vault like any signed consent. The words are always hers (D55: Bello Hub writes no consent or guardian text). A paper consent signed in person stays possible. Privacy policy and terms `2026-12-2` say so (legal/STATUS.md, forms wave).

## 10. Threat model (summary)

| Threat | Mitigation |
|---|---|
| Curious or compromised Bello server/admin reads health data | It is never there in readable form (D21, D26). |
| Network attacker | TLS everywhere, HSTS, HPKE sealing on top of TLS. |
| Malicious server swaps the professional's public key | App verifies the published key on launch/publish; rules restrict who writes it; fingerprint; honest copy (§6). |
| Replay or swap of envelopes | AAD binds kind, item id, key id; item ids are single-use. |
| Attacker with the client's link | Link grants only her own booking; no health data is ever returned by the server; token expiry; rate limits; "Find my appointment" needs a code. |
| Stolen iPhone | Data protection + Face ID/passcode lock + app lock + blur; Find My; vault keys cleared on lock. |
| iCloud account takeover | The CloudKit copy and an iCloud Backup hold the vault sealed by the app, and the CloudKit columns are end-to-end encrypted values (§4.5); the key (seed) is in her iCloud Keychain, so an attacker needs the Apple Account, its second factor and the Keychain (her iPhone passcode on a new device). Recommend Advanced Data Protection (it also covers the iPhone backup). |
| Her vault key reaches a device that is not hers (multi-device step 6) | Commitment and comparison (D348), Face ID before sealing, one request per device, 10 minutes; review and what is left in §4.6; incident steps in BREACH-PLAN §4. |
| Lost phone | The seed comes back with iCloud Keychain on a new iPhone with the same Apple ID; without Keychain it is unrecoverable by design (D61). Pending envelopes still decrypt (the inbox key comes from the same seed). |
| Modified app bypasses the free limit or the plan (D59) | Accepted by the owner: the plan and the free allowance are decided on the iPhone (StoreKit 2 verified transactions; a Keychain count on this device only plus the vault ledger). Only revenue is at stake; no data of anyone else is exposed. |
| Malicious browser extension or compromised client device | Out of scope; limit exposure (answers only in memory). |
| Spam bookings | Verification code, rate limits, approval mode, no-show protection (App Check enforcement off, D43). |
| Insider misuse of logs | No PII in logs. |

## 11. Privacy and security tests (must exist)

1. **No clinical plaintext on disk**: a test writes a sentinel string through each sensitive field and asserts it is absent from the SQLite/store files and the external-storage directory.
2. **Notification content**: scheduler tests assert generic titles/bodies contain no client name.
3. **Vault**: round-trip, tamper (flip a byte → open fails), wrong key fails, AAD mismatch fails; known-answer derivation vectors.
4. **Recovery**: phrase round-trip with checksum; one wrong word fails; restore on a fresh store decrypts earlier records.
5. **Mailbox**: RFC 9180 vectors for the suite pass in Swift and in the browser; **cross-implementation vectors** (Swift seals → JS opens, JS seals → Swift opens) are committed in `web/test/vectors/` and `BelloHubTests/Vectors/`; idempotent import; undecryptable item path; wrong `keyId`; tampered AAD.
6. **Server rules** (emulator): every deny case in §7; envelope readable only by its owner; no function logs a body.
7. **Web**: a Playwright test intercepts every request while a health form is submitted and asserts the only request carrying form content contains an envelope, never an answer string; another asserts no `localStorage`/`sessionStorage`/cookie holds an answer.
8. **Lock and covers** (SEC-2): `PrivacyCoverPresenterTests` (the cover's window is above the Locked window, follows the scene, takes no touch), `LockCoverPresenterTests` (the app's window is out of reach of VoiceOver, touches and keys under the Locked window, and is given back even after a teardown), `RootGateTests` (a lock left in the background releases the app under it), `PushAlertStringsTests` (no `push.*` or `notification.*` text takes a text argument in any localization), `LockUITests`.
9. **SEC server track** (D266 to D269): `test/integration/secTrack.test.ts` (an unproven request takes no form or check-in, the check-in window, one ring per burst, waiting-list caps and horizon, wrong guesses kept across codes and the daily lock, a find proof never books, sliding windows at an edge, `registerManualBooking` NOT_FOUND and live-only with stored timing, audit kinds without values, no account for a deleted sign-in, a malformed stored envelope is NOT_FOUND, the client-deletion limit); `libraries.test.ts` (exact CORS sites); `web/test/unit/verify-fallback.test.ts` (no address in the trusted-device entry, expired entries removed); `scripts/check-privacy.sh` rules 3, 3b and 3c (SEC-31).
10. **MD server part** (D340 to D347): `test/integration/mdServer.test.ts` (a stale sign-in cannot change a key through `updateInboxKey` or `publishProfile`; one document per install, the sweep across accounts, 10 per account, removal and `DEVICE_REMOVED`, a removed note forgotten after 365 days; key requests: one generic push to her other devices that always rings, list, read only by the asker, answered once by another registered device, the 10 minutes at read and answer, refusal removes the asker, open and rate caps, a strict public key and a seed-sized envelope; the seed fingerprint set once, `SEED_MISMATCH`, replaced only with a recent sign-in); `test/unit/devices.test.ts` (eviction, FCM in 500s); the rules suite (devices read-only, `keyRequests` and `devices/{uid}/removed` closed).
9. **Static checks**: a script fails if `print(` or logging of interpolated client fields appears outside DEBUG tools, if any Firebase module is imported outside `Managers/Booking`, or if SwiftData/CloudKit is imported outside `Managers/Persistence`.

## 12. Copy rules

Allowed: "Your records stay on your iPhone." (and "in your iPhone backup"; "in your iCloud" / "in your private iCloud", since iCloud sync ships on, D102; "sealed by the app", "the key is in your iCloud Keychain") "Bello Hub can't read your clients' health forms." "Sealed in your browser, only <Name> can read it." Forbidden: any claim of absolute security, any claim that Apple or the professional's iCloud provider cannot ever access data (say "encrypted"), any claim of legal compliance ("GDPR compliant") before review (O8). All privacy-relevant strings are in the glossary and reviewed in S11.
