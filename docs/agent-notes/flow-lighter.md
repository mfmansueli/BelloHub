# flow-lighter

Slice: make Bello Hub lighter to use without weakening the protection. Branch `flow/lighter` (from flow-completeness).

## Progress

- [-] 1. Client form: dropped by the owner (2026-11-25), reverted
- [x] 2. Lock: 5 min grace, no lock during setup
- [ ] 3. Recovery key off the everyday path (owner decision 2026-11-25, replaces the "one gentle reminder" task)
- [ ] 4. Three failing UI tests
- [ ] 5. Inventory of confirmationDialog / alert

## 1. Client form (reverted)

- Done in c498a25 (one entry per field, "Will be saved as" footnote), then the owner corrected (2026-11-25): KEEP the
  confirm phone / confirm email double entry, it makes sure she typed the client's contact correctly. Reverted
  completely in the next commit (code, tests, UI tests, strings, catalog); the branch has the double entry exactly as on
  flow-completeness.

## 2. Lock

- `LockPolicy.defaultGraceSeconds` 60 -> 300. A stored choice is kept (`normalizedGrace` only replaces unknown values).
- Root cause of the lock during onboarding: `AppLockService.sceneDidLeave/sceneDidReturn` ran in every stage, so being
  away longer than the grace period during setup called `keyManager.lock()` (keys cleared). Now RootView sends the scene
  changes through `RootViewModel.sceneDidLeave/sceneDidReturn`, and `sceneDidLeave` starts the grace period only for a
  set-up workspace. During setup the keys are never cleared by time.
- RootGate kept as is (lock wins over onboarding): during setup a lock can now only come from a missing key with data
  (`requireRestore`) or a Keychain error (`lockNow`), both of which need Locked. be44c23 kept (`clearForSignOut` on
  sign-out); RootViewModelTests.signOutFromLockedThenNewSetup still passes.
- Face ID still starts by itself on Locked (unchanged).
- Tests: AppLockServiceTests.graceSetting (default 300, stored 60 and 0 kept), .defaultGraceIsFiveMinutes;
  RootViewModelTests.noLockDuringSetup, .lockAfterSetup; RootGateTests wording. Fast: 2652 passed. UI: LockUITests,
  OnboardingUITests, OtherWorkspaceUITests: 11 passed.
- Docs: docs/06 section 4.4 (grace options, default, no time lock during setup).
