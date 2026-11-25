//
//  OtherWorkspaceUITests.swift
//  BelloHubUITests
//

import XCTest

/// D-B: an Apple ID that does not own the workspace on this iPhone is stopped before anything of it shows, and can
/// erase it to start fresh.
@MainActor
final class OtherWorkspaceUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testASecondAppleIDIsStoppedAndCanEraseToStartFresh() {
        // The seeded workspace belongs to the phone account; the Apple stub is another professional.
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiBiometrics", "fail"])
        XCTAssertTrue(app.staticTexts["locked.title"].waitForExistence(timeout: 5))
        app.tapButton("locked.helpButton")
        app.tapButton("locked.help.signOutButton")
        app.createAccountWithApple()

        XCTAssertTrue(app.element("otherWorkspace.title").waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["home.greeting"].exists, "nothing of the other workspace opens")
        app.tapButton("otherWorkspace.eraseButton")
        app.tapButton("otherWorkspace.eraseConfirmButton")

        XCTAssertTrue(app.textFields["onboarding.about.nameField"].waitForExistence(timeout: 10))
    }
}
