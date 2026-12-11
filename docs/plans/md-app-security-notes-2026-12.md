# Multi-device step 6: what the W6 app must do for security (2026-12-11)

From the security review of the transfer path (docs/06 §4.6, table "Security review"). The server is built
(API.md 6.9); everything below is the app's half. Each item names its test. Numbered so docs/06 can point at them.

## 1. Removing a device never deletes her data (blocking)

A session thief can remove any of her devices (`removeDevice` takes only a device id, and the ids are readable in
`devices/{uid}/tokens`), and can make "It's not me" remove one of her real devices by opening a request under its id.
That is accepted as denial of service **only if removal is harmless to her data**:

- On `DEVICE_REMOVED` (from `registerDevice`, `createKeyRequest`, `revealKeyRequest`) or a `refused` request, the
  app signs out and **drops its local copy only**: stop the CloudKit mirroring, tear the `ModelContainer` down, delete
  the store files (and their external storage and mirroring metadata), lock `KeyManager`.
- **Never** `AccountService.eraseWorkspaceOnThisIPhone()` or `AccountService.eraseDeletedAccount()` on this path (both
  go through `wipeDevice`), and never `VaultWipingRepository.wipeEverything(_:)`: both `VaultWipeScope`s delete item by item, and
  CloudKit mirrors every deletion, so it would empty her records on every device.
- **Never** `KeychainKeyStore.deleteSeed()` on this path: `seed.v1` is synchronizable, so deleting it removes her key
  from every device on her Apple Account. (It stays where it is; a removed device that shares her Apple Account keeps
  the key, which docs/06 §4.6 says.)
- The mirrored container is not opened again until she signs in again on that device (a reopen would import her
  records back, which is fine then, and only then).
- A new device id at the next sign-in.
- docs/06 §4.5's "a local-only erase cannot exist while the store syncs" is about erasing another Apple ID's workspace,
  whose records must not come back; it does not apply here.
- Tests: the removal path calls neither `wipeEverything` nor `deleteSeed` (fakes that record calls); the records are
  back after a sign-in on the same iPhone.

## 2. Key storage classes

| What | Where | Class | Ends |
|---|---|---|---|
| The new device's temporary X25519 private key and its `rN` | memory only (`Curve25519.KeyAgreement.PrivateKey`), never the Keychain or disk | n/a | when the request ends or the app is killed (then "Ask again") |
| Her device's `rO`, the `commitment` and `requestId` it kept at join | Keychain, `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`, not synchronizable | ThisDeviceOnly | deleted at approve, refuse, expiry or 10 minutes, whichever first; and at launch for anything older |
| The device id (D345) | Keychain, `kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly`, not synchronizable | ThisDeviceOnly | a new one after removal; never in UserDefaults (an iPhone backup restored on a new phone would bring the old id, and its removed note) |
| The imported seed | `KeychainKeyStore.saveSeed` (`seed.v1`, synchronizable, AfterFirstUnlock, docs/06 §4.2) | as today | only after item 7 passed |
| The recovery key | only in Apple's Passwords (AutoFill save), never kept by the app, never on the pasteboard, never logged | n/a | item 8 |

Seed bytes, derived keys and the temporary key are overwritten (`withUnsafeMutableBytes` + `memset_s`) right after
sealing or importing, best effort.

## 3. Face ID gates

- **Approve (K8-K10):** a fresh `LAContext` evaluated right before sealing, never the app lock's grace period
  (`touchIDAuthenticationAllowableReuseDuration = 0`). Policy `.deviceOwnerAuthenticationWithBiometrics` when Face ID is
  set up; the passcode only when it is not (a thief who watched her passcode on a stolen unlocked iPhone must not be
  able to approve his own device). SEC-28 applies: only `passcodeNotSet` counts as unavailable, and then approve is
  not offered.
- "It's not me" and Remove device: no gate (fast, and harmless after item 1).
- K23 "Start with a new key": Face ID and the server's recent sign-in (D347).
- SEC-15: signing in after Locked asks Face ID before the vault opens.
- Tests: the approve path evaluates a new context each time; a cancelled Face ID seals nothing.

## 4. The protocol steps the app owns (D348, API.md 6.9)

- **New device (N):** fresh `rN` (32 bytes, `SecRandomCopyBytes`) and key pair per request; reveal only after
  `getKeyRequest` carries `approverNonce`; reveal once (a retry sends the same values); compute the number with the
  `approverNonce` it received; accept an envelope only with status `approved`.
- **Her device (O):** join only when she opens the sheet (never from a list fetched on foreground, never from a push);
  keep the commitment read **before** joining (item 2); when the reveal arrives, recompute the commitment and compare
  it with the kept one, never with one read again; a mismatch is "It's not me" (refuse). Compute the number with its
  own `rO`.
- **K7 label:** show the model from the request's Apple identifier and `signedInWith`, never a name looked up in her
  device list by `deviceId` (a thief can open a request under the id of one of her own devices).
- **Push:** `keyRequest` is a hint only: open the list, fetch `getKeyRequests`, never act on the payload.
- Tests: the vector in API.md 6.9 (`878415`) on both sides; each substitution of `mdServer.test.ts` replayed against
  `DeviceApprovalService` with a fake repository.

## 5. The envelope (HPKE, bound to its request)

Seal and open with the suite of docs/06 §3.1, base mode, `info` = ASCII `"BelloHub key request seed v1"` ‖ `requestId`
(36 lower-case ASCII) ‖ the 32 raw bytes of the commitment (O: the kept one; N: its own), no `aad`. Plaintext: the
32-byte seed and nothing else. Test: an envelope sealed for one request does not open for another.

## 6. Constant-time compares

Use a constant-time compare (fold XOR over equal-length bytes; never `==` on `Data`) for the kept commitment against
the recomputed one, the imported seed's fingerprint against the account's, and a recovery key against the seed this
device holds. None is a long-lived secret on its own, but the rule keeps every key compare in one helper
(`ConstantTime.equal`), with a test.

## 7. Which seed the new device keeps

Keep an imported seed (from an envelope or the recovery key) only if (a) its fingerprint equals
`accounts/{uid}.seedFingerprint` (constant time) and (b) when the vault already holds items, it opens at least one.
(b) matters because a compromised server can lie about the fingerprint, and a session thief's registered device can
join first and seal a seed of his choosing. Otherwise discard it and show K22. Test: a seed with the right fingerprint
that opens none of her items is refused.

## 8. Recovery key and account deletion

- Saved through the AutoFill password save for the `webcredentials` domain; read back only through AutoFill into a
  secure field; the field is cleared right after the import; the parsed bytes go through item 7.
- Deleting her account (7.1) also offers to delete the recovery key from Passwords (the shared web credential save with
  no password removes it, after the system asks her); if it cannot, the last screen tells her to delete it in Passwords.
- The open key-request items of item 2 are deleted with the account too.

## 9. `webcredentials` domain

Any password field on the `webcredentials` domain can be offered her seed by AutoFill. The booking site has none
today (grep of web/, 2026-12-11) and the apple-app-site-association is not published yet. Recommended: a host that
serves only the AASA file and no page (no forms, no scripts), so no booking page can ever be offered it; if it has to
be `bellohub.app`, `scripts/check-privacy.sh` gains a rule that web/ has no `type="password"` and no
`autocomplete` with `password`, and the CSP stays as strict as today.

## 10. Size caps before opening (SEC-29)

Before any HPKE open or Base64 decode on this path, check the decoded sizes and refuse anything else: `enc` exactly 32
bytes, `ct` exactly 48 (seed 32 + tag 16), plaintext exactly 32; `publicKey`, `nonce`, `approverNonce` and
`commitment` exactly 32; `requestId` a UUID; `getKeyRequests` at most 10 entries; the recovery key exactly its
encoded length. Tests: one over-size value per field is refused before the open.
