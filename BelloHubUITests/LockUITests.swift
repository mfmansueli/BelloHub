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

        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5))
        XCTAssertTrue(app.element("locked.error").waitToExist(timeout: 5))
        XCTAssertFalse(app.staticTexts["home.greeting"].exists)
        // ENTRY-06: one way to unlock; the system sheet offers the passcode itself.
        XCTAssertTrue(app.buttons["locked.unlockButton"].exists)
        XCTAssertFalse(app.buttons["locked.passcodeButton"].exists, "a second button doing the same thing")
    }

    func testCantOpenItSignsOutAndTheSameAccountGetsBackIn() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "fail"])
        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5))

        app.tapButton("locked.helpButton")
        XCTAssertTrue(app.buttons["locked.help.contactButton"].waitToExist(timeout: 5))
        app.tapButton("locked.help.signOutButton")
        XCTAssertTrue(app.buttons["signIn.appleButton"].waitToExist(timeout: 5))

        // The same phone account signs in again: her workspace is still there, behind her face (SEC-15: a sign-in is
        // not the owner, so with the face failing it stays on Locked).
        app.createAccount(phone: "+5511987654321")
        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 10))
        XCTAssertFalse(app.staticTexts["home.greeting"].exists)
    }

    /// ENTRY-08: when the vault does not open, the screen offers Try again and the support address; once the store
    /// opens the app goes on from where the launch stopped.
    func testStorageUnavailableTriesAgain() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiStorageUnavailable"])
        XCTAssertTrue(app.element("storage.unavailable").waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons["storage.supportButton"].exists, "no way to reach support")
        app.tapButton("storage.retryButton")
        XCTAssertTrue(app.waitUntilGone(app.element("storage.unavailable"), timeout: 8), "Try again did not open it")
    }

    func testLockNowFromMoreLocksTheApp() {
        // Face ID succeeds once (the cold-launch unlock) and is dismissed after that, so the lock stays visible.
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "successOnce"]
        )
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))

        app.tab(4).tap()
        app.tapButton("more.lockNowButton")

        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5))
    }

    /// WCAG 2.2.5 (accessibility-excellence.md section 2.5): the lock covers the open app, sheets included, instead of
    /// replacing it, so a sheet she was typing in is still there with its text after Face ID.
    func testTheLockKeepsAnOpenSheetAndWhatSheTyped() {
        // "Lock after: Immediately" through the defaults' argument domain, so leaving the app once locks it.
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiBiometrics", "cancelSecond", "-lock.graceSeconds", "<integer>0</integer>"
        ])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Marta Lima", intoField: "newClient.nameField")

        XCUIDevice.shared.press(.home)
        app.activate()

        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5), "leaving the app did not lock it")
        XCTAssertFalse(app.textFields["newClient.nameField"].exists, "the open sheet is reachable through the lock")
        app.tapButton("locked.unlockButton")

        let name = app.textFields["newClient.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5), "the lock closed the sheet")
        XCTAssertEqual(name.value as? String, "Marta Lima", "the lock lost what she typed")
        XCTAssertFalse(app.staticTexts["locked.title"].exists, "the Locked screen stayed over the app")
    }

    /// SEC-2: the lock stops the digest Home reads, and Home stays under the Locked window, so its own start does not
    /// run again; the unlock starts the digest again and the visits come back instead of the loading rows.
    func testUnlockingOverHomeBringsItsVisitsBack() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiBiometrics", "cancelSecond"
        ])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        XCTAssertTrue(app.elements(prefix: "home.visit.").firstMatch.waitToExist(timeout: 8), "no visit to start")

        app.tapButton("home.avatarButton")
        let lockNow = app.buttons["home.quickAccess.lockNow"]
        XCTAssertTrue(lockNow.waitToExist(timeout: 5), "quick access did not open")
        app.bringIntoView(lockNow)
        lockNow.tap()
        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5), "Lock now did not lock")
        app.tapButton("locked.unlockButton")

        XCTAssertTrue(app.waitUntilGone(app.staticTexts["locked.title"]), "the Locked screen stayed")
        XCTAssertTrue(
            app.elements(prefix: "home.visit.").firstMatch.waitToExist(timeout: 8),
            "Home stayed loading after the unlock"
        )
    }

    /// SEC-2 (docs/06 section 4.4): a lock she walks away from lets the open app go, so what its screens held leaves
    /// memory; Face ID then opens an app built again, without the sheet she left (the trade-off, by design).
    func testLeavingTheLockedScreenLetsTheOpenAppGo() {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiBiometrics", "cancelSecond", "-lock.graceSeconds", "<integer>0</integer>"
        ])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        app.type("Marta Lima", intoField: "newClient.nameField")

        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.staticTexts["locked.title"].waitToExist(timeout: 5), "leaving the app did not lock it")

        // Away again from the Locked screen: the Face ID on return succeeds by itself.
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.waitUntilGone(app.staticTexts["locked.title"], timeout: 8), "Face ID did not open the app")
        XCTAssertTrue(app.tab(1).waitToExist(timeout: 5), "the app did not open")
        XCTAssertFalse(app.textFields["newClient.nameField"].exists, "the app under the lock outlived the lock")
    }

    /// The owner sat on Account for seconds after confirming, with nothing moving: the app waited for its last call to
    /// the server. Welcome now comes at once although that call takes 3 s here (`-uiSlowAuth`), and the next sign-in
    /// waits for it to end, with its button working meanwhile, and opens the same workspace.
    func testSigningOutReturnsToTheWelcomeAtOnce() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiSlowAuth", "-uiDark"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))

        // Sign out lives in Account (7.1) since S10.
        app.tab(4).tap()
        app.tapButton("more.profileCard")
        app.bringIntoView(app.buttons["account.signOutButton"])
        app.tapButton("account.signOutButton")
        app.tapButton("account.signOutConfirmButton")

        XCTAssertTrue(app.buttons["signIn.appleButton"].waitToExist(timeout: 1.5), "sign-out waited for the server")
        keepScreenshot(app, named: "signOut-welcome-dark")

        app.tapButton("welcome.phoneButton")
        app.type("+5511987654321", intoField: "signIn.phoneField")
        app.tapButton("signIn.sendButton")
        keepScreenshot(app, named: "signIn-send-working-dark")
        let code = app.textFields["signIn.codeField"]
        XCTAssertTrue(code.waitToExist(timeout: 10), "the code step never came")
        code.tap()
        code.typeText("123456")
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "her workspace did not open")
    }
}
