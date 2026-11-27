# w5-sec2: security review of the lock cover and privacy sweep (wave 5 R4, slice SEC-2)

Branch `flow/w5-sec2` from `flow-completeness` (b18d6c00), merged with flow-completeness d1dd6624 (w5-axv, w5-copy4).
Worktree `.claude/worktrees/w5-sec2`. Scope: R4-01 (the AX-M lock cover, `LockCoverPresenter`, `RootGate.showsApp`)
against docs/06-PRIVACY-SECURITY.md, plus a privacy sweep of the R2-R4 toast work (TS-01..06), the AX-S accessibility
feedback mail and the lock-screen push texts. Nothing pushed or deployed.

## Status

| Item | State | Commit | Tests |
|---|---|---|---|
| SEC-37 app-switcher snapshot with an open sheet: `PrivacyCoverPresenter` (a window above every window, the keyboard's included, shown inside `willDeactivate`), replaces the in-tree `if scenePhase != .active { PrivacyCover() }` | done | 678c6d54 | PrivacyCoverPresenterTests (4) |
| SEC-38 lock cover hardening: the app's window kept weakly and given back after a teardown (sign-out from the cover), no touch, focus or key while covered, VoiceOver told when the cover comes up; `WindowAnchor` shared by both covers | done | 678c6d54 | LockCoverPresenterTests (3) |
| SEC-39 decrypted view state under the lock bounded: going to the background while Locked releases the app under the cover (`RootGate.appWasOpen(leavingWhile:)`); reasoning in docs/06 §4.4 | done | 678c6d54 | RootGateTests.leavingTheLockLetsTheAppGo; LockUITests.testLeavingTheLockedScreenLetsTheOpenAppGo |
| R4-02 (regression from AX-M, found here): after an unlock over the kept app, notifications, the Apple Calendar mirror and the agenda digest stayed stopped (Home and Alerts loading, badge and reminders frozen); `MainView` `.task(id: lock.isLocked)` starts them again | done | 678c6d54 | LockUITests.testUnlockingOverHomeBringsItsVisitsBack |
| R4-03: a notification tapped while locked over the app opened its item under the cover; now waits for the unlock | done | 678c6d54 | build (logic is one guard) |
| SEC-40 toast and announcement sweep (TS-01..06) | done, no finding | | existing ToastStringsTests |
| SEC-41 AX-S mail and lock-screen texts | done, no finding; new test | 678c6d54 | PushAlertStringsTests.lockScreenTextsTakeOnlyCounts |
| docs/06 §4.4 and §11, backlog SEC-37..41 + R4-01..03, docs/14 H23 step 13, DESIGN.md, flow map 1.0, wave-5 AX-M row | done | 68efe00b, a flow-map commit, merge 05bcbcf2 | |

## Findings (R4-01 questions answered)

1. **While Locked, can anything under the cover be read?**
   - VoiceOver, Switch Control, Speak Screen: no; the app's window is `accessibilityElementsHidden` and the cover's
     host is `accessibilityViewIsModal` (AX-M). Now also posts `screenChanged` when the cover comes up.
   - Full Keyboard Access and a hardware keyboard: the cover is the key window, so key commands (AX-M's Return and
     Escape) go to its responder chain only; the app's window now also has `isUserInteractionEnabled = false`, which
     takes it out of the focus engine and hit-testing (SEC-38).
   - Large Content Viewer: needs a long press on the app's window; touches land on the cover. No path.
   - App-switcher snapshot: **was a leak** (SEC-37), with or without the lock: `PrivacyCover` sat in RootView's ZStack,
     under any sheet. Fixed with a window of its own. With the lock up the snapshot shows Locked or the mark either way.
   - Handoff and state restoration: the app uses no `NSUserActivity`, `SceneStorage`, restoration ids, Spotlight,
     App Intents, widgets or Live Activities (grep of BelloHub/); nothing of a screen leaves the process.
   - **Bug found on the way (SEC-38):** `hide` gave the window back through `anchor.window`; after a sign-out from the
     Locked cover the anchor can be gone first, which would have left Welcome hidden from VoiceOver.
2. **Vault keys and decrypted view state.** `AppLockService.lockNow` still calls `KeyManager.lock` (holder cleared);
   the stage change still stops and clears the vault-reading services. The text already on screen under the cover is
   kept only while she is in front of the Locked screen: going to the background while Locked now releases it
   (SEC-39). Reasoning written in docs/06 §4.4: same exposure as the grace period, reading it needs code inside the
   process, which would take the keys too. Trade-off: a sheet half-typed behind a lock she walked away from is lost.
3. **Toasts and VoiceOver announcements (D76).** 196 `show` / `showOnReturn` / `showResult` / `showWorking` /
   `finish` / `announce` calls and 13 `announcesScreen` result titles read: every text is a static key or takes a
   count (import counts, "Offered to N people"); `RequestOutcomeAnnouncement` says "the client", never her name. No
   non-`toast.*` key used as a toast takes a text argument. Note: a toast raised by a screen under the Locked window
   shows on Locked (the cover has the same `ToastService`); generic by D76, so no leak.
   **AX-S mail**: app version and build, the hardware model from `uname` ("iPhone16,1", never the device's name),
   iOS version, interface language, setting names (Dark Mode is listed with them; appearance, harmless); fixed subject;
   she sees the draft in Mail. Nothing else.
4. **Lock-screen push texts.** The server sends a `loc-key` and no `loc-args` (`fcmMessage.ts`); the ten keys
   including `push.booking.attempt` are placeholder-free (existing test). Local notifications (`NotificationTexts`)
   and the mailbox alert (`MailboxNotification`) take counts only. New test: every `push.*` and `notification.*` text
   in the 14 localizations takes counts only.

## Decisions taken (small, reversible)

1. **The privacy cover is a window, shown from the scene's notifications** (`willDeactivate`, `didEnterBackground`
   show; `didActivate` hides), not from SwiftUI's `scenePhase`: the window is up inside the callback, before the
   snapshot. Same moments as before (Face ID sheet, Control Center, permission prompts): she sees the mark behind
   them, as she already did over screens without a sheet. Undo: `.privacyCover()` back to the ZStack line.
2. **Its level is above the keyboard's window** (`.alert + 10_000_000`), so a suggestion bar showing the typed word
   is not in the snapshot. Unverified on a device: H23 step 13.
3. **A lock she leaves in the background lets the app under it go** (SEC-39). Keeps AX-M's WCAG 2.2.5 gain for the
   common case (back after the grace period, Face ID straight away) and bounds the decrypted view state to the time
   she is looking at Locked. Undo: `RootGate.appWasOpen(leavingWhile:)` returning `before`.
4. **R4-02 fix lives in `MainView`** (`.task(id: lock.isLocked)`), next to where notifications and calendar already
   started; the digest is started there too (idempotent; Home, Alerts and Follow-ups still start it themselves).
5. **Kept AX-M's design** (not reverted to `stage == .app`): with the bound above the residual matches the grace
   period, which docs/06 already accepts.

## Device checks for the owner (R4-01 cannot close without them)

docs/14 H23 step 13: the app switcher with a record and a focused field (mark only, no keyboard or suggestion bar);
VoiceOver and a Bluetooth keyboard on Locked over a sheet; Face ID and passcode unlock (passcode screen above the mark);
leave from Locked and come back (fresh app). Simulator check done here: after a trip to Settings and back the cover
hides (not stuck); the snapshot itself cannot be captured on the simulator from the command line.

## Keys for the copywriter

None added, changed or removed (no visible text in this slice).

## Tests

- `scripts/test.sh fast` on 678c6d54: **3421 passed, 0 failed** (9 new).
- `scripts/test.sh only BelloHubUITests/LockUITests`: **8 passed, 0 failed** (2 new), result
  build/results/test-Full-20261127-045819.xcresult. The first three tries failed before any test ("Timed out waiting for
  AX loaded notification", the runner on the shared iPhone 17 simulator, as w5-axv saw at 03:40); a shutdown of that
  simulator (no xcodebuild running) fixed it.
- After merging flow-completeness d1dd6624 (one doc conflict in wave-5.md, AX-M and AX-V rows, both kept):
  `scripts/test.sh fast` on 05bcbcf2: **3442 passed, 0 failed**, gates green.

## Left

- Owner device pass H23 step 13 (DV-01).
- Not run here (coordinator's wave end): audits, smoke, full, check-warnings.
