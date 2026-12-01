//
//  ProfessionEditUITests.swift
//  BelloHubUITests
//

import XCTest

/// Account, Profession (D115): the setup's profession cards, saved from the toolbar.
@MainActor
final class ProfessionEditUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// D115: Account, Profession opens the setup's cards; a second profession is saved and shown on the row.
    func testProfessionIsEditedWithTheSetupCards() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.accountRow")
        let row = app.element("account.professionRow")
        XCTAssertTrue(row.waitToExist(timeout: 5))
        let before = row.label
        row.tap()
        let save = app.buttons["profession.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 5))
        XCTAssertFalse(save.isEnabled, "nothing changed yet")
        let nail = app.buttons["profession.choice.nail"]
        let card = nail.exists ? nail : app.buttons["profession.choice.lash"]
        card.tap()
        XCTAssertTrue(save.isEnabled)
        save.tap()
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertNotEqual(row.label, before, "the row still shows the old professions")
    }
}
