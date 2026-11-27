# w5-counterfix (wave 5): the free-registration card UI test

Branch flow/w5-counterfix, from flow-completeness (e9f603b0).

## Root cause (found)

`ClientsUITests.testTheFreeRegistrationCounterOnHomeAndClientsOpensPlan` taps "Not now" on Home's card at 2 left.
`HomeViewModel` built its `DefaultsRegistrationNudgeStore()` on `UserDefaults.standard`, while a UI-test launch only
empties its own suite (`AppDependencies.uiTestSuite`). After the test's first pass (on flow/w5-japp2) the dismissal
`[{"remaining":2,...}]` stayed in the base "iPhone 17" simulator's standard defaults (seen in
`Library/Preferences/com.bellohub.plist` of the app container), and every later run, and every clone xcodebuild made
from that simulator, hid the card. The merges (J-server, L0, copy) were not the cause; moving `ImportUITestSeeding`
could not help. A real user was not affected (her app's defaults are `.standard` anyway), but the store reading a
different defaults than the session was the bug at the root.

## Done

- 8558e41f: the dismissals belong to `ClientRegistrationService` (`nudgeDismissals`, `dismissNudge(_:now:)`, read
  again in `refreshUsage` so a deleted account starts clean), built by `AppDependencies` with
  `DefaultsRegistrationNudgeStore(defaults:)` on the session's defaults (standard in the app, the test suite in a UI-test
  launch). `DefaultsRegistrationNudgeStore` no longer defaults to `.standard`; previews and tests get
  `InMemoryRegistrationNudgeStore`. `HomeViewModel` lost its `nudges` parameter and reads the service.
  Tests: `HomeViewModelTests.registrationCard` (a Home built again reads the same dismissals),
  `ClientRegistrationServiceTests.nudgeDismissalsFollowTheStore`.

## Tests (after merging flow-completeness 6050b8e6)

- 0e2b180b merge; 5df8cc8a SwiftLint follow-up (no new warnings: nudge test in `ClientRegistrationNudgeTests`, shorter
  `AppDependencies` builders).
- `scripts/test.sh fast`: 3150 passed, 0 warnings.
- `scripts/test.sh only` ClientsUITests, HomeUITests, ImportClientsUITests: 19 passed, including
  `testTheFreeRegistrationCounterOnHomeAndClientsOpensPlan`, on the base simulator that still holds the stale
  `.standard` dismissal.
- FT-12 marked in docs/plans/wave-5.md. No docs/flows row names the Home card, so no flow row changed.

## Seen, not fixed (out of scope)

- `HomeViewModel`, `AlertsViewModel`, `FollowUpsViewModel` and `AgendaDigestSource` default to
  `DefaultsNotificationPrefsStore()` on `.standard` while `NotificationService` in a UI-test launch writes the test
  suite: the same class of leak for notification choices in UI tests.
- The base simulator's app Preferences folder holds thousands of `account-tests-*` / `test.timeZoneNotice*` plists
  left by unit tests.

## Keys for the copywriter

None (no visible text changed).
