# MD step 6: English master copy notes (copywriter, 2026-12-10)

The why behind the English master in `md-step6-strings-draft.json`. Sources: the approved canvas
`design/prototype/aparelhos-chaves-2026-12`, its notes `multi-device-keys-canvas-2026-12.md`, and D340-D347.
71 of the 116 drafted values changed and 5 keys were added (121 rows). The 14 localizations follow in W6.

## Across all rows
- **Sentence case**, as in DESIGN.md and the shipped strings ("Sign out", "Not now"). The draft had Title Case on buttons
  and headers ("It's Not Me", "Open My Records", "Devices and Key", "If It Was Lost", "Get a New Number"…).
- **"Privacy and security"**, the shipped screen name, not "Privacy & Security". Paths start at the tab, as in
  `clientMode.choose.none.message`: "More › Privacy and security › Devices".
- **"this iPhone" for the one in her hand, "device" for the other or new one.** An iPad running the app can ask and
  can approve (D343), the push is "a new device" (D346), and multi-device.json already says "your other device". A
  model name is used wherever the server gives one.
- Curly quotes around a button's name (“It's not me”), as the shipped strings do.

## K2-K3, the happy path
- K2 had the Keychain in its title, its intro and its first row. Now the intro only says there is nothing to do, the
  "Your key" row says where the key came from, and the footer keeps what matters: the rest keeps arriving, and if she
  closes the app it picks up where it left off. It no longer repeats the "Open now" button.
- The client count is a {one, other} plural. K3's three counts need xcstrings substitutions (the comment says so).

## K4-K5, K20-K21, the new device waiting
- K4's title is "Approve on your other device"; the line under it names her devices.
- K20 says the window is 10 minutes (D343) so she knows how long she has next time.
- K21 says the device was signed out, which is right on that device (it signs itself out).

## K6-K10, the device she already uses
- **The push** is the event only and takes no arguments: "A new device wants to open your records. Tap to check."
- **Approve button**: "Face ID" is wrong on a Touch ID iPhone, so there are Touch ID, Optic ID and passcode variants,
  mirroring `locked.unlock.*`. The system prompt reason is neutral ("Send your key to the new device.") because
  Touch ID and the passcode show it too.
- **K10** said the refused device "was signed out". The server removes it, but the device signs itself out (D345: no
  per-device session). So it now says "was removed from your account".
- The K7 footer is now one sentence ("goes sealed, straight to the new device").
- `common.ok`: `common.done` already exists (en Done, pt-BR OK). Reuse it and drop the row at merge.

## K11-K14, the recovery key
- **K11**: "Want a spare key?" says it is optional before anything else. The draft said records travel through iCloud
  Keychain; only the key does. The new line makes no technical claim: a new iPhone usually opens the records on its
  own, and this key is for the day it can't. The third point says who holds it ("Only you have it: Bello Hub never
  sees it", D340).
- K13 and K14 notes on a Mac or iPad are shorter. The wrong-key error is one sentence, with the way out.

## K15-K19, Settings
- The K16 intro keeps only what the title can't say: how a new device gets in.
- "Last used", not "Opened": the server keeps the last use (D345), and "Opened" read like the first time.
- K17: "If it was lost or stolen", "Open Find My", "Lock or erase it" (the device may be an iPad). The footer is one
  sentence and keeps the surprise that matters: removing it does not lock the phone.
- **K18** keeps all three consequences in D342 (signed out, no notifications, its copy erased when it next opens),
  plus the reassurance that nothing changes here or in iCloud. This action is irreversible, so it isn't shortened
  further.

## K22-K23, no device and no key
- The title says what happens calmly ("stay closed", not "don't open"). "Can't recover it" stays: it's a privacy
  fact she must know.
- Section headers are "Still yours" and "Sealed, not deleted". The sealed row no longer repeats "sealed".
- **K23** now says what she loses sight of: only the old key opens the old records. "Not deleted" stays.

## Server answers
- `DEVICE_REMOVED`: "Removed from your account", then what happened to the copy here, then sign in again. W6 erases
  first and shows this screen after, so the past tense is true.
- `RECENT_SIGN_IN_REQUIRED`: says why in her words ("It's how we know it's you").
- `SEED_MISMATCH` in K14 is the wrong-key line. A device that made its own key keeps today's
  `locked.error.keyMismatch.*`.
- **Added**:
  - `deviceApproval.expired` (`TOKEN_EXPIRED` when she opens a request after its 10 minutes).
  - `deviceAccess.rateLimited` (`RATE_LIMITED` on a new number; %@ is the wait as a duration).
  - `ALREADY_ANSWERED` reuses `inbox.answeredElsewhere`.

## For the owner or W6, not decided here
- **"Bello Hub can't see it" / "never sees it"** (K7 footer, K11 point 3, K22). Kept as approved on the canvas. Since
  D348 the approval number holds against a compromised server too (docs/06 4.6), so the line needs no qualifier, as
  long as she compares the numbers.
- **"Erases its copy when it next opens"** (K17, K18, D342) really means when it next opens *and reaches the server*
  (`registerDevice` at launch). A phone kept offline keeps its sealed copy; Find My is the real answer, and K17 points
  there.
- **K16 "when one of these approves it"**: a device waiting at K4 is in the list without the key and can't approve. The
  list doesn't mark it.
- **K7** showed the masked phone number on the canvas; the server gives only the provider, so the row says "signed in
  with your phone number", not which number.
- **Apple names** (iCloud Keychain, Passwords, Find My, Apple Account) have no glossary rows. The translator needs
  Apple's exact localized names per market in W6.

## W6: the number with a commitment (D348, server agent, 2026-12-10)
The owner chose the protection for the 6-digit number (D348, API.md 6.9). What changes on the screens, for the W6 build
and the copywriter pass (the five new keys in the draft are marked "Draft by the server agent for D348"):
- **K4, the new iPhone, opens with no number.** It first says to open Bello Hub on her other device
  (`deviceAccess.approve.openOther`, status `deviceAccess.approve.waitingForOther`). The number cannot exist yet: it
  needs a random value from her other device. `deviceAccess.approve.message` ("You'll see a request with this
  number") shows only once the number is there; the copywriter may merge the two.
- **The number appears on both screens at the same moment, like pairing AirPods.** When she taps the push (or opens
  the app) on her other device, it joins at once; the new iPhone reveals its key within a poll (every 2 seconds) and
  both screens fill in together. Her device shows `deviceApproval.gettingNumber` for that second or two, never an
  empty sheet. No extra tap: opening the request is the join.
- **If 10 minutes pass, one button asks again** (K20). With no number ever shown (she never opened the request on the
  other device), the button is `deviceAccess.expired.askAgain` and the "Expired" badge has no number to sit on; after
  a number was shown, today's "Get a new number" still reads right. The copywriter may settle on one label for both;
  `deviceApproval.expired` names that button and must follow.
- **A failed check is "It's not me", done for her.** If the revealed key does not match what the new device promised
  (only a tampered server can cause it), her device refuses the request on its own and says so
  (`deviceApproval.checkFailed`). No question to answer.
- **Join only when she opens the request sheet**, never when the list loads on foreground (first join wins, so an
  iPad she happened to open would lock out her iPhone), and keep the random value and the commitment seen across a
  relaunch (Keychain, until the request ends).
- **Another device of hers already opened it** (she opened the push on her iPad and her iPhone): the second one shows
  `inbox.answeredElsewhere` and keeps "It's not me".
- **Still as easy for someone new to apps.** Same steps as the approved canvas: open Bello Hub on the other device,
  compare the two numbers, approve with Face ID. Nothing to type, nothing new to learn; the order changes only in
  that the number shows after she opens the request, which is when she looks for it anyway.

## W7 copy pass (copywriter, 2026-12-12)
- **K20 and K7 name one button.** The request can lapse before any number appeared (D348), so K20 shows "Ask again"
  without a number, and `deviceApproval.expired` (her device, the request opened after 10 minutes, so she never joined)
  quoted "Get a new number", the button the new device does *not* show in that case. Both K20 buttons now read "Ask
  again", the title says "This request has expired" (no number may exist), the message has no "number", and K7 quotes
  "Ask again" in every language. pt-BR leaves the canvas's "Este número venceu" / "Pedir um número novo" for "Este
  pedido venceu" / "Pedir de novo".
- **"Spare key", not "recovery key".** Apple's own Apple Account Recovery Key is also a 28-character code, and iOS names
  it as we did in en, pt-PT, es, es-419, it, fr, de, tr, id and ar (hi रिकवरी-की); a woman who set Apple's up could type it
  into ours, or take ours in Passwords for Apple's. "Spare key" is the K11 canvas's own word ("Want a spare key?") and
  plainer. Each localization uses its spare-key word; pt-BR keeps *chave de recuperação* (Apple pt-BR says *Chave
  Reserva*, so the K11 title there becomes "Quer uma chave extra?"). Glossary row "spare key" (was "recovery key").
- **No host in the copy.** The AutoFill host is keys.bellohub.app (D349a) and nothing shows yet how Passwords lists a
  subdomain, so the lines say "search for “bellohub”", true under either name.
- **Waiting for Swift (CP-01 keeps the catalog's English equal to the defaultValue):**
  `recoveryKey.credentialUser` should become "%@ · Bello Hub spare key" (RecoveryKeyOfferSheet.swift); until then
  the Passwords entry still says "· recovery key". `publish.status.paused` should lead with Paused and name the
  return date (MR-BB14 "Paused until Jan 5"): "Paused until %@. Clients can still message you from this link.", and
  without a date "Paused. Clients can still message you from this link." (PublishStatusText.linkStatus).
  `deviceAccess.rateLimited` could say "Too many requests for now. Try again in %@." (DeviceAccessView.swift).
