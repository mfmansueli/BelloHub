//
//  ICloudSyncUITests.swift
//  BelloHubUITests
//

import XCTest

/// docs/13 flow 19 (D102): the vault's iCloud sync as she sees it. iCloud full shows on Home and in Privacy and
/// security; every other state only in Privacy's "In your iCloud" line. `-uiSync` fixes the state of the launch.
@MainActor
final class ICloudSyncUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testICloudFullShowsOnHomeAndInPrivacy() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSync", "full"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 8))
        let banner = app.element("syncNotice.iCloudFull")
        XCTAssertTrue(banner.waitForExistence(timeout: 5), "Home does not say iCloud is full")
        XCTAssertTrue(banner.label.contains("iCloud is full"), banner.label)

        let row = openPrivacyICloudRow(app)
        XCTAssertTrue(row.label.contains("In your iCloud"), row.label)
        XCTAssertTrue(row.label.contains("storage is full"), row.label)
        XCTAssertTrue(row.label.contains("stay on this iPhone"), row.label)
    }

    func testUpToDateSaysSoInPrivacyAndNothingOnHome() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.element("syncNotice.iCloudFull").exists)

        let row = openPrivacyICloudRow(app)
        XCTAssertTrue(row.label.contains("Up to date"), row.label)
        XCTAssertFalse(row.label.contains("No Bello Hub copy"), "the old no-iCloud wording is gone")
    }

    func testSignedOutOfICloudIsSaidInPrivacyOnly() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSync", "signedOut"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 8))
        XCTAssertFalse(app.element("syncNotice.iCloudFull").exists, "Home does not nag about iCloud being off")

        let row = openPrivacyICloudRow(app)
        XCTAssertTrue(row.label.contains("Sign in to iCloud"), row.label)
    }

    func testOfflineSaysChangesWait() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSync", "offline"])
        let row = openPrivacyICloudRow(app)
        XCTAssertTrue(row.label.contains("Offline"), row.label)
    }

    /// ENTRY-05 with sync on: a known account on an empty iPhone waits for its records from iCloud (the arrival and
    /// "Open my workspace" are `OnboardingICloudRestoreTests`); signed out of iCloud, only the backup way is offered.
    func testAReturningProfessionalWaitsForHerRecordsFromICloud() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiOnline", "returning"])
        app.createAccount()
        XCTAssertTrue(app.element("onboarding.welcomeBack").waitForExistence(timeout: 10))
        XCTAssertTrue(app.element("onboarding.welcomeBack.looking").waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("onboarding.welcomeBack").label.contains("iCloud"))

        let signedOut = XCUIApplication.launchedForUITests(
            arguments: ["-uiOnline", "returning", "-uiSync", "signedOut"]
        )
        signedOut.createAccount()
        XCTAssertTrue(signedOut.element("onboarding.welcomeBack").waitForExistence(timeout: 10))
        XCTAssertFalse(signedOut.element("onboarding.welcomeBack.looking").exists)
        XCTAssertTrue(signedOut.element("onboarding.welcomeBack.restoreLink").exists)
    }

    // MARK: - Helpers

    private func openPrivacyICloudRow(_ app: XCUIApplication) -> XCUIElement {
        app.openMoreRow("more.privacyRow")
        let row = app.element("privacy.icloudRow")
        XCTAssertTrue(row.waitForExistence(timeout: 5), "no In your iCloud row")
        return row
    }
}
