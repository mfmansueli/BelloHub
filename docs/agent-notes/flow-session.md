# Agent notes: flow/session (entry, account, notification routing)

Worktree: .claude/worktrees/flow-session, branch flow/session (from flow-completeness c27cc66).
Items in order: ENTRY-ACCOUNT-02, 03+D-B, 08, 09, 10, 07, 04+14+D-C, then theme T1 (notification routing).

## ENTRY-ACCOUNT-02 · resumed setup installs the vault keys
- RootViewModel.start: a signed-in session without a finished setup now calls `keyManager.prepare(createIfMissing: false)`.
  A missing key is created again only while the vault has no client; with clients it goes to Locked with
  `failure == .keyMissing` (restore with the 12 words) through the new `AppLockService.requireRestore()`.
- `try?` around prepare is gone: a Keychain error locks (`lockNow`), and Locked's Unlock reads the key again.
- RootGate: the lock now wins over the onboarding. Found while fixing: leaving the app for longer than the grace period
  during the onboarding ran `keyManager.lock()` (keys cleared) while the setup stayed on screen, the same symptom as
  02. RootGateTests changed accordingly (the old test asserted "setup even if locked").
- RootViewModel takes `vault` (VaultService) for the emptiness check.
- Tests: BelloHubTests/Screens/Main/RootViewModelTests.swift (new; resumed setup with seed, without seed and no data,
  without seed and data, first sign-in).
- ASSUMPTION-1: a resumed setup whose key is missing and whose vault has no client may start a new key (nothing sealed
  can be lost); with any client it must restore.
