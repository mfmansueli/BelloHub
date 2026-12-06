# Overnight tests, 2026-12-06 (flow/forms at bea6e457 Lint: two lines under 120 characters after the copy pass)

Each run: exit code, time, the tail of its output and every line naming a failure, error or warning. Full output: build/logs/overnight-<name>.txt.

## firebase: exit 0 (03:33 to 03:40)

```
ok   lint   [build/logs/firebase-lint-20261206-033345.log]
ok   typecheck   [build/logs/firebase-typecheck-20261206-033345.log]
ok   build   [build/logs/firebase-build-20261206-033345.log]
ok   audit   [build/logs/firebase-audit-20261206-033345.log]
ok   unit ( Tests 1190 passed (1190))   [build/logs/firebase-unit-20261206-033345.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 505 passed (505))   [build/logs/firebase-rules-and-use-cases-20261206-033345.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261206-033345.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261206-033345.log]
Firebase checks passed
--- tail ---
Installing firebase/functions dependencies
ok   lint   [build/logs/firebase-lint-20261206-033345.log]
ok   typecheck   [build/logs/firebase-typecheck-20261206-033345.log]
ok   build   [build/logs/firebase-build-20261206-033345.log]
ok   audit   [build/logs/firebase-audit-20261206-033345.log]
ok   unit ( Tests 1190 passed (1190))   [build/logs/firebase-unit-20261206-033345.log]
ok   rules-and-use-cases ( Tests 67 passed (67); Tests 505 passed (505))   [build/logs/firebase-rules-and-use-cases-20261206-033345.log]
ok   build-for-emulator   [build/logs/firebase-build-for-emulator-20261206-033345.log]
ok   transport ( Tests 19 passed (19))   [build/logs/firebase-transport-20261206-033345.log]
Firebase checks passed
```

## web: exit 1 (03:40 to 03:50)

```
Full log: build/logs/test-web-full-20261206-034003.log
** playwright FAILED **
  ✘  108 [chromium] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core (12.2s)
  ✘  113 [chromium] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core (10.7s)
  ✘  114 [chromium] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) (11.4s)
  -  357 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (en-US) › the phone field: its errors and the list of countries
  -  360 [webkit] › test/e2e/a11y.spec.ts:39:5 › axe, no violations (ar) › the phone field: its errors and the list of countries
  ✘  464 [webkit] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core (12.1s)
  ✘  469 [webkit] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core (10.9s)
  ✘  470 [webkit] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) (11.8s)
  ✘  718 [lowend] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core (18.6s)
  ✘  720 [lowend] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core (16.1s)
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
    Error: expect(locator).toContainText(expected) failed
    Error: expect(locator).toContainText(expected) failed
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
    Error: expect(locator).toContainText(expected) failed
    Error: expect(locator).toContainText(expected) failed
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
    Error: expect(locator).toContainText(expected) failed
  8 failed
** WEB TESTS FAILED (full) **
--- tail ---
  ✘  464 [webkit] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core (12.1s)
  ✘  469 [webkit] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core (10.9s)
  ✘  470 [webkit] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) (11.8s)
  ✘  718 [lowend] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core (18.6s)
  ✘  720 [lowend] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core (16.1s)
  1) [chromium] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
  2) [chromium] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
    Error: expect(locator).toContainText(expected) failed
  3) [chromium] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) 
    Error: expect(locator).toContainText(expected) failed
  4) [webkit] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
  5) [webkit] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
    Error: expect(locator).toContainText(expected) failed
  6) [webkit] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) 
    Error: expect(locator).toContainText(expected) failed
  7) [lowend] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
    Error: expect(locator).toHaveText(expected) failed
        24 × locator resolved to <p role="alert" class="field-error" data-testid="req-file-notice">…</p>
  8) [lowend] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
    Error: expect(locator).toContainText(expected) failed
  8 failed
  1) [chromium] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
  2) [chromium] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
  3) [chromium] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) 
  4) [webkit] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
  5) [webkit] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
  6) [webkit] › test/e2e/form-requests.spec.ts:390:3 › a consent by link › a guardian signs for someone under 18, and says who they are (canvas 12.3) 
  7) [lowend] › test/e2e/form-requests.spec.ts:140:3 › photo and file requests on a form link › photos and files leave one sealed envelope each, before the answer that lists them, after the authorization @core 
  8) [lowend] › test/e2e/form-requests.spec.ts:349:3 › a consent by link › asks for the name, the agreement and the signature, then seals one signature with the hash of her words @core 
  ok   pages en           grade 3.0 (target <= 8), 4352 words in 648 strings
  ok   pages en-GB        grade 2.9 (target <= 8), 4358 words in 648 strings
  ok   pages pt-BR        ease 59 (target >= 50), 4375 words in 648 strings
  ok   e-mails en         grade 5.3 (target <= 8), 423 words in 32 strings
  ok   e-mails pt-BR      ease 52 (target >= 50), 450 words in 32 strings
  ok   initial JavaScript                   67.4 KB gzip  (budget 80 KB)
** WEB TESTS FAILED (full) **
```

## full: exit 1 (03:50 to 05:49)

```
Full log: build/logs/test-Full-unit-20261206-035115.log
Progress: 0/5585 tests, 0 failed, 5m05s elapsed, ETA 0m00s (test-Full-unit-20261206-035115.log)
2026-12-06 03:56:05.177667+0100 BelloHub[31883:49107659] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x103768d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 03:56:05.177812+0100 BelloHub[31883:49107659] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x103768d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 03:56:46.415307+0100 BelloHub[31883:49108142] [general] <NSItemProvider 0x7024998850> Finished loading data representation for type identifier 'public.jpeg' with error: Error Domain=NSItemProviderErrorDomain Code=-1000 "Cannot load representation of type public.jpeg" UserInfo={NSLocalizedDescription=Cannot load representation of type public.jpeg, NSUnderlyingError=0x16b35d180 {Error Domain=BelloHubTests.PostShareItemTests.(unknown context at $122fb0a3c).Failure Code=1 "(null)"}}
━ Test "The search for faces answers on a picture without one" recorded a known issue at PostRendererTests.swift:173:33: Caught error: Error Domain=com.apple.Vision Code=9 "Could not create inference context" UserInfo={NSLocalizedDescription=Could not create inference context}
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 03:57:17.820476+0100 BelloHub[31883:49109656] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x17ceb2300> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134407 "Request 'B3C74568-427B-4DFD-A572-E72BC72D08AA' was cancelled because the store was removed from the coordinator." UserInfo={NSLocalizedFailureReason=Request 'B3C74568-427B-4DFD-A572-E72BC72D08AA' was cancelled because the store was removed from the coordinator.}
2026-12-06 03:57:17.823072+0100 BelloHub[31883:49109656] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:]_block_invoke(2329): The store was removed before the mirroring delegate could recover from an error:
SwiftData.DefaultStore save failed with error: Error Domain=NSCocoaErrorDomain Code=513 "The file couldn’t be saved because you don’t have permission." UserInfo={NSPersistentStoreOptions={
2026-12-06 03:57:22.164727+0100 BelloHub[31883:49107600] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x17ceb3b80> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 03:57:22.164803+0100 BelloHub[31883:49107600] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x17ceb3b80> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
2026-12-06 03:57:30.478124+0100 BelloHub[31883:49107602] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x17ceb0d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 03:57:30.478179+0100 BelloHub[31883:49107602] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x17ceb0d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
2026-12-06 03:57:31.225067+0100 BelloHub[31883:49107600] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x17ceb0700> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134060 "A Core Data error occurred." UserInfo={NSLocalizedFailureReason=The mirroring delegate could not initialize because it's store was removed from the coordinator.}
2026-12-06 03:57:31.225142+0100 BelloHub[31883:49107600] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:]_block_invoke(2329): The store was removed before the mirroring delegate could recover from an error:
2026-12-06 03:57:39.031050+0100 BelloHub[31883:49107601] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate recoverFromError:](2310): <NSCloudKitMirroringDelegate: 0x17ceb0d20> - Attempting recovery from error: Error Domain=NSCocoaErrorDomain Code=134400 "Unable to initialize without an iCloud account (CKAccountStatusNoAccount)." UserInfo={NSLocalizedFailureReason=Unable to initialize without an iCloud account (CKAccountStatusNoAccount).}
2026-12-06 03:57:39.032457+0100 BelloHub[31883:49107601] [CloudKit] CoreData+CloudKit: -[NSCloudKitMirroringDelegate _recoverFromError:withZoneIDs:forStore:inMonitor:](2623): <NSCloudKitMirroringDelegate: 0x17ceb0d20> - Failed to recover from error: NSCocoaErrorDomain:134400
Recovery encountered the following error: (null):0
✘ Test "Two photos for one booking: the first becomes her photo, the second is offered" recorded an issue at MailboxClientPhotoTests.swift:140:9: Expectation failed: rig.mailbox.photoOffers.map(\.id) == [Self.secondID]
✘ Test "Two photos for one booking: the first becomes her photo, the second is offered" failed after 82.984 seconds with 1 issue.
✘ Suite "MailboxService client photos" failed after 88.899 seconds with 1 issue.
✘ Test run with 5585 tests in 959 suites failed after 286.335 seconds with 2 issues (including 1 known issue).
** TEST FAILED **
Result: Failed: 5583 passed, 1 failed, 0 skipped, 1 expected failures in 581 s
  failed: MailboxClientPhotoTests/twoPhotos()
    Expectation failed: rig.mailbox.photoOffers.map(\.id) == [Self.secondID]
Result bundle: build/results/test-Full-unit-20261206-035115.xcresult
Full log: build/logs/test-Full-ui-20261206-040112.log
Progress: 0/444 tests, 0 failed, 5m06s elapsed, ETA 1h08m (test-Full-ui-20261206-040112.log)
Progress: 0/444 tests, 0 failed, 10m11s elapsed, ETA 1h03m (test-Full-ui-20261206-040112.log)
Progress: 21/444 tests, 0 failed, 15m14s elapsed, ETA 5h06m (test-Full-ui-20261206-040112.log)
Progress: 21/444 tests, 0 failed, 20m17s elapsed, ETA 6h48m (test-Full-ui-20261206-040112.log)
Progress: 67/444 tests, 0 failed, 25m20s elapsed, ETA 2h22m (test-Full-ui-20261206-040112.log)
Progress: 89/444 tests, 0 failed, 30m25s elapsed, ETA 2h01m (test-Full-ui-20261206-040112.log)
Progress: 112/444 tests, 0 failed, 35m29s elapsed, ETA 1h45m (test-Full-ui-20261206-040112.log)
Progress: 133/444 tests, 0 failed, 40m31s elapsed, ETA 1h34m (test-Full-ui-20261206-040112.log)
Progress: 154/444 tests, 0 failed, 45m33s elapsed, ETA 1h25m (test-Full-ui-20261206-040112.log)
Progress: 174/444 tests, 2 failed, 50m34s elapsed, ETA 1h18m (test-Full-ui-20261206-040112.log)
Progress: 196/444 tests, 2 failed, 55m37s elapsed, ETA 1h10m (test-Full-ui-20261206-040112.log)
Progress: 217/444 tests, 2 failed, 1h00m elapsed, ETA 1h03m (test-Full-ui-20261206-040112.log)
Progress: 217/444 tests, 2 failed, 1h05m elapsed, ETA 1h08m (test-Full-ui-20261206-040112.log)
Progress: 239/444 tests, 2 failed, 1h10m elapsed, ETA 1h00m (test-Full-ui-20261206-040112.log)
Progress: 260/444 tests, 2 failed, 1h15m elapsed, ETA 53m41s (test-Full-ui-20261206-040112.log)
Progress: 281/444 tests, 3 failed, 1h20m elapsed, ETA 46m55s (test-Full-ui-20261206-040112.log)
Progress: 301/444 tests, 4 failed, 1h25m elapsed, ETA 40m51s (test-Full-ui-20261206-040112.log)
Progress: 351/444 tests, 4 failed, 1h31m elapsed, ETA 24m07s (test-Full-ui-20261206-040112.log)
Progress: 374/444 tests, 4 failed, 1h36m elapsed, ETA 17m58s (test-Full-ui-20261206-040112.log)
Progress: 374/444 tests, 4 failed, 1h41m elapsed, ETA 18m55s (test-Full-ui-20261206-040112.log)
Progress: 438/444 tests, 4 failed, 1h46m elapsed, ETA 1m27s (test-Full-ui-20261206-040112.log)
** TEST EXECUTE FAILED **
Result: Failed: 384 passed, 4 failed, 78 skipped, 0 expected failures in 6437 s
  failed: CreateAndDeleteUITests/testAServiceIsCreatedAndDeletedFromNewAppointment()
    Failed to determine hittability of "home.quick.newAppointment" Button: Activation point invalid and no suggested hit points based on element frame
  failed: HealthUITests/testNoteAConsentThenEditItToNotSigned()
    XCTAssertTrue failed - an existing record can be deleted
  failed: SendQueueUITests/testOneByOneMovesOnWithLaterAndDontSend()
    XCTAssertTrue failed - no button sendQueue.dontSend
  failed: SetupPreviewUITests/testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas()
    XCTAssertEqual failed: ("Good evening, Maria") is not equal to ("Good morning,") - Home changed
Result bundle: build/results/test-Full-ui-20261206-035115.xcresult
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after CreateAndDeleteUITests.testAServiceIsCreatedAndDeletedFromNewAppointment() stopped on a failure; no test was lost.
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after SendQueueUITests.testOneByOneMovesOnWithLaterAndDontSend() stopped on a failure; no test was lost.
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after HealthUITests.testNoteAConsentThenEditItToNotSigned() stopped on a failure; no test was lost.
note: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after SetupPreviewUITests.testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas() stopped on a failure; no test was lost.
--- tail ---
    [Self.secondID] → ["7f0f4c6e-1c2b-4d6a-9a1e-000000000022"]
Result bundle: build/results/test-Full-unit-20261206-035115.xcresult
Full log: build/logs/test-Full-ui-20261206-040112.log
Tests: 444 to run (0 unit, 444 UI on 2 clones), expected about 1h14m from the last runs' durations
Progress: 0/444 tests, 0 failed, 5m06s elapsed, ETA 1h08m (test-Full-ui-20261206-040112.log)
Progress: 0/444 tests, 0 failed, 10m11s elapsed, ETA 1h03m (test-Full-ui-20261206-040112.log)
Progress: 21/444 tests, 0 failed, 15m14s elapsed, ETA 5h06m (test-Full-ui-20261206-040112.log)
Progress: 21/444 tests, 0 failed, 20m17s elapsed, ETA 6h48m (test-Full-ui-20261206-040112.log)
Progress: 67/444 tests, 0 failed, 25m20s elapsed, ETA 2h22m (test-Full-ui-20261206-040112.log)
Progress: 89/444 tests, 0 failed, 30m25s elapsed, ETA 2h01m (test-Full-ui-20261206-040112.log)
Progress: 112/444 tests, 0 failed, 35m29s elapsed, ETA 1h45m (test-Full-ui-20261206-040112.log)
Progress: 133/444 tests, 0 failed, 40m31s elapsed, ETA 1h34m (test-Full-ui-20261206-040112.log)
Progress: 154/444 tests, 0 failed, 45m33s elapsed, ETA 1h25m (test-Full-ui-20261206-040112.log)
Progress: 174/444 tests, 2 failed, 50m34s elapsed, ETA 1h18m (test-Full-ui-20261206-040112.log)
Progress: 196/444 tests, 2 failed, 55m37s elapsed, ETA 1h10m (test-Full-ui-20261206-040112.log)
Progress: 217/444 tests, 2 failed, 1h00m elapsed, ETA 1h03m (test-Full-ui-20261206-040112.log)
Progress: 217/444 tests, 2 failed, 1h05m elapsed, ETA 1h08m (test-Full-ui-20261206-040112.log)
Progress: 239/444 tests, 2 failed, 1h10m elapsed, ETA 1h00m (test-Full-ui-20261206-040112.log)
Progress: 260/444 tests, 2 failed, 1h15m elapsed, ETA 53m41s (test-Full-ui-20261206-040112.log)
Progress: 281/444 tests, 3 failed, 1h20m elapsed, ETA 46m55s (test-Full-ui-20261206-040112.log)
Progress: 301/444 tests, 4 failed, 1h25m elapsed, ETA 40m51s (test-Full-ui-20261206-040112.log)
Progress: 351/444 tests, 4 failed, 1h31m elapsed, ETA 24m07s (test-Full-ui-20261206-040112.log)
Progress: 374/444 tests, 4 failed, 1h36m elapsed, ETA 17m58s (test-Full-ui-20261206-040112.log)
Progress: 374/444 tests, 4 failed, 1h41m elapsed, ETA 18m55s (test-Full-ui-20261206-040112.log)
Progress: 438/444 tests, 4 failed, 1h46m elapsed, ETA 1m27s (test-Full-ui-20261206-040112.log)
** TEST EXECUTE FAILED **
Result: Failed: 384 passed, 4 failed, 78 skipped, 0 expected failures in 6437 s
  failed: CreateAndDeleteUITests/testAServiceIsCreatedAndDeletedFromNewAppointment()
    Failed to determine hittability of "home.quick.newAppointment" Button: Activation point invalid and no suggested hit points based on element frame
  failed: HealthUITests/testNoteAConsentThenEditItToNotSigned()
    XCTAssertTrue failed - an existing record can be deleted
  failed: SendQueueUITests/testOneByOneMovesOnWithLaterAndDontSend()
    XCTAssertTrue failed - no button sendQueue.dontSend
  failed: SetupPreviewUITests/testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas()
    XCTAssertEqual failed: ("Good evening, Maria") is not equal to ("Good morning,") - Home changed
Result bundle: build/results/test-Full-ui-20261206-035115.xcresult
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after CreateAndDeleteUITests.testAServiceIsCreatedAndDeletedFromNewAppointment() stopped on a failure; no test was lost.
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after SendQueueUITests.testOneByOneMovesOnWithLaterAndDontSend() stopped on a failure; no test was lost.
note: Clone 2 of iPhone 17 - BelloHubUITests-Runner started a new test runner after HealthUITests.testNoteAConsentThenEditItToNotSigned() stopped on a failure; no test was lost.
note: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after SetupPreviewUITests.testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas() stopped on a failure; no test was lost.
```

## warnings: exit 0 (05:49 to 06:14)

```
project.pbxproj has no inline build settings
Privacy checks passed
Accessibility checks passed
Full log: build/logs/check-sim-debug-20261206-054913.log
** BUILD SUCCEEDED **
Full log: build/logs/check-device-debug-20261206-055329.log
** BUILD SUCCEEDED **
Full log: build/logs/check-sim-release-20261206-055752.log
** BUILD SUCCEEDED **
Full log: build/logs/check-tests-20261206-060745.log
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
Full log: build/logs/check-sim-debug-20261206-054913.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Device, Debug
Full log: build/logs/check-device-debug-20261206-055329.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Simulator, Release
Full log: build/logs/check-sim-release-20261206-055752.log
** CLEAN SUCCEEDED **
** BUILD SUCCEEDED **
== Test targets
Full log: build/logs/check-tests-20261206-060745.log
** CLEAN SUCCEEDED **
** TEST BUILD SUCCEEDED **
Zero warnings on simulator, device, Release and the test targets.
```

## audit: exit 1 (06:14 to 11:01)

```
Full log: build/logs/test-Audit-20261206-061417.log
Progress: 0/108 tests, 0 failed, 5m04s elapsed, ETA 12m55s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 10m12s elapsed, ETA 7m47s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 15m18s elapsed, ETA 2m41s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 20m21s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 25m24s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 30m28s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 35m30s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 40m34s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 45m37s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 50m38s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 55m42s elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 1h00m elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 1h05m elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 1h10m elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 1h15m elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 0/108 tests, 0 failed, 1h20m elapsed, ETA 0m00s (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h26m elapsed, ETA 5h56m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h31m elapsed, ETA 6h17m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h36m elapsed, ETA 6h38m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h41m elapsed, ETA 6h59m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h46m elapsed, ETA 7h20m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h51m elapsed, ETA 7h41m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 1h56m elapsed, ETA 8h02m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 2h01m elapsed, ETA 8h22m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 2h06m elapsed, ETA 8h43m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 2h11m elapsed, ETA 9h04m (test-Audit-20261206-061417.log)
Progress: 21/108 tests, 2 failed, 2h16m elapsed, ETA 9h25m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h21m elapsed, ETA 3h18m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h26m elapsed, ETA 3h25m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h31m elapsed, ETA 3h32m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h36m elapsed, ETA 3h39m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h41m elapsed, ETA 3h46m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h46m elapsed, ETA 3h53m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h51m elapsed, ETA 4h00m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 2h56m elapsed, ETA 1h32m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h02m elapsed, ETA 1h34m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h07m elapsed, ETA 1h37m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h12m elapsed, ETA 1h40m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h17m elapsed, ETA 1h42m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h22m elapsed, ETA 1h45m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h27m elapsed, ETA 1h47m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h32m elapsed, ETA 1h50m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h37m elapsed, ETA 1h53m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h42m elapsed, ETA 1h55m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h47m elapsed, ETA 1h58m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h52m elapsed, ETA 2h01m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h57m elapsed, ETA 2h03m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 4h02m elapsed, ETA 2h06m (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h07m elapsed, ETA 36m52s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h12m elapsed, ETA 37m37s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h17m elapsed, ETA 38m23s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h22m elapsed, ETA 39m08s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h27m elapsed, ETA 39m53s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h32m elapsed, ETA 40m38s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h37m elapsed, ETA 41m23s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h42m elapsed, ETA 42m08s (test-Audit-20261206-061417.log)
** TEST FAILED **
Result: Failed: 111 passed, 5 failed, 4 skipped, 0 expected failures in 17150 s
  failed: SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge()
    failed - incident (dark): strip on the trailing edge
  failed: TreatmentFlowAuditUITests/testFlowAtLargestSize()
    Failed to get matching snapshot: No matches found for first query match sequence: `Descendants matching type NavigationBar`, given input App element pid: 93639
  failed: HealthAuditUITests/testHealthAtDefaultSize()
    XCTAssertTrue failed - en consent edit
  failed: HealthAuditUITests/testHealthAtLargestSize()
    XCTAssertTrue failed - en AX5 consent edit
  failed: BoardsOnboardingUITests/testUnitedStatesLists()
    XCTAssertTrue failed - injectables
Result bundle: build/results/test-Audit-20261206-061417.xcresult
warning: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after TreatmentFlowAuditUITests.testFlowAtDefaultSize() passed; check that every test is in the counts.
note: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after BoardsOnboardingUITests.testUnitedStatesLists() stopped on a failure; no test was lost.
--- tail ---
Progress: 45/108 tests, 2 failed, 2h41m elapsed, ETA 3h46m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h46m elapsed, ETA 3h53m (test-Audit-20261206-061417.log)
Progress: 45/108 tests, 2 failed, 2h51m elapsed, ETA 4h00m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 2h56m elapsed, ETA 1h32m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h02m elapsed, ETA 1h34m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h07m elapsed, ETA 1h37m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h12m elapsed, ETA 1h40m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h17m elapsed, ETA 1h42m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h22m elapsed, ETA 1h45m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h27m elapsed, ETA 1h47m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h32m elapsed, ETA 1h50m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h37m elapsed, ETA 1h53m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h42m elapsed, ETA 1h55m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h47m elapsed, ETA 1h58m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h52m elapsed, ETA 2h01m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 3h57m elapsed, ETA 2h03m (test-Audit-20261206-061417.log)
Progress: 71/108 tests, 2 failed, 4h02m elapsed, ETA 2h06m (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h07m elapsed, ETA 36m52s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h12m elapsed, ETA 37m37s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h17m elapsed, ETA 38m23s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h22m elapsed, ETA 39m08s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h27m elapsed, ETA 39m53s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h32m elapsed, ETA 40m38s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h37m elapsed, ETA 41m23s (test-Audit-20261206-061417.log)
Progress: 94/108 tests, 2 failed, 4h42m elapsed, ETA 42m08s (test-Audit-20261206-061417.log)
** TEST FAILED **
Result: Failed: 111 passed, 5 failed, 4 skipped, 0 expected failures in 17150 s
  failed: SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge()
    failed - incident (dark): strip on the trailing edge
  failed: TreatmentFlowAuditUITests/testFlowAtLargestSize()
    Failed to get matching snapshot: No matches found for first query match sequence: `Descendants matching type NavigationBar`, given input App element pid: 93639
  failed: HealthAuditUITests/testHealthAtDefaultSize()
    XCTAssertTrue failed - en consent edit
  failed: HealthAuditUITests/testHealthAtLargestSize()
    XCTAssertTrue failed - en AX5 consent edit
  failed: BoardsOnboardingUITests/testUnitedStatesLists()
    XCTAssertTrue failed - injectables
Result bundle: build/results/test-Audit-20261206-061417.xcresult
warning: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after TreatmentFlowAuditUITests.testFlowAtDefaultSize() passed; check that every test is in the counts.
note: Clone 1 of iPhone 17 - BelloHubUITests-Runner started a new test runner after BoardsOnboardingUITests.testUnitedStatesLists() stopped on a failure; no test was lost.
```

## capture-forms: exit 1 (11:01 to 11:10)

```
Full log: build/logs/test-Full-20261206-110424.log
Progress: 0/1 tests, 0 failed, 5m02s elapsed, ETA 0m00s (test-Full-20261206-110424.log)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 358 s
Result bundle: build/results/test-Full-20261206-110123.xcresult
nothing missedwarning: FO-04: position 1: the pixels differ by 12.4
warning: FO-04: the long picture is not the same as the screen (4.9)
20 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-03: "newClient.phoneField.countryMenu" goes nowhere and says nothing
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
error: AD-35: "newClient.phoneField.countryMenu" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FO-01: "forms.new.ownForm" goes nowhere and says nothing
error: FO-02: "forms.new.ownForm" goes nowhere and says nothing
error: FO-04: "formTemplate.row.skinFollowUp" goes nowhere and says nothing
error: FO-04: "formTemplate.row.facialAssessment" goes nowhere and says nothing
error: FO-04: "formTemplate.row.homeCare" goes nowhere and says nothing
error: FO-04: "formTemplate.row.visitFeedback" goes nowhere and says nothing
error: FO-04: "formTemplate.row.afterVisit" goes nowhere and says nothing
error: FO-05: "formBuilder.addPhotos" goes nowhere and says nothing
error: FO-05: "formBuilder.addFiles" goes nowhere and says nothing
error: FO-06: "formBuilder.add" goes nowhere and says nothing
error: FO-07: "formQuestion.next" goes nowhere and says nothing
error: FO-08: "formBuilder.add" goes nowhere and says nothing
error: FO-11: "formTemplates.own.addButton" goes nowhere and says nothing
error: FO-12: "formSend.client" goes nowhere and says nothing
error: FO-16: "formSend.client" goes nowhere and says nothing
error: FO-32: "forms.createButton" goes nowhere and says nothing
error: FO-33: "forms.createButton" goes nowhere and says nothing
error: FO-39: "forms.createButton" goes nowhere and says nothing
error: FO-50: "forms.createButton" goes nowhere and says nothing
error: FO-60: "Buscar" goes nowhere and says nothing
error: FO-61: "formSend.client" goes nowhere and says nothing
error: FO-61: "formSend.chosenForm" goes nowhere and says nothing
error: FO-64: "formSend.client" goes nowhere and says nothing
error: FO-64: "formSend.chosenForm" goes nowhere and says nothing
error: FO-66: "formSend.client" goes nowhere and says nothing
error: FO-75: "forms.createButton" goes nowhere and says nothing
error: FO-77: "formSend.client" goes nowhere and says nothing
error: FO-78: "formSend.client" goes nowhere and says nothing
error: FO-78: "formSend.chosenForm" goes nowhere and says nothing
error: FO-85: "formSend.client" goes nowhere and says nothing
error: FO-85: "formSend.chosenForm" goes nowhere and says nothing
error: FO-86: "formSend.client" goes nowhere and says nothing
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
--- tail ---
error: FO-78: "formSend.client" goes nowhere and says nothing
error: FO-78: "formSend.chosenForm" goes nowhere and says nothing
error: FO-85: "formSend.client" goes nowhere and says nothing
error: FO-85: "formSend.chosenForm" goes nowhere and says nothing
error: FO-86: "formSend.client" goes nowhere and says nothing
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
captured 564 / 645; with elements 564; links 6537
no way in (2): MA-23 MA-25
reached only as a state of another screen (116): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-75 FO-77 FO-78 FO-85 FO-86 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (114): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-14>FC-34 FC-16>AD-01 FC-17>FT-10 FC-17>FC-67 FC-17>AD-06 FC-27>FC-01 FC-33>AD-01 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

## capture-formsending: exit 1 (11:10 to 11:20)

```
Full log: build/logs/test-Full-20261206-111224.log
Progress: 0/1 tests, 0 failed, 5m02s elapsed, ETA 0m00s (test-Full-20261206-111224.log)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 450 s
Result bundle: build/results/test-Full-20261206-111047.xcresult
nothing missedwarning: FO-75: position 1: the pixels differ by 14.8
warning: FO-75: the seam after position 0 differs by 7.6
warning: FO-76: position 1: the pixels differ by 12.6
warning: FO-76: the seam after position 0 differs by 7.2
14 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-03: "newClient.phoneField.countryMenu" goes nowhere and says nothing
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
error: AD-35: "newClient.phoneField.countryMenu" goes nowhere and says nothing
error: AD-43: "appointment.photo.take" goes nowhere and says nothing
error: AD-44: "appointment.photo.take" goes nowhere and says nothing
error: AD-57: "appointment.photo.take" goes nowhere and says nothing
error: FO-01: "forms.new.ownForm" goes nowhere and says nothing
error: FO-02: "forms.new.ownForm" goes nowhere and says nothing
error: FO-04: "formTemplate.row.skinFollowUp" goes nowhere and says nothing
error: FO-04: "formTemplate.row.facialAssessment" goes nowhere and says nothing
error: FO-04: "formTemplate.row.homeCare" goes nowhere and says nothing
error: FO-04: "formTemplate.row.visitFeedback" goes nowhere and says nothing
error: FO-04: "formTemplate.row.afterVisit" goes nowhere and says nothing
error: FO-05: "formBuilder.addPhotos" goes nowhere and says nothing
error: FO-05: "formBuilder.addFiles" goes nowhere and says nothing
error: FO-06: "formBuilder.add" goes nowhere and says nothing
error: FO-07: "formQuestion.next" goes nowhere and says nothing
error: FO-08: "formBuilder.add" goes nowhere and says nothing
error: FO-11: "formTemplates.own.addButton" goes nowhere and says nothing
error: FO-12: "formSend.client" goes nowhere and says nothing
error: FO-16: "formSend.client" goes nowhere and says nothing
error: FO-32: "forms.createButton" goes nowhere and says nothing
error: FO-33: "forms.createButton" goes nowhere and says nothing
error: FO-39: "forms.createButton" goes nowhere and says nothing
error: FO-50: "forms.createButton" goes nowhere and says nothing
error: FO-60: "Buscar" goes nowhere and says nothing
error: FO-61: "formSend.client" goes nowhere and says nothing
error: FO-61: "formSend.chosenForm" goes nowhere and says nothing
error: FO-64: "formSend.client" goes nowhere and says nothing
error: FO-64: "formSend.chosenForm" goes nowhere and says nothing
error: FO-65: "formBuilder.add" goes nowhere and says nothing
error: FO-66: "formSend.client" goes nowhere and says nothing
error: FO-66: "formSend.create.template" goes nowhere and says nothing
error: FO-66: "formSend.create.blank" goes nowhere and says nothing
error: FO-75: "forms.new.ownForm" goes nowhere and says nothing
error: FO-75: "forms.send.B0A2D500-0000-4000-8000-000000000110" goes nowhere and says nothing
error: FO-75: "forms.send.B0A2D500-0000-4000-8000-000000000120" goes nowhere and says nothing
error: FO-77: "formSend.client" goes nowhere and says nothing
error: FO-78: "formSend.client" goes nowhere and says nothing
error: FO-78: "formSend.chosenForm" goes nowhere and says nothing
error: FO-85: "formSend.client" goes nowhere and says nothing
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
--- tail ---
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
  does 1: Pede uma resposta antes de seguir.
  does 1: Copia o link de novo.
captured 564 / 645; with elements 564; links 6534
no way in (2): MA-23 MA-25
reached only as a state of another screen (118): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (116): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-14>FC-34 FC-16>AD-01 FC-17>FT-10 FC-17>FC-67 FC-17>AD-06 FC-27>FC-01 FC-33>AD-01 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

## capture-record: exit 1 (11:20 to 11:51)

```
Full log: build/logs/test-Full-20261206-112152.log
Progress: 0/1 tests, 0 failed, 5m02s elapsed, ETA 0m00s (test-Full-20261206-112152.log)
Progress: 0/1 tests, 0 failed, 10m03s elapsed, ETA 0m00s (test-Full-20261206-112152.log)
Progress: 0/1 tests, 0 failed, 15m06s elapsed, ETA 0m00s (test-Full-20261206-112152.log)
Progress: 0/1 tests, 0 failed, 20m07s elapsed, ETA 0m00s (test-Full-20261206-112152.log)
Progress: 0/1 tests, 0 failed, 25m08s elapsed, ETA 0m00s (test-Full-20261206-112152.log)
Result: Passed: 1 passed, 0 failed, 0 skipped, 0 expected failures in 1723 s
Result bundle: build/results/test-Full-20261206-112011.xcresult
the screen did not scroll back: 64 points leftwarning: FC-01: position 1: the pixels differ by 17.6
warning: FC-01: position 2: the pixels differ by 7.9
warning: FC-01: the seam after position 0 differs by 11.5
warning: FC-01: the seam after position 1 differs by 5.9
warning: FC-03: position 1: the pixels differ by 6.7
warning: FC-03: the seam after position 0 differs by 5.8
warning: FC-08: position 1: the pixels differ by 17.4
warning: FC-17: position 1: the pixels differ by 9.9
warning: FC-21: position 1: the pixels differ by 15.2
warning: FC-26: position 1: the pixels differ by 14.1
warning: FC-41: position 1: the pixels differ by 17.4
warning: FC-41: position 2: the pixels differ by 8.0
warning: FC-41: the seam after position 0 differs by 11.3
warning: FC-41: the seam after position 1 differs by 6.0
warning: FC-44: position 1: the pixels differ by 8.0
warning: FC-44: the seam after position 0 differs by 10.9
warning: FC-46: position 1: the pixels differ by 7.7
warning: FC-46: the seam after position 0 differs by 9.1
warning: FC-47: position 1: the pixels differ by 17.4
warning: FC-47: position 2: the pixels differ by 6.7
warning: FC-47: the seam after position 0 differs by 10.4
warning: FC-47: the seam after position 1 differs by 8.2
55 pictures taken from /Users/iagoxavierdelima/Desktop/Projects/BelloHub/.claude/worktrees/w16-forms/build/prototype/app
error: AD-03: "newClient.phoneField.countryMenu" goes nowhere and says nothing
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
error: AD-35: "newClient.phoneField.countryMenu" goes nowhere and says nothing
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
--- tail ---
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
captured 567 / 645; with elements 567; links 6527
no way in (2): MA-23 MA-25
reached only as a state of another screen (120): EN-04 EN-06 EN-17 EN-33 EN-34 EN-49 EN-50 EN-53 EN-54 EN-55 EN-56 EN-57 EN-58 EN-59 EN-60 EN-61 EN-62 EN-63 EN-64 EN-65 EN-66 EN-67 EN-68 EN-69 EN-70 EN-71 IN-03 IN-07 IN-08 IN-09 IN-10 IN-11 IN-13 AG-02 AG-06 AG-11 AG-14 AG-15 AG-16 AD-21 AD-26 AD-27 CL-02 CL-03 CL-04 CL-05 CL-06 CL-08 CL-13 FC-21 FC-22 FC-30 FC-56 FC-68 FC-69 RA-23 RA-24 RA-28 RA-29 RA-30 RA-31 RA-36 RA-42 FT-02 FT-06 FT-08 FT-10 FT-22 FO-01 FO-16 FO-17 FO-43 FO-44 FO-45 FO-48 FO-49 FO-50 FO-51 FO-54 FO-55 FO-63 FO-64 FO-65 FO-75 FO-77 FO-78 FO-85 FO-86 FO-87 AL-02 AL-11 AL-12 AL-17 AL-18 AL-19 AL-20 MA-06 MA-14 MA-15 MA-48 MA-58 MA-60 MA-61 MA-69 MA-70 WB-04 WB-05 WB-06 WB-11 WB-14 WB-17 WB-21 WB-25 WB-29 WB-34 WB-41 WB-42 WB-49 WB-73 WB-74
no way out (3): WB-41 WB-48 WB-74
no elements saved (0): 
"opens" without a hotspot (122): EN-01>EN-05 EN-01>EN-06 EN-03>EN-04 EN-03>EN-06 EN-14>IN-03 EN-16>EN-17 EN-16>IN-01 EN-18>EN-19 EN-21>IN-01 EN-24>EN-28 EN-36>EN-01 IN-01>AD-10 IN-01>RA-01 IN-04>MA-68 IN-05>RA-01 IN-08>AL-12 IN-10>MA-71 IN-14>IN-15 AG-01>AD-10 AG-01>AG-06 AG-02>AD-10 AG-04>AG-01 AD-01>AD-06 AD-07>AG-01 AD-10>RA-01 AD-10>IN-17 AD-13>RA-01 AD-18>AD-19 AD-19>AD-20 AD-20>AG-01 AD-23>AD-01 AD-27>AD-19 CL-01>CL-03 CL-01>CL-06 CL-06>AD-01 CL-07>CL-08 CL-07>CL-10 CL-08>AD-01 CL-09>AD-01 CL-10>MA-58 CL-11>CL-12 CL-11>CL-13 CL-17>FC-01 CL-24>CL-10 FC-01>FC-03 FC-01>AD-01 FC-01>IN-17 FC-01>FC-21 FC-01>FC-22 FC-01>FC-28 FC-03>FC-05 FC-08>FC-13 FC-08>FT-11 FC-14>FC-34 FC-14>FO-12 FC-16>AD-01 FC-17>FT-10 FC-27>FC-01 FC-29>FC-30 FC-33>AD-01 FC-34>FC-35 FC-34>FC-36 RA-01>RA-09 RA-01>RA-38 RA-05>RA-01 RA-07>RA-01 RA-08>RA-01 RA-10>AD-01 RA-38>RA-06 FT-01>FT-02 FT-11>FT-18 FT-11>FT-22 FO-02>FO-32 FO-03>MA-57 FO-04>FO-05 FO-04>FO-06 FO-06>FO-08 FO-06>FO-51 FO-10>FO-90 FO-13>FO-15 FO-13>WB-32 FO-32>FO-04 FO-32>FO-33 FO-33>FO-05 FO-35>FO-41 FO-35>FO-83 FO-41>FO-42 FO-41>FO-43 FO-41>FO-44 FO-41>FO-45 FO-51>FO-52 FO-52>FO-06 FO-53>FO-89 FO-59>FO-10 FO-61>FO-60 FO-61>FO-86 FO-86>FO-87 FO-87>FO-65 AL-01>AL-17 AL-06>IN-17 AL-12>CL-10 AL-17>FC-34 MA-08>WB-04 MA-11>MA-12 MA-11>MA-15 MA-11>WB-01 MA-12>WB-01 MA-22>MA-23 MA-22>MA-25 MA-35>AD-19 MA-46>MA-48 MA-55>WB-02 MA-57>MA-58 WB-01>WB-69 WB-05>WB-17 WB-13>WB-14 WB-18>WB-19 WB-22>WB-19 WB-27>WB-29 WB-33>WB-34 WB-36>WB-37 WB-40>FO-17
```

Done at 11:51. Free disk: 56Gi

## Triage (first read, 2026-12-06 11:52; to fix in the next round)

- firebase: all passed (1190 unit, 572 rules and use cases, 19 transport).
- web full: 8 failed, all in test/e2e/form-requests.spec.ts (photos and files sealed one by one; consent by link; guardian), on chromium, webkit and lowend: toHaveText failures, most likely the e2e tests still expect the words before the copy pass (LANG-51, 375645f1). Update the expectations (or read the strings from i18n).
- unit: 5583 passed, 1 failed: MailboxClientPhotoTests/twoPhotos (took 83 s; it also failed under load for F2 and passed alone: likely a timing-sensitive test, make it wait on a condition).
- UI full: 384 passed, 4 failed: CreateAndDeleteUITests/testAServiceIsCreatedAndDeletedFromNewAppointment, HealthUITests/testNoteAConsentThenEditItToNotSigned (F4 changed the consent sheet?), SendQueueUITests/testOneByOneMovesOnWithLaterAndDontSend, SetupPreviewUITests/testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas ("Good evening, Maria" vs "Good morning,": the test depends on the time of day; inject the time).
- check-warnings: zero warnings (exit 0).
- audit: 111 passed, 5 failed: SheetSurfaceAuditUITests/testEveryPresentationIsOneSurfaceEdgeToEdge, TreatmentFlowAuditUITests/testFlowAtLargestSize, HealthAuditUITests (default and largest size), BoardsOnboardingUITests/testUnitedStatesLists. Read build/results/test-Audit-20261206-061417.xcresult.
- captures (testForms, testFormSending, testClientRecord): the app tests passed; the prototype page build stopped on "AD-03: newClient.phoneField.countryMenu goes nowhere and says nothing" (give it a target under links in design/prototype/app/catalog.json). Compare the new captures with the canvases formularios-refino-2026-12, formularios-fotos-2026-12, documentos-adicionar-2026-12.


## Fixes (2026-12-06 afternoon, one agent)

Each failure was looked into for its real cause. The listed tests were then re-run alone with `scripts/test.sh only`.

- **web e2e form-requests (8 failed across 3 projects)**: the test was wrong. The spec hard-coded the English words from before the copy pass (LANG-51) and the old authorization version `2026-12`. It now reads the words from `web/src/i18n/en.json` and the version from `AUTHORIZATION_TEXT_VERSION`. Result: 33 passed (chromium, webkit, lowend). Commit a18d7532.
- **MailboxClientPhotoTests/twoPhotos**: the test was wrong. Under load, the second photo's sync took longer than the rig's 10 s wait. It now waits on the main actor until the offers show only the second photo. Passed in fast.
- **HealthUITests/testNoteAConsentThenEditItToNotSigned**: the test was wrong. F4 moved Delete under "More" (D130). A new helper `openConsentMore()` opens it (also used by HealthAuditUITests). Passed.
- **SetupPreviewUITests**: the test was wrong. It read Home's greeting before the profile and the business time zone had loaded, so it saw "Good evening, Maria" and then "Good morning,". It now waits for the name in the greeting, and the end check polls. Passed.
- **CreateAndDeleteUITests/testAServiceIsCreatedAndDeletedFromNewAppointment**: the test was wrong. It asked `isHittable` of Home's New appointment button before the button had a frame. The test now polls for a frame first, here and in `openNewAppointmentFromHome`. The whole class passed (6).
- **SendQueueUITests/testOneByOneMovesOnWithLaterAndDontSend**: the app was wrong. The run only had 2 messages. Elisa's no-show of Saturday was missing because, with the app opened straight on Alerts, nothing had read her week since the launch's `bookingSetup.clear()`. The queue then planned with the starter Monday-to-Friday week, and a Saturday no-show waited for Monday. That is why it failed on a Sunday and passed on Friday. `SendQueueSeedHoursTests` (new) proves the planner gives 3 at every hour of 75 days with her real week. Fix: `RootView` reads her week (`bookingSetup.load`) when the app opens. The test also waits for "3" on Send one by one, because the run is a snapshot taken at the tap. SendQueueUITests passed (3/3).
- **BoardsOnboardingUITests/testUnitedStatesLists**: the test was wrong. Turning a profession off shows a toast above Continue, over the grid's last row, where the injector card is. The tap on "injectables" landed on the toast, nothing was chosen, and Continue stayed disabled. The next profession is now chosen before the previous one is turned off. Passed.
- **TreatmentFlowAuditUITests/testFlowAtLargestSize**: the test was wrong. `AuditGeometry` asked a navigation bar `exists` and then read its `frame`. On the German "Visit saved" screen at AX5 the form's bar left between the two calls, and the read failed the audit. Each bar is now read once as a snapshot. Result: passed.
- **HealthAuditUITests (default + largest)**: the overnight cause was the same "More" change (test). The re-run at AX5 then found the patch row missing in de and hi: at AX5 the list keeps only the rows near the screen, and the row could be above. The test now looks from the top too and says when the sheet did not save. Default size passed; largest: still fails. The cause is in the app, at AX5 in de and hi. The patch test sheet's pinned header (title and "Private…" subtitle) covers the top half of the sheet. The result grid (4×1) sits under it after `scrollAboveBottomBar`, so the tap meant for "no reaction" lands on the header, nothing is chosen, and Save stays off. The screenshot also shows the result picker's "Check later" still in English in German, waiting for the translator pass. Left open: the header at AX5 needs a design decision (let the header scroll away, or collapse it at the accessibility sizes), and the test then needs to scroll the grid below the header.
- **SheetSurfaceAuditUITests (incident, dark)**: the test was wrong. The Log a reaction sheet is on the client's mist (D164), like the patch test and consent sheets, so its colors reach the edges. It is now marked `reachesEdges`, as they are. Run with `TEST_RUNNER_SHEET_ONLY=incident`, dark and light: passed.
- **AD-03 catalog**: `newClient.phoneField.countryMenu` now says what it does (it opens the country list, as EN-39). `build.py` no longer lists AD-03. 178 other "goes nowhere and says nothing" errors remain from the new overnight captures (hot.json: appointment photo, treatment flow summary, forms send, web pages, and others). They are older catalog gaps, not caused by these changes, and are left for the capture pass.

Also in this round: the PDF and CSV exports say "No result noted" for a patch test with no result (`health.patch.result.notNoted`, its own key). 12.2 got the "Required" switch on her own health questions. "Ask details if yes" is not built: the intake page has no detail field for a yes/no answer, so it needs a web field and an answer shape for the detail, read by the app.

Re-runs: fast 5612 passed; test-web quick 3308 passed; ConsentByLinkUITests 3/3; HealthUITests + SetupPreviewUITests + SendQueueUITests 7/8, then SendQueueUITests 3/3 after the RootView fix; CreateAndDeleteUITests 6/6; BoardsOnboardingUITests/testUnitedStatesLists, HealthAuditUITests (3 of 4), TreatmentFlowAuditUITests/testFlowAtLargestSize and SheetSurfaceAuditUITests (incident) passed.
