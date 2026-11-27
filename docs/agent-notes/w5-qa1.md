# w5-qa1 notes (QA-01: StoreKit tests)

Branch flow/w5-qa1 from flow-completeness. Scope: docs/plans/wave-5.md QA-01 (from docs/agent-notes/w4-home.md "Left"),
plus SEC-33 (docs/flows/backlog.md, assigned to QA-01).

## Done

| Item | Commits | Tests |
|---|---|---|
| QA-01 SKTestSession tests: offers, a completed purchase, Ask to Buy approved and declined, refund while the paywall is open, billing retry without grace (then the issue resolved) and with grace | 142ed300, fa5ec000, facddf9c, 33afbcf5 | `StoreKitSubscriptionProviderTests` (7), read through `SubscriptionService` + `DeviceSubscriptionVerifier` as the app builds them |
| Test-bundle copy of `Config/BelloHub.storekit` (`BelloHubTests/Resources/StoreKit/`), copied by `scripts/sync-server-contract.sh`, drift fails `--check` (run by `test.sh fast`) | 142ed300 | check-server-contract |
| SEC-33: the last proven plan state in a this-device-only Keychain item (`KeychainSubscriptionSnapshotStore`); `DefaultsSubscriptionSnapshotStore` deleted; the old UserDefaults value removed unread at launch (`DefaultsKey.legacySubscriptionSnapshot`) | 64361c68 | `KeychainSubscriptionSnapshotStoreTests` (3) |
| `Config/UnitTests.xcconfig`: `-Xcc -Wno-deprecated-declarations` for the test target only (StoreKitTest's own header uses `SKPaymentTransactionState`, deprecated in iOS 18) | fa5ec000 | build log: 0 warnings |
| Line-length warnings in Help (AccessibilityFeedbackRow, AccessibilityFeedbackMail); the merge kept flow-completeness's version of the same fix | fa5ec000, af8e621a | — |

No bug found in `Managers/Subscription`: every store event maps to the state `EntitlementRules` promises
(revoked after a refund, payment issue in billing retry, grace until the signed grace end, the plan after approval).

## Findings

- `Product.purchase()` called from a hosted unit test did not return once on the iOS 26 simulator (with
  `disableDialogs`); the same call worked in later runs for Ask to Buy. Completed purchases therefore use the session's
  `buyProduct`; Ask to Buy goes through the service (`buyProduct` skips Ask to Buy) and waits for the store to record
  the request. The suite has a one-minute limit per test so a stuck purchase never holds a run.
- A run's prices follow the simulator's storefront (one run read 14 and 149), so the offers test checks their shape.
- After a declined Ask to Buy the store may still list an older status; the test proves no yearly plan and state none.
- `scripts/lib.sh` watchdog printed "TEST SUCCEEDED" for a run it had stopped mid-test (first run, purchase stuck);
  for the coordinator: a stopped run should read as failed.

## In progress

- Nothing. Final `scripts/test.sh fast` after merging flow-completeness (af8e621a): 3268 passed, 0 failed, 0 warnings.

## Left

- Expiry while the paywall is open (time rate) and `purchase`'s own `.pending`/`.cancelled` mapping against the
  local store: still the scripted store plus the device check DV-02 (sandbox or Transaction Manager).

## Decisions (small, reversible)

- The StoreKit tests read the real clock: the local store signs real dates, so `TestClock` cannot apply.
- An Ask to Buy decline sends the app nothing; the pending note keeps its 24-hour lifetime (`PendingPurchase`).
- SEC-33 migration drops the UserDefaults snapshot instead of moving it: the point is not to trust a value a backup
  could have edited; the cost is one launch offline without the cached plan (StoreKit answers when online).

## Keys for the copywriter

- None (tests and storage only; no visible string added, changed or removed).
