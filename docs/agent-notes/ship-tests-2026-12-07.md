# Ship tests of the forms wave, 2026-12-07 (flow/forms at b2244f753 Merge flow/forms-words4: native pass of the welcome loop and the last forms words (LANG-51, 2026-12-07))

Each run: exit code, time, the tail of its output and every line naming a failure, error or warning. Full output: build/logs/ship-<name>.txt.

## firebase: exit 0 (07:26 to 07:29)

```
ok   lint   [build/logs/firebase-lint-20261207-072641.log]
ok   typecheck   [build/logs/firebase-typecheck-20261207-072641.log]
ok   build   [build/logs/firebase-build-20261207-072641.log]
ok   audit   [build/logs/firebase-audit-20261207-072641.log]
ok   unit ( Tests 1192 passed (1192))   [build/logs/firebase-unit-20261207-072641.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 508 passed (508))   [build/logs/firebase-rules-and-use-cases-20261207-072641.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261207-072641.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261207-072641.log]
Firebase checks passed
--- tail ---
ok   lint   [build/logs/firebase-lint-20261207-072641.log]
ok   typecheck   [build/logs/firebase-typecheck-20261207-072641.log]
ok   build   [build/logs/firebase-build-20261207-072641.log]
ok   audit   [build/logs/firebase-audit-20261207-072641.log]
ok   unit ( Tests 1192 passed (1192))   [build/logs/firebase-unit-20261207-072641.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 508 passed (508))   [build/logs/firebase-rules-and-use-cases-20261207-072641.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261207-072641.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261207-072641.log]
Firebase checks passed
```

## web: exit 0 (07:29 to 07:39)

```
Full log: build/logs/test-web-full-20261207-072956.log
--- tail ---
Full log: build/logs/test-web-full-20261207-072956.log
  ok   pages en           grade 3.0 (target <= 8), 4366 words in 650 strings
  ok   pages en-GB        grade 2.9 (target <= 8), 4372 words in 650 strings
  ok   pages pt-BR        ease 54 (target >= 50), 4397 words in 650 strings
  ok   e-mails en         grade 5.3 (target <= 8), 423 words in 32 strings
  ok   e-mails pt-BR      ease 52 (target >= 50), 450 words in 32 strings
  ok   initial JavaScript                   67.5 KB gzip  (budget 80 KB)
  lighthouse /maria: performance 0.99, accessibility 0.96, best practices 1.00 (median of 3)
  lighthouse /m/<token>: performance 0.99, accessibility 1.00, best practices 1.00 (median of 3)
** WEB TESTS SUCCEEDED (full) **
```

## full: exit 1 (07:39 to 09:30)

```
Full log: build/logs/test-Full-unit-20261207-073935.log
Progress: 5123/5651 tests, 10 failed, 5m06s elapsed, ETA 0m31s (test-Full-unit-20261207-073935.log)
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-07 07:42:37.959192+0100 BelloHub[75794:52975707] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x107744d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-07 07:42:37.959546+0100 BelloHub[75794:52975707] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x107744d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
━ Test "The search for faces answers on a picture without one" recorded a known issue at PostRendererTests.swift:173:33: Caught error: Error Domain=com.apple.Vision Code=9 "Could not create inference context" UserInfo={NSLocalizedDescription=Could not create inference context}
2026-12-07 07:43:06.156112+0100 BelloHub[75794:52974631] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-07 07:43:06.160860+0100 BelloHub[75794:52974631] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-07 07:43:06.164308+0100 BelloHub[75794:52974631] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-07 07:43:06.164638+0100 BelloHub[75794:52974631] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-07 07:43:10.702996+0100 BelloHub[75794:52975656] [general] <NSItemProvider 0x7030264850> Finished loading data representation for type identifier 'public.jpeg' with error: Error Domain=NSItemProviderErrorDomain Code=-1000 "Cannot load representation of type public.jpeg" UserInfo={NSLocalizedDescription=Cannot load representation of type public.jpeg, NSUnderlyingError=0x174424e60 {Error Domain=BelloHubTests.PostShareItemTests.(unknown context at $127975ac8).Failure Code=1 "(null)"}}
✘ Test "What she writes is kept a moment later, apart from her forms" recorded an issue at FormBuilderDraftTests.swift:46:9: Expectation failed: await Wait.untilMain { builder.autosave == .saved(formsNow) }
✘ Test "What she writes is kept a moment later, apart from her forms" recorded an issue at FormBuilderDraftTests.swift:47:9: Expectation failed: await repository.customFormDrafts().map(\.form.title) == ["Skin"]
✘ Test "What she writes is kept a moment later, apart from her forms" recorded an issue at FormBuilderDraftTests.swift:48:9: Expectation failed: forms.forms.isEmpty && forms.newFormDrafts.map(\.id) == [makeID(90)]
✘ Test "What she writes is kept a moment later, apart from her forms" failed after 78.280 seconds with 3 issues.
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-07 07:43:36.624706+0100 BelloHub[75794:52979430] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x1782f56c0> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134407 "Request 'D13E633B-011E-4C11-95FF-E93010EEB026' was cancelled because the store was removed from the coordinator." UserInfo={NSLocalizedFailureReason=Request 'D13E633B-011E-4C11-95FF-E93010EEB026' was cancelled because the store was removed from the coordinator.}
2026-12-07 07:43:36.627330+0100 BelloHub[75794:52979430] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:]_block_invoke(2329): The store was removed before the mirroring delegate could recover from an error:
2026-12-07 07:43:43.543968+0100 BelloHub[75794:52979437] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x1782f49a0> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-07 07:43:43.549979+0100 BelloHub[75794:52979437] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x1782f49a0> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
✘ Suite "Form builder draft" failed after 118.222 seconds with 3 issues.
2026-12-07 07:44:07.460366+0100 BelloHub[75794:52981593] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x1782f4ee0> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134060 "A Core Data error occurred." UserInfo={NSLocalizedFailureReason=The mirroring delegate could not initialize because it's store was removed from the coordinator.}
2026-12-07 07:44:07.463724+0100 BelloHub[75794:52981593] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:]_block_invoke(2329): The store was removed before the mirroring delegate could recover from an error:
2026-12-07 07:44:07.575148+0100 BelloHub[75794:52981593] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x1782f4460> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-07 07:44:07.575211+0100 BelloHub[75794:52981593] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x1782f4460> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
✘ Test "Every control writes its value into the stored no-show policy" recorded an issue at PolicyViewModelTests.swift:134:9: Expectation failed: service.setup.noShow == expected
✘ Test "Every control writes its value into the stored no-show policy" failed after 138.132 seconds with 1 issue.
✘ Test "Every control writes its value into the stored cancellation policy" recorded an issue at PolicyViewModelTests.swift:58:9: Expectation failed: service.setup.cancellation == expected
✘ Test "Every control writes its value into the stored cancellation policy" failed after 138.180 seconds with 1 issue.
✘ Suite "Policy ViewModels" failed after 138.819 seconds with 2 issues.
2026-12-07 07:44:29.756594+0100 BelloHub[75794:52982196] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x107747d40> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-07 07:44:29.756643+0100 BelloHub[75794:52982196] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x107747d40> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
✘ Test "Ask to Buy approved: no plan while it waits, then the plan arrives through the store's updates" recorded an issue at StoreKitSubscriptionProviderTests.swift:224:20: Expectation failed: session.allTransactions().last { $0.pendingAskToBuyConfirmation }
✘ Test "Ask to Buy approved: no plan while it waits, then the plan arrives through the store's updates" failed after 39.400 seconds with 1 issue.
✘ Test "A refund while the paywall is open takes the plan away through the store's updates" recorded an issue at StoreKitSubscriptionProviderTests.swift:229:20: Expectation failed: session.allTransactions().last { $0.productIdentifier == id }
✘ Test "A refund while the paywall is open takes the plan away through the store's updates" failed after 8.742 seconds with 1 issue.
✘ Suite "StoreKitSubscriptionProvider" failed after 220.888 seconds with 2 issues.
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" recorded an issue at WelcomeLoopSnapshotTests.swift:22:29: Issue recorded
✘ Test "Every still and its caption fit in every language, theme, text size and width" failed after 363.104 seconds with 12 issues.
✘ Suite "WelcomeLoop snapshots" failed after 363.779 seconds with 12 issues.
✘ Test run with 5651 tests in 972 suites failed after 370.860 seconds with 20 issues (including 1 known issue).
** TEST FAILED **
Result: Failed: 5644 passed, 6 failed, 0 skipped, 1 expected failures in 518 s
  failed: StoreKitSubscriptionProviderTests/askToBuyApproved()
    Expectation failed: session.allTransactions().last { $0.pendingAskToBuyConfirmation }
  failed: FormBuilderDraftTests/autosaves()
    Expectation failed: await Wait.untilMain { builder.autosave == .saved(formsNow) }
  failed: PolicyViewModelTests/cancelControls()
    Expectation failed: service.setup.cancellation == expected
  failed: PolicyViewModelTests/noShowControls()
    Expectation failed: service.setup.noShow == expected
  failed: StoreKitSubscriptionProviderTests/refundWhilePaywallIsOpen()
    Expectation failed: session.allTransactions().last { $0.productIdentifier == id }
  failed: WelcomeLoopSnapshotTests/sweep()
    Issue recorded: WelcomeLoop · consent: “ريم خالد” overlaps “موقَّعة · اليوم”, in 9 of 126 cells: ar · accessibility3 · 375 · dark; ar · xxxLarge · 375 · light; ar · default · 375 · contrast and 6 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/snapshots/WelcomeLoop/01-consent-overlap-ar-accessibility3-375-dark.png
Result bundle: build/results/test-Full-unit-20261207-073935.xcresult
Full log: build/logs/test-Full-ui-20261207-074825.log
Progress: 0/449 tests, 0 failed, 5m05s elapsed, ETA 1h44m (test-Full-ui-20261207-074825.log)
Progress: 69/449 tests, 0 failed, 10m13s elapsed, ETA 56m19s (test-Full-ui-20261207-074825.log)
Progress: 87/449 tests, 0 failed, 15m16s elapsed, ETA 1h03m (test-Full-ui-20261207-074825.log)
Progress: 87/449 tests, 0 failed, 20m22s elapsed, ETA 1h24m (test-Full-ui-20261207-074825.log)
Progress: 108/449 tests, 0 failed, 25m25s elapsed, ETA 1h20m (test-Full-ui-20261207-074825.log)
Progress: 131/449 tests, 0 failed, 30m28s elapsed, ETA 1h13m (test-Full-ui-20261207-074825.log)
Progress: 154/449 tests, 0 failed, 35m32s elapsed, ETA 1h08m (test-Full-ui-20261207-074825.log)
Progress: 198/449 tests, 0 failed, 40m37s elapsed, ETA 51m29s (test-Full-ui-20261207-074825.log)
Progress: 221/449 tests, 0 failed, 45m40s elapsed, ETA 47m06s (test-Full-ui-20261207-074825.log)
Progress: 244/449 tests, 0 failed, 50m44s elapsed, ETA 42m37s (test-Full-ui-20261207-074825.log)
Progress: 244/449 tests, 0 failed, 55m48s elapsed, ETA 46m52s (test-Full-ui-20261207-074825.log)
Progress: 267/449 tests, 0 failed, 1h00m elapsed, ETA 41m28s (test-Full-ui-20261207-074825.log)
Progress: 290/449 tests, 0 failed, 1h05m elapsed, ETA 36m07s (test-Full-ui-20261207-074825.log)
Progress: 311/449 tests, 0 failed, 1h10m elapsed, ETA 31m28s (test-Full-ui-20261207-074825.log)
Progress: 329/449 tests, 0 failed, 1h15m elapsed, ETA 27m41s (test-Full-ui-20261207-074825.log)
Progress: 350/449 tests, 0 failed, 1h20m elapsed, ETA 22m54s (test-Full-ui-20261207-074825.log)
Progress: 372/449 tests, 0 failed, 1h26m elapsed, ETA 17m48s (test-Full-ui-20261207-074825.log)
Progress: 392/449 tests, 0 failed, 1h31m elapsed, ETA 13m14s (test-Full-ui-20261207-074825.log)
Progress: 413/449 tests, 0 failed, 1h36m elapsed, ETA 8m22s (test-Full-ui-20261207-074825.log)
Progress: 434/449 tests, 0 failed, 1h41m elapsed, ETA 3m29s (test-Full-ui-20261207-074825.log)
Result: Passed: 392 passed, 0 failed, 79 skipped, 0 expected failures in 6099 s
Result bundle: build/results/test-Full-ui-20261207-073935.xcresult
--- tail ---
  failed: FormBuilderDraftTests/autosaves()
    Expectation failed: await Wait.untilMain { builder.autosave == .saved(formsNow) }
  failed: PolicyViewModelTests/cancelControls()
    Expectation failed: service.setup.cancellation == expected
    service.setup.cancellation → CancellationPolicy(freeWindowHours: 48, clientCanReschedule: false, maxReschedules: nil, afterWindowCancel: BelloHub.AfterWindowCancel.allow, afterWindowReschedule: BelloHub.AfterWindowReschedule.request, askConfirmation: false, graceMinutes: 15)
    expected → CancellationPolicy(freeWindowHours: 48, clientCanReschedule: false, maxReschedules: nil, afterWindowCancel: BelloHub.AfterWindowCancel.message, afterWindowReschedule: BelloHub.AfterWindowReschedule.message, askConfirmation: true, graceMinutes: 20)
  failed: PolicyViewModelTests/noShowControls()
    Expectation failed: service.setup.noShow == expected
    service.setup.noShow → NoShowPolicy(isOn: true, limit: 4, action: BelloHub.NoShowAction.approveNewBookings, lateCancelCounts: true, countingMonths: 12)
    expected → NoShowPolicy(isOn: true, limit: 4, action: BelloHub.NoShowAction.approveNewBookings, lateCancelCounts: true, countingMonths: 6)
  failed: StoreKitSubscriptionProviderTests/refundWhilePaywallIsOpen()
    Expectation failed: session.allTransactions().last { $0.productIdentifier == id }
  failed: WelcomeLoopSnapshotTests/sweep()
    Issue recorded: WelcomeLoop · consent: “ريم خالد” overlaps “موقَّعة · اليوم”, in 9 of 126 cells: ar · accessibility3 · 375 · dark; ar · xxxLarge · 375 · light; ar · default · 375 · contrast and 6 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/snapshots/WelcomeLoop/01-consent-overlap-ar-accessibility3-375-dark.png
Result bundle: build/results/test-Full-unit-20261207-073935.xcresult
Full log: build/logs/test-Full-ui-20261207-074825.log
Tests: 449 to run (0 unit, 449 UI on 2 clones), expected about 1h49m from the last runs' durations
Progress: 0/449 tests, 0 failed, 5m05s elapsed, ETA 1h44m (test-Full-ui-20261207-074825.log)
Progress: 69/449 tests, 0 failed, 10m13s elapsed, ETA 56m19s (test-Full-ui-20261207-074825.log)
Progress: 87/449 tests, 0 failed, 15m16s elapsed, ETA 1h03m (test-Full-ui-20261207-074825.log)
Progress: 87/449 tests, 0 failed, 20m22s elapsed, ETA 1h24m (test-Full-ui-20261207-074825.log)
Progress: 108/449 tests, 0 failed, 25m25s elapsed, ETA 1h20m (test-Full-ui-20261207-074825.log)
Progress: 131/449 tests, 0 failed, 30m28s elapsed, ETA 1h13m (test-Full-ui-20261207-074825.log)
Progress: 154/449 tests, 0 failed, 35m32s elapsed, ETA 1h08m (test-Full-ui-20261207-074825.log)
Progress: 198/449 tests, 0 failed, 40m37s elapsed, ETA 51m29s (test-Full-ui-20261207-074825.log)
Progress: 221/449 tests, 0 failed, 45m40s elapsed, ETA 47m06s (test-Full-ui-20261207-074825.log)
Progress: 244/449 tests, 0 failed, 50m44s elapsed, ETA 42m37s (test-Full-ui-20261207-074825.log)
Progress: 244/449 tests, 0 failed, 55m48s elapsed, ETA 46m52s (test-Full-ui-20261207-074825.log)
Progress: 267/449 tests, 0 failed, 1h00m elapsed, ETA 41m28s (test-Full-ui-20261207-074825.log)
Progress: 290/449 tests, 0 failed, 1h05m elapsed, ETA 36m07s (test-Full-ui-20261207-074825.log)
Progress: 311/449 tests, 0 failed, 1h10m elapsed, ETA 31m28s (test-Full-ui-20261207-074825.log)
Progress: 329/449 tests, 0 failed, 1h15m elapsed, ETA 27m41s (test-Full-ui-20261207-074825.log)
Progress: 350/449 tests, 0 failed, 1h20m elapsed, ETA 22m54s (test-Full-ui-20261207-074825.log)
Progress: 372/449 tests, 0 failed, 1h26m elapsed, ETA 17m48s (test-Full-ui-20261207-074825.log)
Progress: 392/449 tests, 0 failed, 1h31m elapsed, ETA 13m14s (test-Full-ui-20261207-074825.log)
Progress: 413/449 tests, 0 failed, 1h36m elapsed, ETA 8m22s (test-Full-ui-20261207-074825.log)
Progress: 434/449 tests, 0 failed, 1h41m elapsed, ETA 3m29s (test-Full-ui-20261207-074825.log)
** TEST EXECUTE SUCCEEDED **
Result: Passed: 392 passed, 0 failed, 79 skipped, 0 expected failures in 6099 s
Result bundle: build/results/test-Full-ui-20261207-073935.xcresult
```

## warnings: exit 0 (09:30 to 09:53)

```
project.pbxproj has no inline build settings
Privacy checks passed
Accessibility checks passed
Full log: build/logs/check-sim-debug-20261207-093051.log
** BUILD SUCCEEDED **
Full log: build/logs/check-device-debug-20261207-093423.log
** BUILD SUCCEEDED **
Full log: build/logs/check-sim-release-20261207-093757.log
** BUILD SUCCEEDED **
Full log: build/logs/check-tests-20261207-094654.log
** TEST BUILD SUCCEEDED **
Zero warnings on simulator, device, Release and the test targets.
--- tail ---
project.pbxproj has no inline build settings
knownRegions lists the fourteen localizations
Info.plist fragment lists the fourteen localizations and remote-notification
test plans name only tests that exist
Full skips exactly the Audit plan's tests
the per-configuration backend is consistent
aps-environment is production outside Debug
the iCloud container iCloud.com.bellohub is in the entitlements of every configuration
Privacy checks passed
Accessibility checks passed
== Simulator, Debug
Full log: build/logs/check-sim-debug-20261207-093051.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Device, Debug
Full log: build/logs/check-device-debug-20261207-093423.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Simulator, Release
Full log: build/logs/check-sim-release-20261207-093757.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Test targets
Full log: build/logs/check-tests-20261207-094654.log
** CLEAN SUCCEEDED **
** TEST BUILD SUCCEEDED **
Zero warnings on simulator, device, Release and the test targets.
```

Done at 09:53. Free disk: 105Gi


## Follow-up: the six unit failures, causes and fixes (2026-12-07, 09:55 to 11:07)

Commits 2f6e1ff5d and 5ec933dff on flow/forms.

### WelcomeLoopSnapshotTests/sweep (12 overlaps: ar, hi, de)

No word was too long: nothing for the translator. Every finding was a text the stage kept in its tree although it
did not show, lying under a shown one, which the sweep cannot tell from an overlap:

- the agenda's "Today", other clients' names and 10:00 at opacity 0 once the agenda steps back (ar "ريم خالد" under
  "موقَّعة · اليوم", hi "आज" under the avatar's "प्रिश", hi "सुबह 10:00" under the consent's "I agree");
- the follow-up's "Message ready" at opacity 0 under "Message sent" (hi);
- the booking page under the consent page: only the next page counted as covering it;
- the record's follow-up row and photo row ("Nachher", "متابعة بعد 4 أسابيع") under the open, opaque WhatsApp chat.

Fix (WelcomeLoopAgenda, Record, ClientPhone, Compare, Scene): each of those is left out while it does not show, keeping
its place, as the scene's other pieces already were. Nothing visible changes. Everyday sweep 0 findings; full sweep
(`scripts/test.sh snapshots WelcomeLoopSnapshotTests`, 6 states x 378 cells, 3456 drawings) 0 findings.

### The five tests that failed under load

One root cause: main-actor congestion against wall-clock waits. Swift Testing starts all 5651 tests at once and most
are `@MainActor`, so every main-actor step of a test waits behind the others' steps (in a clean Fast run the median
test takes 24 s, p90 47 s). In the ship run about 100 component sweeps also drew side by side, each yielding only
between cells, so every step of another test waited behind a drawing of each sweep. Tests that needed many steps ran
out of their 60 s (`Wait`) or 20 s budgets with the work half done (the policy tests had 3 of 7 and 4 of 5 saves
stored). Measured with the same suites beside all 44 snapshot suites: Form builder draft 30.6 s, Policy ViewModels
42.9 s, StoreKit 66.1 s with sweeps side by side; 1.5 s, 2.4 s and 5.0 s with one sweep at a time.

- Snapshot sweeps (all five): `SnapshotTurn` lets one sweep draw at a time (first come, first served), and a sweep
  yields after every drawing. Same main-actor work in all; the unit run went from 370 s to about 240 s.
- PolicyViewModelTests cancelControls / noShowControls: the controls' saves were unstructured tasks the test could only
  poll for. `BookingSetupEditor.change(_:toasts:)` now owns that fire-and-forget (the three booking ViewModels each
  spelled it out) and keeps the last change, which ends after every earlier one; `changesSettled()` awaits them. The
  tests await it instead of polling (no clock). New `BookingSetupEditorTests/quickChanges`.
- FormBuilderDraftTests/autosaves (and /copy): the delay was already injected (1 ms); the test now awaits the autosave
  task itself instead of polling.
- StoreKitSubscriptionProviderTests/refundWhilePaywallIsOpen: the plan was active but `allTransactions()` did not
  list the purchase yet; the refund now names the id `buyProduct` returned. The renewal test waits for the store to
  list its transaction before reading it.
- StoreKitSubscriptionProviderTests/askToBuyApproved: the pending request never appeared within 20 s because the
  purchase's main-actor steps were starved; with the sweeps taking turns it appears in about 1 to 6 s (2.6 s in both
  Fast runs below). The wait on the store stays (an external process; a condition with a limit is the only way).

### Results

- `scripts/test.sh only` WelcomeLoop + the 3 suites: 37 passed.
- Same 3 suites + all 44 snapshot suites, `--repeat 5`: every repetition of the five tests passed (stopped after
  the flaky suites' 5 repetitions; the rest only repeated sweeps).
- The 3 suites + all 24 BookingSettings suites, `--repeat 5`: 167 tests x 5, 0 failed.
- `scripts/test.sh fast`: 5650 passed + 1 known issue (before the second commit); then twice more after it:
  5651 passed + 1 known issue each (267 s, 298 s). In the second, the policy tests took 68 to 70 s and the autosave
  65 s, past the old 60 s limit, and passed because they await the work.
- `scripts/test.sh snapshots WelcomeLoopSnapshotTests`: passed, 0 findings in 378 cells.

`--parallel 2` spreads classes over clones rather than running them twice, and one xcodebuild runs at a time on the
Mac, so the load was the whole Fast plan instead. 25 other `Wait.untilMain` calls in the BookingSettings tests wait
on a single save each and were left as they are.
