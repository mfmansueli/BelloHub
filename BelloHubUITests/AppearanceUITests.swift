//
//  AppearanceUITests.swift
//  BelloHubUITests
//

import XCTest

/// More, Appearance (D174): the plain page and light or dark reach every screen at once and stay after a relaunch.
/// `-uiMarkMist` makes every mist that draws its clouds findable (`mistBackdrop.clouds`), so a test can see it go.
@MainActor
final class AppearanceUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// Plain and Dark chosen in Appearance: Home and a client's record lose the mist, More's row says what is chosen,
    /// and a relaunch keeps both.
    func testPlainAndDarkReachEveryScreenAndStay() {
        // `-uiHome` adds the sample clients and visits, so a client's record can be opened.
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiMarkMist"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "Home")
        XCTAssertTrue(app.element("mistBackdrop.clouds").waitToExist(timeout: 5), "Home starts on the mist")

        openAppearance(app)
        XCTAssertTrue(app.buttons["appearance.background.mist"].isSelected, "the mist is the default")
        XCTAssertTrue(app.buttons["appearance.lightDark.system"].isSelected, "Same as iPhone is the default")
        app.tapButton("appearance.background.plain")
        app.tapButton("appearance.lightDark.dark")
        XCTAssertTrue(app.buttons["appearance.background.plain"].isSelected)
        XCTAssertTrue(app.buttons["appearance.lightDark.dark"].isSelected)
        XCTAssertFalse(app.buttons["appearance.background.mist"].isSelected)

        app.goBack()
        let row = app.buttons["more.appearanceRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("Plain · Dark"), row.label)

        app.tab(0).tap()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        XCTAssertTrue(app.element("mistBackdrop.clouds").waitToVanish(timeout: 5), "Home is on the plain page")

        app.openClientsTab()
        XCTAssertTrue(app.waitForClientRow(timeout: 8), "a client row")
        app.clientRows.firstMatch.tap()
        XCTAssertTrue(app.element("clientProfile.name").waitToExist(timeout: 8), "the client's record")
        XCTAssertFalse(app.element("mistBackdrop.clouds").exists, "the record is on the plain page")
        app.terminate()

        let again = XCUIApplication.launchedForUITests(
            arguments: ["-uiKeepState", "-uiBiometrics", "cancelFirst", "-uiMarkMist"]
        )
        XCTAssertTrue(again.staticTexts["locked.title"].waitToExist(timeout: 5), "Locked")
        again.tapButton("locked.unlockButton")
        XCTAssertTrue(again.staticTexts["home.greeting"].waitToExist(timeout: 5), "Home after the relaunch")
        XCTAssertFalse(again.element("mistBackdrop.clouds").exists, "still the plain page")
        openAppearance(again)
        XCTAssertTrue(again.buttons["appearance.background.plain"].isSelected, "Plain stays")
        XCTAssertTrue(again.buttons["appearance.lightDark.dark"].isSelected, "Dark stays")
    }

    /// The launch arguments put Appearance in a known state, for the tests and screenshots that need one.
    func testLaunchArgumentsChooseTheStartingState() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiBackground", "plain", "-uiLightDark", "light", "-uiMarkMist"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8), "Home")
        XCTAssertFalse(app.element("mistBackdrop.clouds").exists, "Home starts on the plain page")
        openAppearance(app)
        XCTAssertTrue(app.buttons["appearance.background.plain"].isSelected)
        XCTAssertTrue(app.buttons["appearance.lightDark.light"].isSelected)

        // Back to the mist: it comes back at once.
        app.tapButton("appearance.background.mist")
        XCTAssertTrue(app.element("mistBackdrop.clouds").waitToExist(timeout: 5), "the mist is back")
    }

    // MARK: - Helpers

    private func openAppearance(_ app: XCUIApplication) {
        app.tab(4).tap()
        let row = app.buttons["more.appearanceRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no Appearance row")
        app.bringIntoView(row)
        app.tapButton("more.appearanceRow")
        XCTAssertTrue(app.buttons["appearance.background.plain"].waitToExist(timeout: 5), "Appearance opens")
    }
}
