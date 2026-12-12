//
//  ICloudSyncUITests.swift
//  BelloHubUITests
//

import XCTest

/// docs/13 flow 19 (D102): the vault's iCloud sync as she sees it. iCloud full is a badge on her avatar on Home, a line
/// in her profile card in Quick access and More that opens Privacy and security, and Privacy's "In your iCloud" line
/// (HOME-2, D123: no banner on Home); every other state only in Privacy. `-uiSync` fixes the state of the launch.
@MainActor
final class ICloudSyncUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testICloudFullShowsOnTheAvatarInTheProfileCardsAndInPrivacy() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSync", "full"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        XCTAssertFalse(app.element("syncNotice.iCloudFull").exists, "Home has no iCloud banner any more")
        let avatar = app.buttons["home.avatarButton"]
        XCTAssertTrue(avatar.waitToExist(timeout: 5))
        XCTAssertTrue(avatarValue(avatar).contains("iCloud is full"), "the avatar does not say iCloud is full")

        avatar.tap()
        let line = app.element("home.quickAccess.iCloudFull")
        XCTAssertTrue(line.waitToExist(timeout: 5), "Quick access does not say iCloud is full")
        XCTAssertTrue(line.label.contains("new changes stay on this iPhone"), line.label)
        line.tap()
        let row = app.element("privacy.icloudRow")
        XCTAssertTrue(row.waitToExist(timeout: 5), "the line does not open Privacy and security")
        XCTAssertTrue(row.label.contains("iCloud"), row.label)
        XCTAssertTrue(row.label.contains("storage is full"), row.label)
        XCTAssertTrue(row.label.contains("stay on this iPhone"), row.label)

        app.goBack()
        XCTAssertTrue(app.element("more.profileCard.iCloudFull").waitToExist(timeout: 5), "More does not say it")
    }

    func testUpToDateSaysSoInPrivacyAndNothingOnHome() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        XCTAssertFalse(avatarValue(app.buttons["home.avatarButton"]).contains("iCloud"))

        let row = openPrivacyICloudRow(app)
        XCTAssertFalse(app.element("more.profileCard.iCloudFull").exists)
        XCTAssertTrue(row.label.contains("Up to date"), row.label)
        XCTAssertFalse(row.label.contains("No Bello Hub copy"), "the old no-iCloud wording is gone")
    }

    func testSignedOutOfICloudIsSaidInPrivacyOnly() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSync", "signedOut"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        XCTAssertFalse(avatarValue(app.buttons["home.avatarButton"]).contains("iCloud"),
                       "Home does not nag about iCloud being off")

        let row = openPrivacyICloudRow(app)
        XCTAssertTrue(row.label.contains("sign in to iCloud"), row.label)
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
        XCTAssertTrue(app.element("onboarding.welcomeBack").waitToExist(timeout: 10))
        XCTAssertTrue(app.element("onboarding.welcomeBack.looking").waitToExist(timeout: 5))
        XCTAssertTrue(app.element("onboarding.welcomeBack").label.contains("iCloud"))

        let signedOut = XCUIApplication.launchedForUITests(
            arguments: ["-uiOnline", "returning", "-uiSync", "signedOut"]
        )
        signedOut.createAccount()
        XCTAssertTrue(signedOut.element("onboarding.welcomeBack").waitToExist(timeout: 10))
        XCTAssertFalse(signedOut.element("onboarding.welcomeBack.looking").exists)
        XCTAssertTrue(signedOut.element("onboarding.welcomeBack.restoreLink").exists)
    }

    // MARK: - Helpers

    private func avatarValue(_ avatar: XCUIElement) -> String {
        avatar.value as? String ?? ""
    }

    private func openPrivacyICloudRow(_ app: XCUIApplication) -> XCUIElement {
        app.openSettingsRow("more.privacyRow")
        let row = app.element("privacy.icloudRow")
        XCTAssertTrue(row.waitToExist(timeout: 5), "no iCloud line in Where your data is")
        return row
    }
}
