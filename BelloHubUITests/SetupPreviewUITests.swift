//
//  SetupPreviewUITests.swift
//  BelloHubUITests
//

import XCTest

/// DEBUG's "Preview setup" at the end of Account: the whole setup from step 1 on an iPhone that is already set up, for
/// reviewing the flow on a real phone, and back with nothing of hers changed (the preview runs on a throwaway vault).
@MainActor
final class SetupPreviewUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testPreviewSetupWalksToReadyAndLeavesHerWorkspaceAsItWas() {
        let app = XCUIApplication.launchedOnHome()
        let greeting = app.staticTexts["home.greeting"].label
        app.tab(4).tap()
        let pageRow = app.buttons["more.bookingPageRow"]
        XCTAssertTrue(pageRow.waitToExist(timeout: 5))
        let pageBefore = pageRow.label

        app.tapButton("more.accountRow")
        let name = app.textFields["account.nameField"]
        XCTAssertTrue(name.waitToExist(timeout: 5))
        let preview = app.buttons["account.previewSetupButton"]
        XCTAssertTrue(app.scrollUntilExists(preview), "no Preview setup row")
        app.tapButton("account.previewSetupButton")

        let field = app.textFields["onboarding.about.nameField"]
        XCTAssertTrue(field.waitToExist(timeout: 5), "the setup did not open")
        // Empty: the name shows only its prompt, so Continue waits for one.
        XCTAssertFalse(app.buttons["onboarding.about.continueButton"].isEnabled, "the preview starts with empty fields")
        app.completeSetup(name: "Preview Person")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5), "no Ready")
        app.tapButton("onboarding.ready.continueButton")

        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToVanish(timeout: 5), "Ready did not close")
        XCTAssertTrue(preview.waitToExist(timeout: 5), "not back on Account")
        XCTAssertEqual(name.value as? String, "Maria Silva", "her name changed")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(pageRow.waitToExist(timeout: 5))
        XCTAssertTrue(XCUIElement.poll(timeout: 3) { pageRow.label == pageBefore }, "booking page: \(pageRow.label)")
        app.tab(0).tap()
        XCTAssertEqual(app.staticTexts["home.greeting"].label, greeting, "Home changed")
    }
}
