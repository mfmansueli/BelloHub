//
//  LockUITests.swift
//  BelloHubUITests
//

import XCTest

@MainActor
final class LockUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAFaceThatDoesNotMatchStaysLockedAndSaysSo() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "fail"])

        XCTAssertTrue(app.staticTexts["locked.title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.element("locked.error").waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["home.greeting"].exists)
        // ENTRY-06: one way to unlock; the system sheet offers the passcode itself.
        XCTAssertTrue(app.buttons["locked.unlockButton"].exists)
        XCTAssertFalse(app.buttons["locked.passcodeButton"].exists, "a second button doing the same thing")
    }

    func testCantOpenItSignsOutAndTheSameAccountGetsBackIn() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "fail"])
        XCTAssertTrue(app.staticTexts["locked.title"].waitForExistence(timeout: 5))

        app.tapButton("locked.helpButton")
        XCTAssertTrue(app.buttons["locked.help.contactButton"].waitForExistence(timeout: 5))
        app.tapButton("locked.help.signOutButton")
        XCTAssertTrue(app.buttons["signIn.appleButton"].waitForExistence(timeout: 5))

        // The same phone account signs in again: her workspace is still there (a sign-in opens it without Face ID).
        app.createAccount(phone: "+5511987654321")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 10))
    }

    /// ENTRY-08: when the vault does not open, the screen offers Try again and the support address; once the store
    /// opens the app goes on from where the launch stopped.
    func testStorageUnavailableTriesAgain() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiStorageUnavailable"])
        XCTAssertTrue(app.element("storage.unavailable").waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["storage.supportButton"].exists, "no way to reach support")
        app.tapButton("storage.retryButton")
        XCTAssertTrue(app.waitUntilGone(app.element("storage.unavailable"), timeout: 8), "Try again did not open it")
    }

    func testLockNowFromMoreLocksTheApp() {
        // Face ID succeeds once (the cold-launch unlock) and is dismissed after that, so the lock stays visible.
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "successOnce"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))

        app.tab(4).tap()
        app.tapButton("more.lockNowButton")

        XCTAssertTrue(app.staticTexts["locked.title"].waitForExistence(timeout: 5))
    }

    func testSigningOutReturnsToTheWelcome() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitForExistence(timeout: 5))

        // Sign out lives in Account (7.1) since S10.
        app.tab(4).tap()
        app.tapButton("more.accountRow")
        app.bringIntoView(app.buttons["account.signOutButton"])
        app.tapButton("account.signOutButton")
        app.tapButton("account.signOutConfirmButton")

        XCTAssertTrue(app.buttons["signIn.appleButton"].waitForExistence(timeout: 5))
    }
}
