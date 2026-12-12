//
//  SocialHandleUITests.swift
//  BelloHubUITests
//

import XCTest

/// Her @ on social media in Account (D143o). Where it shows, the post editor, is in `PhotoPostUITests`.
@MainActor
final class SocialHandleUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheHandleIsKeptWithOneAtAndNoSpaces() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 8))
        app.tab(4).tap()
        app.tapButton("more.profileCard")
        let field = app.textFields["account.socialHandleField"]
        app.type("studio marina", intoField: "account.socialHandleField")
        app.tapButton("account.saveButton")
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { field.value as? String == "@studiomarina" })
        XCTAssertFalse(app.buttons["account.saveButton"].isEnabled, "saved")
        app.goBack()
        app.tapButton("more.profileCard")
        XCTAssertTrue(field.waitToExist(timeout: 5))
        XCTAssertEqual(field.value as? String, "@studiomarina")
    }
}
