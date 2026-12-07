# Final tests of the forms wave, 2026-12-06 (flow/forms at 63a6034e2 Merge the native pass on the forms wave (LANG-51): app, web, templates, catalog, legal in every localization)

Each run: exit code, time, the tail of its output and every line naming a failure, error or warning. Full output: build/logs/final-<name>.txt.

## firebase: exit 0 (18:24 to 18:27)

```
ok   lint   [build/logs/firebase-lint-20261206-182449.log]
ok   typecheck   [build/logs/firebase-typecheck-20261206-182449.log]
ok   build   [build/logs/firebase-build-20261206-182449.log]
ok   audit   [build/logs/firebase-audit-20261206-182449.log]
ok   unit ( Tests 1190 passed (1190))   [build/logs/firebase-unit-20261206-182449.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 505 passed (505))   [build/logs/firebase-rules-and-use-cases-20261206-182449.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261206-182449.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261206-182449.log]
Firebase checks passed
--- tail ---
ok   lint   [build/logs/firebase-lint-20261206-182449.log]
ok   typecheck   [build/logs/firebase-typecheck-20261206-182449.log]
ok   build   [build/logs/firebase-build-20261206-182449.log]
ok   audit   [build/logs/firebase-audit-20261206-182449.log]
ok   unit ( Tests 1190 passed (1190))   [build/logs/firebase-unit-20261206-182449.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 505 passed (505))   [build/logs/firebase-rules-and-use-cases-20261206-182449.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261206-182449.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261206-182449.log]
Firebase checks passed
```

## web: exit 1 (18:27 to 18:34)

```
Full log: build/logs/test-web-full-20261206-182754.log
** playwright FAILED **
  ✘   64 [chromium] › test/e2e/focus-obscured.spec.ts:48:3 › focus is never under the action bar › the service list, the details form and the health form (923ms)
  -  357 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (en-US) › the phone field: its errors and the list of countries
  -  360 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (ar) › the phone field: its errors and the list of countries
    Error: focused controls covered by the sticky bar
  1 failed
** WEB TESTS FAILED (full) **
--- tail ---
Full log: build/logs/test-web-full-20261206-182754.log
** playwright FAILED **
  ✘   64 [chromium] › test/e2e/focus-obscured.spec.ts:48:3 › focus is never under the action bar › the service list, the details form and the health form (923ms)
  -  357 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (en-US) › the phone field: its errors and the list of countries
  -  360 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (ar) › the phone field: its errors and the list of countries
  1) [chromium] › test/e2e/focus-obscured.spec.ts:48:3 › focus is never under the action bar › the service list, the details form and the health form 
    Error: focused controls covered by the sticky bar
  1 failed
  1) [chromium] › test/e2e/focus-obscured.spec.ts:48:3 › focus is never under the action bar › the service list, the details form and the health form 
  ok   pages en           grade 3.0 (target <= 8), 4352 words in 648 strings
  ok   pages en-GB        grade 2.9 (target <= 8), 4358 words in 648 strings
  ok   pages pt-BR        ease 55 (target >= 50), 4383 words in 648 strings
  ok   e-mails en         grade 5.3 (target <= 8), 423 words in 32 strings
  ok   e-mails pt-BR      ease 52 (target >= 50), 450 words in 32 strings
  ok   initial JavaScript                   67.4 KB gzip  (budget 80 KB)
** WEB TESTS FAILED (full) **
```

## full: exit 1 (18:34 to 20:12)

```
Full log: build/logs/test-Full-unit-20261206-183445.log
Progress: 5050/5613 tests, 0 failed, 5m01s elapsed, ETA 0m33s (test-Full-unit-20261206-183445.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
✔ Test "Finishing the setup is remembered for that user only" passed after 15.099 seSwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 18:38:46.135835+0100 BelloHub[79084:51011528] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-06 18:38:46.141317+0100 BelloHub[79084:51011528] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-06 18:38:46.143821+0100 BelloHub[79084:51011528] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-06 18:38:46.144069+0100 BelloHub[79084:51011528] [BelloHub] handle_error:140: IDAT: CRC error
2026-12-06 18:38:47.961560+0100 BelloHub[79084:51013371] [general] <NSItemProvider 0x7031780070> Finished loading data representation for type identifier 'public.jpeg' with error: Error Domain=NSItemProviderErrorDomain Code=-1000 "Cannot load representation of type public.jpeg" UserInfo={NSLocalizedDescription=Cannot load representation of type public.jpeg, NSUnderlyingError=0x1570402d0 {Error Domain=BelloHubTests.PostShareItemTests.(unknown context at $1255289a0).Failure Code=1 "(null)"}}
2026-12-06 18:38:52.067007+0100 BelloHub[79084:51012952] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x105744c40> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:38:52.068561+0100 BelloHub[79084:51012952] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x105744c40> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
━ Test "The search for faces answers on a picture without one" recorded a known issue at PostRendererTests.swift:173:33: Caught error: Error Domain=com.apple.Vision Code=9 "Could not create inference context" UserInfo={NSLocalizedDescription=Could not create inference context}
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 18:39:28.315696+0100 BelloHub[79084:51017433] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x1610517a0> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134407 "Request '7BB049A9-13CF-4C80-8D57-77B763A1998A' was cancelled because the store was removed from the coordinator." UserInfo={NSLocalizedFailureReason=Request '7BB049A9-13CF-4C80-8D57-77B763A1998A' was cancelled because the store was removed from the coordinator.}
2026-12-06 18:39:28.315980+0100 BelloHub[79084:51017433] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate resetAfterError:andKeepContainer:](595): <NSCloudKitMirroringDelegate: 0x1610517a0> - resetting internal state after error: Error Domain=NSCocoaErrorDomain Code=134407 "Request '7BB049A9-13CF-4C80-8D57-77B763A1998A' was cancelled because the store was removed from the coordinator." UserInfo={NSLocalizedFailureReason=Request '7BB049A9-13CF-4C80-8D57-77B763A1998A' was cancelled because the store was removed from the coordinator.}
2026-12-06 18:39:28.316137+0100 BelloHub[79084:51017433] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x1610517a0> - Failed to recover from error: NSCocoaErrorDomain:134407
Recovery encountered the following error: (null):0
2026-12-06 18:39:31.075944+0100 BelloHub[79084:51017436] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x161051f80> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:39:31.076868+0100 BelloHub[79084:51017436] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x161051f80> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 18:39:37.742292+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x15fa59f80> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134060 "A Core Data error occurred." UserInfo={NSLocalizedFailureReason=The mirroring delegate could not initialize because it's store was removed from the coordinator.}
2026-12-06 18:39:37.742573+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:]_block_invoke(2329): The store was removed before the mirroring delegate could recover from an error:
2026-12-06 18:39:37.857684+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x15fa59f80> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:39:37.857712+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x15fa59f80> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
2026-12-06 18:39:44.441046+0100 BelloHub[79084:51017580] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x15fa58d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:39:44.441085+0100 BelloHub[79084:51017580] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x15fa58d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" failed after 230.507 seconds with 4 issues.
✘ Suite "Form request cards snapshots" failed after 230.943 seconds with 4 issues.
✘ Test run with 5613 tests in 966 suites failed after 236.352 seconds with 5 issues (including 1 known issue).
** TEST FAILED **
Result: Failed: 5611 passed, 1 failed, 0 skipped, 1 expected failures in 445 s
  failed: FormRequestCardsSnapshotTests/doors()
    Issue recorded: FormDoors · new form: a line break cuts the word Şablon|dan in “Şablondan”, in 6 of 126 cells: tr · accessibility3 · 375 · contrast; tr · default · 375 · light; tr · accessibility3 · 402 · contrast and 3 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/snapshots/FormDoors/01-new-form-brokenWord-tr-accessibility3-375-contrast.png
Result bundle: build/results/test-Full-unit-20261206-183445.xcresult
Full log: build/logs/test-Full-ui-20261206-184222.log
Progress: 0/447 tests, 0 failed, 5m04s elapsed, ETA 1h56m (test-Full-ui-20261206-184222.log)
Progress: 27/447 tests, 0 failed, 10m08s elapsed, ETA 2h37m (test-Full-ui-20261206-184222.log)
Progress: 48/447 tests, 0 failed, 15m11s elapsed, ETA 2h06m (test-Full-ui-20261206-184222.log)
Progress: 70/447 tests, 0 failed, 20m12s elapsed, ETA 1h48m (test-Full-ui-20261206-184222.log)
Progress: 111/447 tests, 0 failed, 25m13s elapsed, ETA 1h16m (test-Full-ui-20261206-184222.log)
Progress: 132/447 tests, 0 failed, 30m15s elapsed, ETA 1h12m (test-Full-ui-20261206-184222.log)
Progress: 154/447 tests, 0 failed, 35m15s elapsed, ETA 1h07m (test-Full-ui-20261206-184222.log)
Progress: 177/447 tests, 0 failed, 40m16s elapsed, ETA 1h01m (test-Full-ui-20261206-184222.log)
Progress: 219/447 tests, 0 failed, 45m18s elapsed, ETA 47m09s (test-Full-ui-20261206-184222.log)
Progress: 263/447 tests, 0 failed, 50m20s elapsed, ETA 35m13s (test-Full-ui-20261206-184222.log)
Progress: 283/447 tests, 0 failed, 55m22s elapsed, ETA 32m05s (test-Full-ui-20261206-184222.log)
Progress: 304/447 tests, 0 failed, 1h00m elapsed, ETA 28m24s (test-Full-ui-20261206-184222.log)
Progress: 328/447 tests, 0 failed, 1h05m elapsed, ETA 23m44s (test-Full-ui-20261206-184222.log)
Progress: 374/447 tests, 0 failed, 1h10m elapsed, ETA 13m45s (test-Full-ui-20261206-184222.log)
Progress: 396/447 tests, 0 failed, 1h15m elapsed, ETA 9m43s (test-Full-ui-20261206-184222.log)
Progress: 417/447 tests, 0 failed, 1h20m elapsed, ETA 5m47s (test-Full-ui-20261206-184222.log)
Progress: 437/447 tests, 0 failed, 1h25m elapsed, ETA 1m57s (test-Full-ui-20261206-184222.log)
Result: Passed: 391 passed, 0 failed, 78 skipped, 0 expected failures in 5343 s
Result bundle: build/results/test-Full-ui-20261206-183445.xcresult
--- tail ---
2026-12-06 18:39:37.857684+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x15fa59f80> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:39:37.857712+0100 BelloHub[79084:51017586] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x15fa59f80> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
2026-12-06 18:39:44.441046+0100 BelloHub[79084:51017580] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x15fa58d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 18:39:44.441085+0100 BelloHub[79084:51017580] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x15fa58d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" recorded an issue at FormRequestCardsSnapshotTests.swift:62:19: Issue recorded
✘ Test "The New form card and a template card fit in every language, theme, text size and width" failed after 230.507 seconds with 4 issues.
✘ Suite "Form request cards snapshots" failed after 230.943 seconds with 4 issues.
✘ Test run with 5613 tests in 966 suites failed after 236.352 seconds with 5 issues (including 1 known issue).
** TEST FAILED **
Result: Failed: 5611 passed, 1 failed, 0 skipped, 1 expected failures in 445 s
  failed: FormRequestCardsSnapshotTests/doors()
    Issue recorded: FormDoors · new form: a line break cuts the word Şablon|dan in “Şablondan”, in 6 of 126 cells: tr · accessibility3 · 375 · contrast; tr · default · 375 · light; tr · accessibility3 · 402 · contrast and 3 more. Image: /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/snapshots/FormDoors/01-new-form-brokenWord-tr-accessibility3-375-contrast.png
Result bundle: build/results/test-Full-unit-20261206-183445.xcresult
Full log: build/logs/test-Full-ui-20261206-184222.log
Tests: 447 to run (0 unit, 447 UI on 2 clones), expected about 2h01m from the last runs' durations
Progress: 0/447 tests, 0 failed, 5m04s elapsed, ETA 1h56m (test-Full-ui-20261206-184222.log)
Progress: 27/447 tests, 0 failed, 10m08s elapsed, ETA 2h37m (test-Full-ui-20261206-184222.log)
Progress: 48/447 tests, 0 failed, 15m11s elapsed, ETA 2h06m (test-Full-ui-20261206-184222.log)
Progress: 70/447 tests, 0 failed, 20m12s elapsed, ETA 1h48m (test-Full-ui-20261206-184222.log)
Progress: 111/447 tests, 0 failed, 25m13s elapsed, ETA 1h16m (test-Full-ui-20261206-184222.log)
Progress: 132/447 tests, 0 failed, 30m15s elapsed, ETA 1h12m (test-Full-ui-20261206-184222.log)
Progress: 154/447 tests, 0 failed, 35m15s elapsed, ETA 1h07m (test-Full-ui-20261206-184222.log)
Progress: 177/447 tests, 0 failed, 40m16s elapsed, ETA 1h01m (test-Full-ui-20261206-184222.log)
Progress: 219/447 tests, 0 failed, 45m18s elapsed, ETA 47m09s (test-Full-ui-20261206-184222.log)
Progress: 263/447 tests, 0 failed, 50m20s elapsed, ETA 35m13s (test-Full-ui-20261206-184222.log)
Progress: 283/447 tests, 0 failed, 55m22s elapsed, ETA 32m05s (test-Full-ui-20261206-184222.log)
Progress: 304/447 tests, 0 failed, 1h00m elapsed, ETA 28m24s (test-Full-ui-20261206-184222.log)
Progress: 328/447 tests, 0 failed, 1h05m elapsed, ETA 23m44s (test-Full-ui-20261206-184222.log)
Progress: 374/447 tests, 0 failed, 1h10m elapsed, ETA 13m45s (test-Full-ui-20261206-184222.log)
Progress: 396/447 tests, 0 failed, 1h15m elapsed, ETA 9m43s (test-Full-ui-20261206-184222.log)
Progress: 417/447 tests, 0 failed, 1h20m elapsed, ETA 5m47s (test-Full-ui-20261206-184222.log)
Progress: 437/447 tests, 0 failed, 1h25m elapsed, ETA 1m57s (test-Full-ui-20261206-184222.log)
** TEST EXECUTE SUCCEEDED **
Result: Passed: 391 passed, 0 failed, 78 skipped, 0 expected failures in 5343 s
Result bundle: build/results/test-Full-ui-20261206-183445.xcresult
```

## warnings: exit 1 (20:12 to 20:12)

```
project.pbxproj has no inline build settings
Privacy checks passed
Accessibility checks passed
error: BelloHub/Screens/Health/FormTemplates/HealthOwnQuestionSheet.swift:106: a raw Toggle row; use ToggleRow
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
error: BelloHub/Screens/Health/FormTemplates/HealthOwnQuestionSheet.swift:106: a raw Toggle row; use ToggleRow
```

## audit: exit 1 (20:12 to 02:03)

```
Full log: build/logs/test-Audit-20261206-201211.log
Progress: 0/108 tests, 0 failed, 5m02s elapsed, ETA 4h32m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 10m06s elapsed, ETA 4h27m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 15m10s elapsed, ETA 4h22m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 20m10s elapsed, ETA 4h17m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 25m12s elapsed, ETA 4h12m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 30m13s elapsed, ETA 4h07m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 35m13s elapsed, ETA 4h02m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 40m13s elapsed, ETA 3h57m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 45m14s elapsed, ETA 3h52m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 50m18s elapsed, ETA 3h47m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 55m19s elapsed, ETA 3h42m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h00m elapsed, ETA 3h37m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h05m elapsed, ETA 3h32m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h10m elapsed, ETA 3h27m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h15m elapsed, ETA 3h22m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h20m elapsed, ETA 3h17m (test-Audit-20261206-201211.log)
Progress: 0/108 tests, 0 failed, 1h25m elapsed, ETA 3h12m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h30m elapsed, ETA 6h15m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h35m elapsed, ETA 6h35m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h40m elapsed, ETA 6h57m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h45m elapsed, ETA 7h18m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h50m elapsed, ETA 7h38m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 1h55m elapsed, ETA 7h59m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 2h00m elapsed, ETA 8h20m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 2h05m elapsed, ETA 8h41m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 2h10m elapsed, ETA 9h02m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 2h15m elapsed, ETA 9h22m (test-Audit-20261206-201211.log)
Progress: 21/108 tests, 2 failed, 2h20m elapsed, ETA 9h43m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h25m elapsed, ETA 3h32m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h30m elapsed, ETA 3h39m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h35m elapsed, ETA 3h46m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h40m elapsed, ETA 3h54m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h46m elapsed, ETA 4h01m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h51m elapsed, ETA 4h08m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 2h56m elapsed, ETA 4h16m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 3h01m elapsed, ETA 4h23m (test-Audit-20261206-201211.log)
Progress: 44/108 tests, 2 failed, 3h06m elapsed, ETA 4h30m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h11m elapsed, ETA 1h39m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h16m elapsed, ETA 1h42m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h21m elapsed, ETA 1h44m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h26m elapsed, ETA 1h47m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h31m elapsed, ETA 1h50m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h36m elapsed, ETA 1h52m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h41m elapsed, ETA 1h55m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h46m elapsed, ETA 1h58m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h51m elapsed, ETA 2h00m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h56m elapsed, ETA 2h03m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h01m elapsed, ETA 2h05m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h06m elapsed, ETA 2h08m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h11m elapsed, ETA 2h11m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h16m elapsed, ETA 2h13m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h21m elapsed, ETA 2h16m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h26m elapsed, ETA 2h18m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h31m elapsed, ETA 2h21m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h36m elapsed, ETA 2h24m (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h41m elapsed, ETA 41m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h46m elapsed, ETA 42m44s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h51m elapsed, ETA 43m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h56m elapsed, ETA 44m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h01m elapsed, ETA 44m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h06m elapsed, ETA 45m43s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h12m elapsed, ETA 46m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h17m elapsed, ETA 47m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h22m elapsed, ETA 47m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h27m elapsed, ETA 48m43s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h32m elapsed, ETA 49m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h37m elapsed, ETA 50m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h42m elapsed, ETA 50m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h47m elapsed, ETA 51m43s (test-Audit-20261206-201211.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
** TEST FAILED **
Result: Failed: 113 passed, 3 failed, 4 skipped, 0 expected failures in 20977 s
  failed: SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge()
    failed - form-send (dark): strip on the trailing edge
  failed: HealthAuditUITests/testHealthAtDefaultSize()
    failed - [ar guardian consent sheet] dynamicType: صورة (202.33333333333334, 251.99999999999991, 40.333333333333286, 22.333333333333343) -- Dynamic Type font sizes are partially unsupported: User will not be able to change the font size of this SwiftUI.AccessibilityNode
  failed: HealthAuditUITests/testHealthAtLargestSize()
    XCTAssertTrue failed - pt-BR AX5 patch sheet did not save
Result bundle: build/results/test-Audit-20261206-201211.xcresult
--- tail ---
Progress: 71/108 tests, 2 failed, 3h31m elapsed, ETA 1h50m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h36m elapsed, ETA 1h52m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h41m elapsed, ETA 1h55m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h46m elapsed, ETA 1h58m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h51m elapsed, ETA 2h00m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 3h56m elapsed, ETA 2h03m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h01m elapsed, ETA 2h05m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h06m elapsed, ETA 2h08m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h11m elapsed, ETA 2h11m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h16m elapsed, ETA 2h13m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h21m elapsed, ETA 2h16m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h26m elapsed, ETA 2h18m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h31m elapsed, ETA 2h21m (test-Audit-20261206-201211.log)
Progress: 71/108 tests, 2 failed, 4h36m elapsed, ETA 2h24m (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h41m elapsed, ETA 41m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h46m elapsed, ETA 42m44s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h51m elapsed, ETA 43m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 4h56m elapsed, ETA 44m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h01m elapsed, ETA 44m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h06m elapsed, ETA 45m43s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h12m elapsed, ETA 46m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h17m elapsed, ETA 47m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h22m elapsed, ETA 47m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h27m elapsed, ETA 48m43s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h32m elapsed, ETA 49m28s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h37m elapsed, ETA 50m13s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h42m elapsed, ETA 50m58s (test-Audit-20261206-201211.log)
Progress: 94/108 tests, 2 failed, 5h47m elapsed, ETA 51m43s (test-Audit-20261206-201211.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
** TEST FAILED **
Result: Failed: 113 passed, 3 failed, 4 skipped, 0 expected failures in 20977 s
  failed: SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge()
    failed - form-send (dark): strip on the trailing edge
  failed: HealthAuditUITests/testHealthAtDefaultSize()
    failed - [ar guardian consent sheet] dynamicType: صورة (202.33333333333334, 251.99999999999991, 40.333333333333286, 22.333333333333343) -- Dynamic Type font sizes are partially unsupported: User will not be able to change the font size of this SwiftUI.AccessibilityNode
  failed: HealthAuditUITests/testHealthAtLargestSize()
    XCTAssertTrue failed - pt-BR AX5 patch sheet did not save
Result bundle: build/results/test-Audit-20261206-201211.xcresult
```

## capture-forms: exit 1 (02:03 to 02:12)

```
Full log: build/logs/test-Full-20261207-020644.log
Progress: 0/1 tests, 0 failed, 5m01s elapsed, ETA 0m00s (test-Full-20261207-020644.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 317 s
Result bundle: build/results/test-Full-20261207-020344.xcresult
nothing missedwarning: FO-04: position 1: the pixels differ by 12.4
warning: FO-04: the long picture is not the same as the screen (4.9)
20 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-10: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-13: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-21: "appointment.photo.take" goes nowhere and says nothing
error: AD-21: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.photo.take" goes nowhere and says nothing
error: AD-26: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-27: "appointment.photo.take" goes nowhere and says nothing
error: AD-27: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-27: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FC-01: "clientProfile.line" goes nowhere and says nothing
error: FC-01: "Sobre" goes nowhere and says nothing
error: FC-03: "clientRecord.navClient" goes nowhere and says nothing
error: FC-03: "clientProfile.line" goes nowhere and says nothing
error: FC-03: "Sobre" goes nowhere and says nothing
error: FC-03: "clientProfile.habits" goes nowhere and says nothing
error: FC-08: "clientRecord.navClient" goes nowhere and says nothing
error: FC-08: "clientProfile.line" goes nowhere and says nothing
error: FC-08: "Sobre" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B001" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B002" goes nowhere and says nothing
error: FC-13: "Lado a lado" goes nowhere and says nothing
error: FC-13: "Controle deslizante" goes nowhere and says nothing
error: FC-14: "clientRecord.navClient" goes nowhere and says nothing
error: FC-14: "clientProfile.line" goes nowhere and says nothing
error: FC-14: "Sobre" goes nowhere and says nothing
error: FC-22: "clientRecord.navClient" goes nowhere and says nothing
error: FC-22: "clientProfile.line" goes nowhere and says nothing
error: FC-22: "Sobre" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-26: "incident.severity.mild" goes nowhere and says nothing
error: FC-26: "incident.severity.moderate" goes nowhere and says nothing
error: FC-26: "incident.severity.severe" goes nowhere and says nothing
error: FC-26: "incident.area.cheeks" goes nowhere and says nothing
error: FC-26: "incident.area.forehead" goes nowhere and says nothing
error: FC-26: "incident.area.chin" goes nowhere and says nothing
error: FC-26: "incident.area.neck" goes nowhere and says nothing
error: FC-26: "incident.area.other" goes nowhere and says nothing
error: FC-29: "O cliente" goes nowhere and says nothing
error: FC-29: "Profissional de saúde" goes nowhere and says nothing
error: FC-29: "Todo o período" goes nowhere and says nothing
error: FC-29: "Últimos 12 meses" goes nowhere and says nothing
error: FC-30: "O cliente" goes nowhere and says nothing
error: FC-30: "Profissional de saúde" goes nowhere and says nothing
error: FC-30: "Todo o período" goes nowhere and says nothing
error: FC-30: "Últimos 12 meses" goes nowhere and says nothing
error: FC-34: "Sobre" goes nowhere and says nothing
error: FC-35: "patch.place.0" goes nowhere and says nothing
error: FC-35: "patch.place.1" goes nowhere and says nothing
error: FC-35: "24 h" goes nowhere and says nothing
error: FC-35: "48 h" goes nowhere and says nothing
error: FC-35: "72 h" goes nowhere and says nothing
error: FC-35: "Check later" goes nowhere and says nothing
error: FC-35: "Sem reação" goes nowhere and says nothing
error: FC-35: "Reação leve" goes nowhere and says nothing
error: FC-35: "Reação" goes nowhere and says nothing
error: FC-36: "consent.more" goes nowhere and says nothing
error: FC-37: "consent.more" goes nowhere and says nothing
error: FC-41: "clientProfile.line" goes nowhere and says nothing
error: FC-41: "Sobre" goes nowhere and says nothing
error: FC-42: "clientProfile.line" goes nowhere and says nothing
error: FC-42: "Sobre" goes nowhere and says nothing
error: FC-43: "clientProfile.line" goes nowhere and says nothing
error: FC-43: "Sobre" goes nowhere and says nothing
error: FC-44: "clientRecord.navClient" goes nowhere and says nothing
error: FC-44: "clientProfile.line" goes nowhere and says nothing
error: FC-44: "Sobre" goes nowhere and says nothing
error: FC-45: "clientRecord.navClient" goes nowhere and says nothing
error: FC-45: "clientProfile.line" goes nowhere and says nothing
error: FC-45: "Sobre" goes nowhere and says nothing
error: FC-46: "clientRecord.navClient" goes nowhere and says nothing
error: FC-46: "clientProfile.line" goes nowhere and says nothing
error: FC-46: "Sobre" goes nowhere and says nothing
error: FC-47: "clientRecord.navClient" goes nowhere and says nothing
error: FC-47: "clientProfile.line" goes nowhere and says nothing
error: FC-47: "Sobre" goes nowhere and says nothing
error: FC-50: "Lado a lado" goes nowhere and says nothing
error: FC-50: "Controle deslizante" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.mild" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.severe" goes nowhere and says nothing
error: FC-56: "consent.more" goes nowhere and says nothing
error: FC-58: "Sobre" goes nowhere and says nothing
error: FC-58: "clientRecord.documents.consent.C4BE95E2-46F1-4A50-8D80-6606ABCE1CE0" goes nowhere and says nothing
error: FC-68: "Lado a lado" goes nowhere and says nothing
error: FC-68: "Controle deslizante" goes nowhere and says nothing
error: FC-69: "Lado a lado" goes nowhere and says nothing
error: FC-69: "Controle deslizante" goes nowhere and says nothing
error: FC-95: "clientRecord.documents.add.sheet" goes nowhere and says nothing
error: FC-95: "clientRecord.documents.addFile" goes nowhere and says nothing
error: FO-01: "forms.new.ownForm" goes nowhere and says nothing
error: FO-01: "forms.newConsent" goes nowhere and says nothing
error: FO-02: "forms.new.ownForm" goes nowhere and says nothing
--- tail ---
error: FO-85: "formSend.chosenForm" goes nowhere and says nothing
error: FO-86: "formSend.client" goes nowhere and says nothing
error: FO-86: "formSend.create.template" goes nowhere and says nothing
error: FO-86: "formSend.create.blank" goes nowhere and says nothing
error: FO-87: "formSend.client" goes nowhere and says nothing
error: FO-87: "formSend.create.template" goes nowhere and says nothing
error: FO-87: "formSend.create.blank" goes nowhere and says nothing
error: IN-05: "Buscar" goes nowhere and says nothing
error: IN-08: "home.toSort.answers" goes nowhere and says nothing
error: IN-09: "toClose.visit.A9902200-0000-4000-8000-000000000105" goes nowhere and says nothing
error: MA-135: "Buscar" goes nowhere and says nothing
error: MA-20: "3 meses" goes nowhere and says nothing
error: MA-20: "6 meses" goes nowhere and says nothing
error: MA-20: "12 meses" goes nowhere and says nothing
error: RA-01: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.mild" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.moderate" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.severe" goes nowhere and says nothing
error: RA-13: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-17: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-18: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-23: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-29: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-31: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-32: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-33: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-35: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-36: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: WB-16: "photo-offer-choose" goes nowhere and says nothing
error: WB-17: "photo-offer-choose" goes nowhere and says nothing
error: WB-43: "info-link-licenses" goes nowhere and says nothing
error: WB-44: "info-link-licenses" goes nowhere and says nothing
error: WB-45: "info-link-licenses" goes nowhere and says nothing
error: WB-46: "info-link-licenses" goes nowhere and says nothing
error: WB-47: "info-link-licenses" goes nowhere and says nothing
error: WB-53: "photo-offer-choose" goes nowhere and says nothing
reached only as a state of another screen (120): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-30 FC-56 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (122): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>FC-03 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-03>FC-05 FC-08>FC-13 FC-08>FT-11 FC-14>FC-34 FC-14>FO-12 FC-16>AD-01 FC-17>FT-10 FC-27>FC-01 FC-29>FC-30 FC-33>AD-01 FC-34>FC-35 FC-34>FC-36 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

## capture-formsending: exit 1 (02:12 to 02:41)

```
Another xcodebuild is running on this Mac (pid 1650, /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w29-welcome): waiting for it...
Full log: build/logs/test-Full-20261207-023333.log
Progress: 0/1 tests, 0 failed, 5m01s elapsed, ETA 0m00s (test-Full-20261207-023333.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 452 s
Result bundle: build/results/test-Full-20261207-021226.xcresult
nothing missedwarning: FO-75: position 1: the pixels differ by 12.9
warning: FO-75: the seam after position 0 differs by 7.8
warning: FO-76: position 1: the pixels differ by 12.6
warning: FO-76: the seam after position 0 differs by 7.2
14 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-10: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-13: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-21: "appointment.photo.take" goes nowhere and says nothing
error: AD-21: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.photo.take" goes nowhere and says nothing
error: AD-26: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-27: "appointment.photo.take" goes nowhere and says nothing
error: AD-27: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-27: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FC-01: "clientProfile.line" goes nowhere and says nothing
error: FC-01: "Sobre" goes nowhere and says nothing
error: FC-03: "clientRecord.navClient" goes nowhere and says nothing
error: FC-03: "clientProfile.line" goes nowhere and says nothing
error: FC-03: "Sobre" goes nowhere and says nothing
error: FC-03: "clientProfile.habits" goes nowhere and says nothing
error: FC-08: "clientRecord.navClient" goes nowhere and says nothing
error: FC-08: "clientProfile.line" goes nowhere and says nothing
error: FC-08: "Sobre" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B001" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B002" goes nowhere and says nothing
error: FC-13: "Lado a lado" goes nowhere and says nothing
error: FC-13: "Controle deslizante" goes nowhere and says nothing
error: FC-14: "clientRecord.navClient" goes nowhere and says nothing
error: FC-14: "clientProfile.line" goes nowhere and says nothing
error: FC-14: "Sobre" goes nowhere and says nothing
error: FC-22: "clientRecord.navClient" goes nowhere and says nothing
error: FC-22: "clientProfile.line" goes nowhere and says nothing
error: FC-22: "Sobre" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-26: "incident.severity.mild" goes nowhere and says nothing
error: FC-26: "incident.severity.moderate" goes nowhere and says nothing
error: FC-26: "incident.severity.severe" goes nowhere and says nothing
error: FC-26: "incident.area.cheeks" goes nowhere and says nothing
error: FC-26: "incident.area.forehead" goes nowhere and says nothing
error: FC-26: "incident.area.chin" goes nowhere and says nothing
error: FC-26: "incident.area.neck" goes nowhere and says nothing
error: FC-26: "incident.area.other" goes nowhere and says nothing
error: FC-29: "O cliente" goes nowhere and says nothing
error: FC-29: "Profissional de saúde" goes nowhere and says nothing
error: FC-29: "Todo o período" goes nowhere and says nothing
error: FC-29: "Últimos 12 meses" goes nowhere and says nothing
error: FC-30: "O cliente" goes nowhere and says nothing
error: FC-30: "Profissional de saúde" goes nowhere and says nothing
error: FC-30: "Todo o período" goes nowhere and says nothing
error: FC-30: "Últimos 12 meses" goes nowhere and says nothing
error: FC-34: "Sobre" goes nowhere and says nothing
error: FC-35: "patch.place.0" goes nowhere and says nothing
error: FC-35: "patch.place.1" goes nowhere and says nothing
error: FC-35: "24 h" goes nowhere and says nothing
error: FC-35: "48 h" goes nowhere and says nothing
error: FC-35: "72 h" goes nowhere and says nothing
error: FC-35: "Check later" goes nowhere and says nothing
error: FC-35: "Sem reação" goes nowhere and says nothing
error: FC-35: "Reação leve" goes nowhere and says nothing
error: FC-35: "Reação" goes nowhere and says nothing
error: FC-36: "consent.more" goes nowhere and says nothing
error: FC-37: "consent.more" goes nowhere and says nothing
error: FC-41: "clientProfile.line" goes nowhere and says nothing
error: FC-41: "Sobre" goes nowhere and says nothing
error: FC-42: "clientProfile.line" goes nowhere and says nothing
error: FC-42: "Sobre" goes nowhere and says nothing
error: FC-43: "clientProfile.line" goes nowhere and says nothing
error: FC-43: "Sobre" goes nowhere and says nothing
error: FC-44: "clientRecord.navClient" goes nowhere and says nothing
error: FC-44: "clientProfile.line" goes nowhere and says nothing
error: FC-44: "Sobre" goes nowhere and says nothing
error: FC-45: "clientRecord.navClient" goes nowhere and says nothing
error: FC-45: "clientProfile.line" goes nowhere and says nothing
error: FC-45: "Sobre" goes nowhere and says nothing
error: FC-46: "clientRecord.navClient" goes nowhere and says nothing
error: FC-46: "clientProfile.line" goes nowhere and says nothing
error: FC-46: "Sobre" goes nowhere and says nothing
error: FC-47: "clientRecord.navClient" goes nowhere and says nothing
error: FC-47: "clientProfile.line" goes nowhere and says nothing
error: FC-47: "Sobre" goes nowhere and says nothing
error: FC-50: "Lado a lado" goes nowhere and says nothing
error: FC-50: "Controle deslizante" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.mild" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.severe" goes nowhere and says nothing
error: FC-56: "consent.more" goes nowhere and says nothing
error: FC-58: "Sobre" goes nowhere and says nothing
error: FC-58: "clientRecord.documents.consent.C4BE95E2-46F1-4A50-8D80-6606ABCE1CE0" goes nowhere and says nothing
error: FC-68: "Lado a lado" goes nowhere and says nothing
error: FC-68: "Controle deslizante" goes nowhere and says nothing
error: FC-69: "Lado a lado" goes nowhere and says nothing
error: FC-69: "Controle deslizante" goes nowhere and says nothing
error: FC-95: "clientRecord.documents.add.sheet" goes nowhere and says nothing
error: FC-95: "clientRecord.documents.addFile" goes nowhere and says nothing
--- tail ---
error: FO-85: "formSend.chosenForm" goes nowhere and says nothing
error: FO-86: "formSend.client" goes nowhere and says nothing
error: FO-86: "formSend.create.template" goes nowhere and says nothing
error: FO-86: "formSend.create.blank" goes nowhere and says nothing
error: FO-87: "formSend.client" goes nowhere and says nothing
error: FO-87: "formSend.create.template" goes nowhere and says nothing
error: FO-87: "formSend.create.blank" goes nowhere and says nothing
error: IN-05: "Buscar" goes nowhere and says nothing
error: IN-08: "home.toSort.answers" goes nowhere and says nothing
error: IN-09: "toClose.visit.A9902200-0000-4000-8000-000000000105" goes nowhere and says nothing
error: MA-135: "Buscar" goes nowhere and says nothing
error: MA-20: "3 meses" goes nowhere and says nothing
error: MA-20: "6 meses" goes nowhere and says nothing
error: MA-20: "12 meses" goes nowhere and says nothing
error: RA-01: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.mild" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.moderate" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.severe" goes nowhere and says nothing
error: RA-13: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-17: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-18: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-23: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-29: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-31: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-32: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-33: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-35: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-36: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: WB-16: "photo-offer-choose" goes nowhere and says nothing
error: WB-17: "photo-offer-choose" goes nowhere and says nothing
error: WB-43: "info-link-licenses" goes nowhere and says nothing
error: WB-44: "info-link-licenses" goes nowhere and says nothing
error: WB-45: "info-link-licenses" goes nowhere and says nothing
error: WB-46: "info-link-licenses" goes nowhere and says nothing
error: WB-47: "info-link-licenses" goes nowhere and says nothing
error: WB-53: "photo-offer-choose" goes nowhere and says nothing
reached only as a state of another screen (120): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-30 FC-56 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (122): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>FC-03 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-03>FC-05 FC-08>FC-13 FC-08>FT-11 FC-14>FC-34 FC-14>FO-12 FC-16>AD-01 FC-17>FT-10 FC-27>FC-01 FC-29>FC-30 FC-33>AD-01 FC-34>FC-35 FC-34>FC-36 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

## capture-record: exit 1 (02:41 to 03:14)

```
Another xcodebuild is running on this Mac (pid 42225, /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w29-welcome): waiting for it...
Full log: build/logs/test-Full-20261207-024746.log
Progress: 0/1 tests, 0 failed, 5m02s elapsed, ETA 0m00s (test-Full-20261207-024746.log)
Progress: 0/1 tests, 0 failed, 10m05s elapsed, ETA 0m00s (test-Full-20261207-024746.log)
Progress: 0/1 tests, 0 failed, 15m04s elapsed, ETA 0m00s (test-Full-20261207-024746.log)
Progress: 0/1 tests, 0 failed, 20m06s elapsed, ETA 0m00s (test-Full-20261207-024746.log)
Progress: 0/1 tests, 0 failed, 25m07s elapsed, ETA 0m00s (test-Full-20261207-024746.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 1533 s
Result bundle: build/results/test-Full-20261207-024126.xcresult
the screen did not scroll back: 64 points leftwarning: FC-01: position 1: the pixels differ by 17.6
warning: FC-01: position 2: the pixels differ by 8.0
warning: FC-01: the seam after position 0 differs by 11.5
warning: FC-01: the seam after position 1 differs by 5.9
warning: FC-03: position 1: the pixels differ by 6.7
warning: FC-03: the seam after position 0 differs by 5.8
warning: FC-08: position 1: the pixels differ by 18.2
warning: FC-17: position 1: the pixels differ by 9.9
warning: FC-21: position 1: the pixels differ by 15.2
warning: FC-26: position 1: the pixels differ by 14.2
warning: FC-41: position 1: the pixels differ by 17.6
warning: FC-41: position 2: the pixels differ by 8.0
warning: FC-41: the seam after position 0 differs by 11.5
warning: FC-41: the seam after position 1 differs by 5.9
warning: FC-44: position 1: the pixels differ by 8.0
warning: FC-44: the seam after position 0 differs by 10.9
warning: FC-46: position 1: the pixels differ by 7.7
warning: FC-46: the seam after position 0 differs by 9.1
warning: FC-47: position 1: the pixels differ by 17.4
warning: FC-47: position 2: the pixels differ by 6.7
warning: FC-47: the seam after position 0 differs by 10.4
warning: FC-47: the seam after position 1 differs by 8.2
55 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-10: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-13: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-21: "appointment.photo.take" goes nowhere and says nothing
error: AD-21: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.photo.take" goes nowhere and says nothing
error: AD-26: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-27: "appointment.photo.take" goes nowhere and says nothing
error: AD-27: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-27: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FC-01: "clientProfile.line" goes nowhere and says nothing
error: FC-01: "Sobre" goes nowhere and says nothing
error: FC-03: "clientRecord.navClient" goes nowhere and says nothing
error: FC-03: "clientProfile.line" goes nowhere and says nothing
error: FC-03: "Sobre" goes nowhere and says nothing
error: FC-03: "clientProfile.habits" goes nowhere and says nothing
error: FC-08: "clientRecord.navClient" goes nowhere and says nothing
error: FC-08: "clientProfile.line" goes nowhere and says nothing
error: FC-08: "Sobre" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B001" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B002" goes nowhere and says nothing
error: FC-13: "Lado a lado" goes nowhere and says nothing
error: FC-13: "Controle deslizante" goes nowhere and says nothing
error: FC-14: "clientRecord.navClient" goes nowhere and says nothing
error: FC-14: "clientProfile.line" goes nowhere and says nothing
error: FC-14: "Sobre" goes nowhere and says nothing
error: FC-22: "clientRecord.navClient" goes nowhere and says nothing
error: FC-22: "clientProfile.line" goes nowhere and says nothing
error: FC-22: "Sobre" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-26: "incident.severity.mild" goes nowhere and says nothing
error: FC-26: "incident.severity.moderate" goes nowhere and says nothing
error: FC-26: "incident.severity.severe" goes nowhere and says nothing
error: FC-26: "incident.area.cheeks" goes nowhere and says nothing
error: FC-26: "incident.area.forehead" goes nowhere and says nothing
error: FC-26: "incident.area.chin" goes nowhere and says nothing
error: FC-26: "incident.area.neck" goes nowhere and says nothing
error: FC-26: "incident.area.other" goes nowhere and says nothing
error: FC-29: "O cliente" goes nowhere and says nothing
error: FC-29: "Profissional de saúde" goes nowhere and says nothing
error: FC-29: "Todo o período" goes nowhere and says nothing
error: FC-29: "Últimos 12 meses" goes nowhere and says nothing
error: FC-30: "O cliente" goes nowhere and says nothing
error: FC-30: "Profissional de saúde" goes nowhere and says nothing
error: FC-30: "Todo o período" goes nowhere and says nothing
error: FC-30: "Últimos 12 meses" goes nowhere and says nothing
error: FC-34: "Sobre" goes nowhere and says nothing
error: FC-35: "patch.place.0" goes nowhere and says nothing
error: FC-35: "patch.place.1" goes nowhere and says nothing
error: FC-35: "24 h" goes nowhere and says nothing
error: FC-35: "48 h" goes nowhere and says nothing
error: FC-35: "72 h" goes nowhere and says nothing
error: FC-35: "Ver depois" goes nowhere and says nothing
error: FC-35: "Sem reação" goes nowhere and says nothing
error: FC-35: "Reação leve" goes nowhere and says nothing
error: FC-35: "Reação" goes nowhere and says nothing
error: FC-36: "consent.more" goes nowhere and says nothing
error: FC-37: "consent.more" goes nowhere and says nothing
error: FC-41: "clientProfile.line" goes nowhere and says nothing
error: FC-41: "Sobre" goes nowhere and says nothing
error: FC-42: "clientProfile.line" goes nowhere and says nothing
error: FC-42: "Sobre" goes nowhere and says nothing
error: FC-43: "clientProfile.line" goes nowhere and says nothing
error: FC-43: "Sobre" goes nowhere and says nothing
error: FC-44: "clientRecord.navClient" goes nowhere and says nothing
error: FC-44: "clientProfile.line" goes nowhere and says nothing
error: FC-44: "Sobre" goes nowhere and says nothing
--- tail ---
error: RA-23: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-29: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-31: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-32: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-33: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-35: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-36: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: WB-16: "photo-offer-choose" goes nowhere and says nothing
error: WB-17: "photo-offer-choose" goes nowhere and says nothing
error: WB-43: "info-link-licenses" goes nowhere and says nothing
error: WB-44: "info-link-licenses" goes nowhere and says nothing
error: WB-45: "info-link-licenses" goes nowhere and says nothing
error: WB-46: "info-link-licenses" goes nowhere and says nothing
error: WB-47: "info-link-licenses" goes nowhere and says nothing
error: WB-53: "photo-offer-choose" goes nowhere and says nothing
  does 1: Aparece mais uma resposta em branco.
  does 1: Conta de novo.
  does 1: A ficha de saúde fica escolhida, sem precisar do Pro.
  does 1: Tenta colocar a página no ar de novo.
  does 1: Abre o endereço no app Mapas.
  does 1: Abre o endereço no Google Maps.
  does 1: O endereço é removido.
  does 1: Abre a lista para escolher o serviço do pacote.
  does 1: Abre as opções de frequência.
  does 1: Abre as opções de preço na página.
  does 1: Abre a lista: todos os serviços, ou as categorias e os serviços que ela marcar.
  does 1: Abre o novo horário da Camila, igual ao da Ana.
  does 1: Mostra mais opções.
  does 1: O endereço é copiado.
  does 1: Abre as opções: de 10 a 60 minutos, ou a duração do serviço.
  does 1: Abre o teclado para buscar o país.
  does 1: Copia o link pessoal.
  does 1: Pede uma resposta antes de seguir.
  does 1: Copia o link de novo.
captured 567 / 645; with elements 567; links 6529
no way in (2): MA-23 MA-25
reached only as a state of another screen (120): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-30 FC-56 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (122): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>FC-03 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-03>FC-05 FC-08>FC-13 FC-08>FT-11 FC-14>FC-34 FC-14>FO-12 FC-16>AD-01 FC-17>FT-10 FC-27>FC-01 FC-29>FC-30 FC-33>AD-01 FC-34>FC-35 FC-34>FC-36 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

## capture-formpages: exit 1 (03:14 to 03:40)

```
Another xcodebuild is running on this Mac (pid 48532, /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w29-welcome): waiting for it...
Full log: build/logs/test-Full-20261207-032607.log
Progress: 0/1 tests, 0 failed, 5m01s elapsed, ETA 0m00s (test-Full-20261207-032607.log)
Progress: 0/1 tests, 0 failed, 10m02s elapsed, ETA 0m00s (test-Full-20261207-032607.log)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHub/Screens/Main/RootView.swift:406:1: warning: File Length Violation: File should contain 400 lines or less: currently contains 406 (file_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubTests/Models/SendQueue/SendQueueSeedHoursTests.swift:12:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 121 characters (line_length)
/Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/BelloHubUITests/SetupPreviewUITests.swift:50:1: warning: Line Length Violation: Line should be 120 characters or less; currently it has 125 characters (line_length)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 846 s
Result bundle: build/results/test-Full-20261207-031433.xcresult
no formBuilder.addQuestion to tap
FO-55: no formBuilder.newVersionwarning: FO-32: position 1: the pixels differ by 11.2
warning: FO-33: position 1: the pixels differ by 11.3
warning: FO-35: the seam after position 0 differs by 5.1
warning: FO-37: position 1: the pixels differ by 14.6
warning: FO-37: the seam after position 0 differs by 7.6
warning: FO-39: position 1: the pixels differ by 11.3
warning: FO-50: position 1: the pixels differ by 15.1
warning: FO-50: the seam after position 0 differs by 7.7
warning: FO-56: position 1: the pixels differ by 6.3
warning: FO-56: the seam after position 0 differs by 5.7
29 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-10: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.photo.take" goes nowhere and says nothing
error: AD-13: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-13: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-21: "appointment.photo.take" goes nowhere and says nothing
error: AD-21: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.photo.take" goes nowhere and says nothing
error: AD-26: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-26: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-27: "appointment.photo.take" goes nowhere and says nothing
error: AD-27: "appointment.beforeVisit.firstTime" goes nowhere and says nothing
error: AD-27: "appointment.reminderMissedCall" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FC-01: "clientProfile.line" goes nowhere and says nothing
error: FC-01: "Sobre" goes nowhere and says nothing
error: FC-03: "clientRecord.navClient" goes nowhere and says nothing
error: FC-03: "clientProfile.line" goes nowhere and says nothing
error: FC-03: "Sobre" goes nowhere and says nothing
error: FC-03: "clientProfile.habits" goes nowhere and says nothing
error: FC-08: "clientRecord.navClient" goes nowhere and says nothing
error: FC-08: "clientProfile.line" goes nowhere and says nothing
error: FC-08: "Sobre" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B001" goes nowhere and says nothing
error: FC-08: "clientRecord.photos.latest.C0FFEE00-0000-4000-8000-00000000B002" goes nowhere and says nothing
error: FC-13: "Lado a lado" goes nowhere and says nothing
error: FC-13: "Controle deslizante" goes nowhere and says nothing
error: FC-14: "clientRecord.navClient" goes nowhere and says nothing
error: FC-14: "clientProfile.line" goes nowhere and says nothing
error: FC-14: "Sobre" goes nowhere and says nothing
error: FC-22: "clientRecord.navClient" goes nowhere and says nothing
error: FC-22: "clientProfile.line" goes nowhere and says nothing
error: FC-22: "Sobre" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-24: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.1" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.2" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.3" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.4" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.5" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.6" goes nowhere and says nothing
error: FC-25: "recordHistory.correction.field.7" goes nowhere and says nothing
error: FC-26: "incident.severity.mild" goes nowhere and says nothing
error: FC-26: "incident.severity.moderate" goes nowhere and says nothing
error: FC-26: "incident.severity.severe" goes nowhere and says nothing
error: FC-26: "incident.area.cheeks" goes nowhere and says nothing
error: FC-26: "incident.area.forehead" goes nowhere and says nothing
error: FC-26: "incident.area.chin" goes nowhere and says nothing
error: FC-26: "incident.area.neck" goes nowhere and says nothing
error: FC-26: "incident.area.other" goes nowhere and says nothing
error: FC-29: "O cliente" goes nowhere and says nothing
error: FC-29: "Profissional de saúde" goes nowhere and says nothing
error: FC-29: "Todo o período" goes nowhere and says nothing
error: FC-29: "Últimos 12 meses" goes nowhere and says nothing
error: FC-30: "O cliente" goes nowhere and says nothing
error: FC-30: "Profissional de saúde" goes nowhere and says nothing
error: FC-30: "Todo o período" goes nowhere and says nothing
error: FC-30: "Últimos 12 meses" goes nowhere and says nothing
error: FC-34: "Sobre" goes nowhere and says nothing
error: FC-35: "patch.place.0" goes nowhere and says nothing
error: FC-35: "patch.place.1" goes nowhere and says nothing
error: FC-35: "24 h" goes nowhere and says nothing
error: FC-35: "48 h" goes nowhere and says nothing
error: FC-35: "72 h" goes nowhere and says nothing
error: FC-35: "Ver depois" goes nowhere and says nothing
error: FC-35: "Sem reação" goes nowhere and says nothing
error: FC-35: "Reação leve" goes nowhere and says nothing
error: FC-35: "Reação" goes nowhere and says nothing
error: FC-36: "consent.more" goes nowhere and says nothing
error: FC-37: "consent.more" goes nowhere and says nothing
error: FC-41: "clientProfile.line" goes nowhere and says nothing
error: FC-41: "Sobre" goes nowhere and says nothing
error: FC-42: "clientProfile.line" goes nowhere and says nothing
error: FC-42: "Sobre" goes nowhere and says nothing
error: FC-43: "clientProfile.line" goes nowhere and says nothing
error: FC-43: "Sobre" goes nowhere and says nothing
error: FC-44: "clientRecord.navClient" goes nowhere and says nothing
error: FC-44: "clientProfile.line" goes nowhere and says nothing
error: FC-44: "Sobre" goes nowhere and says nothing
error: FC-45: "clientRecord.navClient" goes nowhere and says nothing
error: FC-45: "clientProfile.line" goes nowhere and says nothing
error: FC-45: "Sobre" goes nowhere and says nothing
error: FC-46: "clientRecord.navClient" goes nowhere and says nothing
error: FC-46: "clientProfile.line" goes nowhere and says nothing
error: FC-46: "Sobre" goes nowhere and says nothing
error: FC-47: "clientRecord.navClient" goes nowhere and says nothing
error: FC-47: "clientProfile.line" goes nowhere and says nothing
error: FC-47: "Sobre" goes nowhere and says nothing
error: FC-50: "Lado a lado" goes nowhere and says nothing
error: FC-50: "Controle deslizante" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.mild" goes nowhere and says nothing
error: FC-53: "incidentDetail.edit.severity.severe" goes nowhere and says nothing
error: FC-56: "consent.more" goes nowhere and says nothing
--- tail ---
error: IN-05: "Buscar" goes nowhere and says nothing
error: IN-08: "home.toSort.answers" goes nowhere and says nothing
error: IN-09: "toClose.visit.A9902200-0000-4000-8000-000000000105" goes nowhere and says nothing
error: MA-135: "Buscar" goes nowhere and says nothing
error: MA-20: "3 meses" goes nowhere and says nothing
error: MA-20: "6 meses" goes nowhere and says nothing
error: MA-20: "12 meses" goes nowhere and says nothing
error: RA-01: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.mild" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.moderate" goes nowhere and says nothing
error: RA-12: "visitForm.reaction.severity.severe" goes nowhere and says nothing
error: RA-13: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-17: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-18: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-23: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-29: "treatmentFlow.photos.takeButton.after" goes nowhere and says nothing
error: RA-31: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-32: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-33: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-35: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: RA-36: "treatmentFlow.saved.summaryToggle" goes nowhere and says nothing
error: WB-16: "photo-offer-choose" goes nowhere and says nothing
error: WB-17: "photo-offer-choose" goes nowhere and says nothing
error: WB-43: "info-link-licenses" goes nowhere and says nothing
error: WB-44: "info-link-licenses" goes nowhere and says nothing
error: WB-45: "info-link-licenses" goes nowhere and says nothing
error: WB-46: "info-link-licenses" goes nowhere and says nothing
error: WB-47: "info-link-licenses" goes nowhere and says nothing
error: WB-53: "photo-offer-choose" goes nowhere and says nothing
  does 1: Abre as opções: de 10 a 60 minutos, ou a duração do serviço.
  does 1: Abre o teclado para buscar o país.
  does 1: Copia o link pessoal.
  does 1: Pede uma resposta antes de seguir.
  does 1: Copia o link de novo.
captured 567 / 645; with elements 567; links 6536
no way in (2): MA-23 MA-25
reached only as a state of another screen (120): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-30 FC-56 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (120): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>FC-03 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-03>FC-05 FC-08>FC-13 FC-08>FT-11 FC-14>FC-34 FC-14>FO-12 FC-16>AD-01 FC-17>FT-10 FC-27>FC-01 FC-29>FC-30 FC-33>AD-01 FC-34>FC-35 FC-34>FC-36 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-33 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

Done at 03:40. Free disk: 52Gi


## Follow-up 2026-12-07 (one agent, flow/forms)

Commits 6353161bd..HEAD on flow/forms. Nothing pushed or deployed.

- Final-run failures (6353161bd): check-ui-patterns Toggle, Turkish doors snapshot (FittingRow), web focus-obscured, the
  audits (sheet headers scroll away at AX sizes, D195), RootView split (RootStageView), 20 s waits raised to Wait's default.
- D196 roundEdge only with Increase Contrast (also the welcome pause button); D197 Pro label on the import choices;
  consentSend.empty title and message reused for the consent list's empty state (258055820).
- D198 12.2 "Ask details if yes": switch in the own-question sheet, published flag, the page's text box, sealed details,
  the answer list ("Yes · Twice").
- D199 photo request details: FormPhotoRequest.details (preset, editable, 240 characters), server PhotoRequestSchema,
  page under the step's title, form test card. File suggestions keep their details in the app only.
- D200 G7: the consent her booking asks for. The app publishes the consent by link she changed last (when the record
  template asks for a consent form), the server keeps it as signConsent and serves it with getFormContext only while
  Pro, the page asks for the signature right after the health form and seals consentSignature with bookingId; the app
  files it into the visit's client (SEC-03). Tests on all three (BookingConsentTests, MailboxConsentTests booking cases,
  mailbox.test.ts G7, form-requests.spec G7).
- Item 8: the prototype catalog had 142 tappable parts that went nowhere (58 distinct); 47 catalog answers fixed them;
  scripts/prototype.sh build and build.py --check are clean.
- HealthAuditUITests at AX5: Close of the consent sheet sat above the screen after More (D195) and drags on the tall
  header did not move the content; the test now drags below it (closeConsentFromBelow).

Results: fast 5649 passed, 1 failed (PolicyViewModelTests.cancelControls: model.policy matched, the service's stored
setup lagged; passes alone, 36/36 with the StoreKit and FormBuilderDraft suites that also failed once under load);
web quick 3317; firebase all (unit 1192, rules 67 + 508, transport 19); check-warnings zero on simulator, device,
Release and test targets; HealthAuditUITests 2/2 (AX5 after the fix), SheetSurfaceAuditUITests 1/1.
