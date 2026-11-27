# w5-lp8: iCloud sync of the vault on at launch (LP-08, D102)

Branch `flow/w5-lp8` from `flow-completeness` fd8b334b. Scope: docs/plans/wave-5.md row LP-08; docs/02 D2, D63,
D102; docs/06; docs/13 §2 flow 19. Legal, store and web texts are w5-icl's (not touched here).

## Status

| Item | State | Commit |
|---|---|---|
| Sync on: `VaultService.live` with `VaultCloud.containerID`, fallback to this iPhone only | done | 6eb985ec |
| CloudKit encrypted values on every column but `blob` (no migration: same version hash) | done | 6eb985ec |
| Remote imports reload the vault lists (`CloudKitImportRelay`) | done | 6eb985ec |
| `SyncStatusService` with the iCloud account (`CloudKitAccountMonitor`), in the environment from launch | done | 6eb985ec |
| Privacy "In your iCloud" row with every state + footnote; Home iCloud-full line (`ICloudSyncLines`) | done | 6eb985ec |
| About you: records from iCloud on a new iPhone with no backup, "Open my workspace" | done | 6eb985ec |
| Wipes: `VaultWipeScope` (account deletion deletes the synced zone, workspace erase only the items) | done | 6eb985ec |
| In-app texts that said "only on this iPhone" / "no iCloud copy" (w5-lp8.json, 29 keys) | done | 6eb985ec |
| `-initCloudKitSchema` (Debug) + `run-device.sh` launch arguments, for H2 | done | 39872fc1 |
| Entitlements check in `check-project-settings.sh` (container, CloudKit, one entitlements file) | done | 39872fc1 |
| docs: D2 state, docs/06 §1, §2, §4.3, §4.5 (new), §10, §12; docs/14 item 9, H2, H3; DESIGN.md; docs/13 flow 19; spike; flows rows | done | 39872fc1 |
| Tests: fast 3475/3475 (one StoreKit grace test flaked once, passed in the rerun); `only` ICloudSyncUITests 5, OnboardingUITests 9, AccountUITests 12, StoreKitSubscriptionProviderTests: 33/33 | done | 2c+ fixes |
| merge flow-completeness (docs/02 only, no conflict) | done | |

## Decisions (owner delegation, D66 rule)

1. **Home shows only "iCloud is full"**; signed out of iCloud, offline, error are said in Privacy only. Some
   professionals keep iCloud off on purpose, and a daily Home warning would nag (D63's rule). Reversible.
2. **CloudKit encrypted values for the clear columns** (names, visit times, the `plain` JSON): with them nothing in the
   CloudKit copy is readable by Apple, with or without Advanced Data Protection; docs/06 accepts class O there anyway,
   and class S is sealed by the app first (docs/06 §4.5 has the reasoning). Not reversible after the Production deploy
   (H2): a CloudKit field cannot change its encryption.
3. **Account deletion deletes the CloudKit zone** (best effort; offline the item deletions go later and the seed is
   gone from iCloud Keychain, so leftovers cannot be opened). **Erasing another Apple ID's workspace** deletes the
   items only: they are mirrored to the iCloud this iPhone is signed in to, normally that professional's own. A
   local-only erase cannot exist while the store syncs (the next import would bring everything back), so the
   confirmation now says "deleted from this iPhone and from the iCloud it syncs with, for good". Tests:
   `VaultCloudSyncTests` with `FakeZoneEraser`.
4. **Fallback**: if the store cannot open with CloudKit (a build without the entitlement), it opens on this iPhone only
   and Privacy says "Not syncing. Your records are on this iPhone and in its backup", rather than the storage error.
5. **Restore without a backup** (About you): polls the profile every 3 s while the step is open and the vault syncs with
   an account; "Open my workspace" ends the setup without writing anything (no second profile). Continue stays the
   primary action.
6. The iPhone backup is unchanged (not excluded): it is the safety net when iCloud is off or full. Its operational part
   is under Apple's backup encryption (end-to-end with ADP only), as before; said in docs/06 §4.5 for the texts slice.

## For w5-icl (texts) and the coordinator: what is true now

- iCloud sync is **on** in every build (Debug: Development environment; TestFlight/App Store: Production after H2).
- CloudKit copy: sensitive part sealed by the app (AES-256-GCM, key in iCloud Keychain) **and** every column a CloudKit
  encrypted value (end-to-end, keys in iCloud Keychain). Apple sees only metadata (record count, sizes, change times).
  Bello Hub sees nothing. Allowed wording: "encrypted", "sealed by the app", "the key stays in your iCloud Keychain";
  still forbidden: "Apple can never access" (docs/06 §12).
- The vault follows the iPhone's iCloud account, not the Bello Hub account.
- Delete account: removed from this iPhone, her iCloud (zone deleted; offline, deletions go later; the seed leaves
  iCloud Keychain at once) and Bello Hub. Delete one client: from this iPhone and her iCloud. Erase another workspace:
  from this iPhone and the iCloud it syncs with.
- iPhone backup: still carries the vault (sensitive part sealed).

## Left / to check

- H2 (owner): `scripts/run-device.sh "<iPhone>" -initCloudKitSchema`, then deploy to Production (docs/14 H2, OW-04).
- H3 (owner): the two-iPhone check, docs/14 H3. Watch step 3 (an edit from the other iPhone appears without reopening
  the screen?): the import relay reloads every vault stream, but services that load once (profile, settings) may need
  the screen reopened; and step 8 (iOS may remove the synced copy from an iPhone that signs out of iCloud).
- Not changed (still true): `account.signOut.subtitle`, `more.signOut.confirmMessage`, `sessionExpired.message`,
  `locked.help.message` ("records stay on this iPhone": they do), `export.*` ("made on this iPhone"),
  `treatmentFlow.organizing.promise` / `treatmentFlow.register.manualNote` (about the on-device AI and a private note;
  AI is hidden in v1), `catalog.sample.*` (Design Catalog, DEBUG only), `recoveryKey.subtitle`,
  `help.topic.recoveryKey.answer` (restore and transfer still true).

## Keys for the copywriter

Batch `Config/Locale/strings/w5-lp8.json` (English + 12 hand-written drafts; translator pass wanted, Arabic COPY-01
neutral forms used where the old values had feminine verbs).
- Added: privacy.icloud.status.synced, privacy.icloud.status.syncing, privacy.icloud.status.offline, privacy.icloud.status.signedOut, privacy.icloud.status.full, privacy.icloud.status.error, privacy.icloud.status.off, privacy.where.icloud.note, syncNotice.iCloudFull, onb.welcomeBack.iCloud.message, onb.welcomeBack.iCloud.looking, onb.welcomeBack.iCloud.foundTitle, onb.welcomeBack.iCloud.foundMessage, onb.welcomeBack.iCloud.open.
- Changed (moved here from their old batches): privacy.where.icloud, help.topic.whereData.answer, onb.welcomeBack.message, onb.welcomeBack.messageWithLink, consent.subtitle, health.forms.footnote, consent.document.hint, clientEdit.deleteData.dialogMessage, help.topic.deleteClient.answer, account.delete.offer.message, account.delete.done.deviceOnly, account.delete.done.server, otherWorkspace.erase.confirmMessage, toast.clients.deleted, onb.signIn.create.subtitle.
- Removed: privacy.where.icloud.subtitle (replaced by privacy.where.icloud.note).
