# Owner Pro testing: completion handoff

30 November 2026. Scope: explain/refine the record/forms information architecture and enable the owner's development
testing. This is separate from the broader W5 implementation and regression work running in another session.

- Code and usability review were incorporated in local commit `6902e706` and remain present on `layout-tweaks`.
  The working tree's tracked files were clean on resumption. Do not redo or revert subsequent W5 work.
- The three Development Pro access unit tests passed in `test-Full-unit-20261130-215223.log`; that run passed
  4,213 unit tests in 709 suites, with two known issues. The UI test
  `ProTestingUITests.testDevelopmentAccessUnlocksTheFormBuilderWithoutPurchasing` passed in
  `test-Full-20261130-205414.log` after its earlier failure. No redundant rerun was started.
- A separate Full UI regression was running on resumption and had failures outside this targeted result.
  Its success is not claimed by this handoff. No running test job was interrupted and no concurrent xcodebuild
  was started.
- Installed the already compiled signed development artifact
  `build/DerivedData/Build/Products/Debug-iphoneos/BelloHub.app` on the owner-selected `iago Lima iphone`
  (iPhone 15 Pro). Installation succeeded. This uses the available device build, not a claim that every later
  source commit has been rebuilt and installed.
- Initial launch was refused because the phone was locked. The owner unlocked it; a subsequent launch of
  `com.bellohub` with `-devProTesting` succeeded. The launch opts enable session-only test access; no purchase,
  permanent account entitlement or server-plan change was created.
- The in-app switch is More > Plan > Development testing > Enable Pro for testing. It can re-enable access
  after a normal process restart. Signing out clears it. It is absent from Release/TestFlight builds.
- Full recommendations and the fictional-client real-link test walkthrough are in
  `docs/plans/client-record-forms-usability-review.md`. The proposed production UX changes are not represented
  as implemented by the testing switch.
- No real client form was submitted or outbound client message sent during this handoff. A real authenticated
  published-page/browser/mailbox round trip still requires the owner's test interaction; do not claim it passed.
