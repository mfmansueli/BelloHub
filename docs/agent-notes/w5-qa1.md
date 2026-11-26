# w5-qa1 notes (QA-01: StoreKit tests)

Branch flow/w5-qa1 from flow-completeness. Scope: docs/plans/wave-5.md QA-01 (from docs/agent-notes/w4-home.md "Left").

## Done

- SKTestSession tests for `StoreKitSubscriptionProvider`, read through `SubscriptionService` and
  `DeviceSubscriptionVerifier` as the app builds them:
  `BelloHubTests/Managers/Subscription/StoreKitSubscriptionProviderTests.swift` (offers, purchase, unverified
  signature, Ask to Buy approve and decline, refund while the paywall is open, billing retry without and with grace).
- The test bundle carries a byte-for-byte copy of `Config/BelloHub.storekit`
  (`BelloHubTests/Resources/StoreKit/BelloHub.storekit`); `scripts/sync-server-contract.sh` copies it and
  `--check` (run by `scripts/test.sh fast`) fails on drift. No project.pbxproj or build-setting change.

## In progress

- First run of the suite.

## Left

## Decisions (small, reversible)

- The StoreKit tests read the real clock: the local store signs real dates, so `TestClock` cannot apply.
- An Ask to Buy decline sends the app nothing; the pending note keeps its 24-hour lifetime (`PendingPurchase`).

## Keys for the copywriter

- None (tests only; no visible string added, changed or removed).
