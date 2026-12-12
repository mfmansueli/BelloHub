# Breach plan (one page)

What the owners do when they suspect that personal data handled by Bello Hub was exposed, lost or changed without
permission. Engineering guidance from `docs/06-PRIVACY-SECURITY.md` §9, not legal advice (`LEGAL-REVIEW`, H11).
Roles: the professional is the **controller** of her clients' data; Bello Hub is the **processor** of the operational
data on its servers. So we tell **her** without delay, and she decides what to tell her clients and her authority; we
help her with facts.

## 1. What can be affected (and what cannot)

| Where | What is there | If exposed |
|---|---|---|
| Firebase (Firestore, Storage, Functions logs) | Operational data (class O): client name, phone, optional email, service, time, status, policies, availability, push tokens, account ids, registration counters; sealed envelopes | Names and phones and booking facts of clients; **no health data in readable form**: envelopes are HPKE-sealed to the professional's key and the server never had the key |
| Public pages (`publicProfiles`) | What she chose to publish (class P) | Already public |
| Her iPhone, its backup (a computer, or iCloud Backup) and her iCloud copy (D102) | Records, photos, health forms, notes (class S), sealed by the app (D26); the CloudKit copy in her private database also has its columns end-to-end encrypted (docs/06 §4.5) | Only a lost and unlocked phone, her Apple Account taken over together with its iCloud Keychain (where the vault key lives, D63), or her vault key reaching a device that is not hers (§4, multi-device): the server side cannot leak it |
| Email provider (Resend) | Booking emails: what, when, link, rules | Booking facts and client email addresses |
| App Store / Apple | Subscription status | Apple's own process |

## 2. First hour (owners)

1. **Write down** what was seen, when, by whom, and keep every log (Cloud Logging, Firebase console audit, GitHub).
   Logs carry ids and sizes only, no personal data (`check-privacy.sh` rule 6), so they can be shared with a lawyer.
2. **Contain**: rotate the leaked secret (Secret Manager: `PHONE_HASH_PEPPER` is **never** rotated, it would break every
   phone hash; `EMAIL_API_KEY`, `APPLE_SIGNIN_PRIVATE_KEY` can be), revoke a leaked service-account key, turn
   `ENFORCE_APP_CHECK` on if the abuse comes through the functions (only when the web exemption is in place, H5),
   tighten a Firestore rule and redeploy only the rules (`firebase deploy --only firestore:rules`).
3. **Revoke client links** when manage or portal tokens may have leaked: the tokens are stored hashed; deleting the
   hashes from the bookings and `portal` documents ends every link (clients use "Find my appointment" with a code).

## 3. First 72 hours (GDPR art. 33 asks the controller within 72 h; LGPD asks within a "reasonable time")

4. **Tell each affected professional** by email: what happened, which of her data and her clients' data, what we did,
   what she can do. Template: facts only, no speculation, no "your data is safe" unless it is proven.
5. She decides whether to notify her clients and her authority (ANPD in Brazil, CNPD in Portugal, AEPD in Spain, the
   lead EU authority otherwise); we give her the facts and timeline in writing.
6. Record the incident (date, data, people, actions) in a private incident log kept by the owners, even when nobody had
   to be notified.

## 4. What the app can do

- **Rotate the inbox key** if the key on the page may have been swapped or one inbox private key exposed (not when the
  seed itself may have leaked: see the last bullet): the function
  `updateInboxKey(compromised: true)` makes a new generation current; old envelopes still open on her phone, new forms
  are sealed to the new key. She does it herself in Privacy > Advanced > **Replace form key** (one confirmation; wave 5
  SC-03): the old key stops accepting forms at once, and the Form key row then shows the new code. The app also refuses to publish while the page serves a key it did not derive
  (`PublishFailure.keyMismatch`, docs/06 §3.2), and Privacy shows the form key she can compare with the page.
- **Delete a client's server data** ("Delete data" in the client's edit screen) or **her whole account** (More >
  Account > Delete account): both reach the server through the functions and are idempotent.
- **Sign out on every device**: revoke her refresh tokens (Admin SDK `auth.revokeRefreshTokens(uid)` from a one-off
  script; the console has no button for it, but "Disable account" there stops new tokens too, undo it once she is
  back), then she signs in again. An ID token already issued keeps working for up to an hour, because the functions
  and the rules do not check revocation; a key change (`updateInboxKey`, `setSeedFingerprint` replace) already needs
  a sign-in of the last 5 minutes (D347).
- A lost iPhone: Find My and erase; her records come back on a new iPhone from her iCloud copy (D102) or her last iPhone
  backup, and the vault key arrives with iCloud Keychain on the same Apple Account. When Keychain is off or the Apple
  Account changed: an approval from another of her devices or her recovery key in Passwords (multi-device step 6,
  docs/06 §4.6); without either, the records cannot be opened, by design (D61, D203).
- **Her vault key may have reached a device that is not hers** (multi-device step 6, docs/06 §4.6). Signs: she says she
  approved a device she does not know or compared numbers that differed; a device in her list she does not know; audit
  events `keyRequestApproved`, `seedFingerprintChanged` or `deviceRemoved` (no values) at times she was not using
  the app. Steps:
  1. She removes every device she does not know (Privacy and security > Devices); its open key requests close with it.
  2. Revoke her sessions (the bullet above): a session is what reaches her mailbox and her device list.
  3. What that seed opens: the sealed envelopes still in her mailbox (at most 30 days, and every inbox key derives
     from the seed, so Replace form key does **not** help: the next generation comes from the same seed), her iCloud
     copy only together with her Apple Account, and an iPhone backup only together with that backup. A device she
     approved while it was signed in to another Apple ID also put the seed in that Apple ID's iCloud Keychain and
     mirrors her records into that Apple ID's CloudKit: removal does not reach either, so that copy is exposed as long
     as that Apple ID is. Our server holds
     no record. Tell her that plainly (§3, template: facts only).
  4. A new key is not a fix today: "Start with a new key" (K23) leaves what the old key sealed unreadable for her too,
     and nothing re-seals the vault under a new key (D342). If an incident ever needs it, re-sealing is new work for
     the owners to decide; until then the containment is steps 1-2 and her Apple Account (a new password, signing out
     the devices she does not know in Settings > Apple Account).
  5. If the cause was a defect (two different numbers that matched, an approval without Face ID, a removed device
     that still got an envelope), the post-mortem (§5) names the test that now covers it.

## 5. Afterwards

7. Write a short post-mortem in `docs/agent-notes/` (no personal data): cause, timeline, fix, the test that now covers it.
8. Update `docs/06-PRIVACY-SECURITY.md` and the privacy policy if the incident showed a gap.
