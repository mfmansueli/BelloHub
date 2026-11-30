//
//  ProTestingUITests.swift
//  BelloHubUITests
//

import XCTest

/// The owner enables development access on Plan and then uses the same Forms library as a paying professional.
@MainActor
final class ProTestingUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testDevelopmentAccessUnlocksTheFormBuilderWithoutPurchasing() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiPlan", "none", "-uiShowsTestReset"]
        )
        app.openSettingsRow("more.planRow")
        let toggle = app.switches["plan.testing.proToggle"]
        app.bringIntoView(toggle)
        XCTAssertTrue(toggle.waitToExist(timeout: 5))
        toggle.tap()
        XCTAssertEqual(toggle.value as? String, "1")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.formsRow")
        app.tapButton("forms.createButton")
        app.tapButton("formsNew.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10))
        XCTAssertFalse(app.buttons["formsPro.seePlans"].exists)
    }
}
