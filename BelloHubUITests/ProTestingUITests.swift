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
        // A switch outside a list toggles only on the switch itself: the shared helper taps its edge if needed.
        app.setSwitch("plan.testing.proToggle", on: true)
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("more.formsRow")
        app.tapButton("forms.createButton")
        app.tapButton("formsNew.blank")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10))
        XCTAssertFalse(app.staticTexts["plan.headline"].exists, "the Pro sheet opened")
    }
}
