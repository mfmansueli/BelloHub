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

    /// MR-A2 (D330): Account, Profession is the setup's checked list; a second profession saves on the tap and shows
    /// on the row.
    func testProfessionIsEditedWithTheCheckedList() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openSettingsRow("more.profileCard")
        let row = app.element("account.professionRow")
        XCTAssertTrue(row.waitToExist(timeout: 5))
        let before = row.label
        row.tap()
        XCTAssertFalse(app.buttons["profession.saveButton"].exists, "each tap saves")
        let nail = app.buttons["profession.choice.nail"]
        XCTAssertTrue(nail.waitToExist(timeout: 5) || app.buttons["profession.choice.lash"].exists)
        (nail.exists ? nail : app.buttons["profession.choice.lash"]).tap()
        app.goBack()
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(waitUntil { row.label != before }, "the row still shows the old professions")
    }
}
