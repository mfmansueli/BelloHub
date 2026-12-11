//
//  ClientKitUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client kit where it is used today (D126): the client in the bar of Record a visit (D172) opens the
/// client's record over the flow and closes back to the draft, and renaming one of her saved answers shows the
/// change before → after and saves it only on confirm.
@MainActor
final class ClientKitUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheVisitHeaderOpensTheClientRecordAndComesBack() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let header = app.buttons["visitForm.navClient"]
        XCTAssertTrue(header.waitToExist(timeout: 10), "no client in the bar")
        header.tap()

        XCTAssertTrue(app.element("aboutClient.sheet").waitToExist(timeout: 10), "About did not open")
        app.tapButton("aboutClient.openRecord")
        XCTAssertTrue(app.element("clientProfile.overview").waitToExist(timeout: 10), "the record did not open")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        app.tapButton("aboutClient.close")
        XCTAssertTrue(header.waitToExist(timeout: 5), "the flow is not back")
        XCTAssertTrue(app.element("treatmentFlow.form").exists, "the draft left")
    }

    func testRenamingASavedAnswerShowsBeforeAndAfter() {
        let app = XCUIApplication.launchedOnHome()
        // D292: a list lives in its thing's sheet of What to record; the rename sheet is the same.
        app.openSettingsRow("more.recordFieldsRow")
        let allergies = app.buttons["recordTemplate.field.allergy"]
        XCTAssertTrue(app.scrollUntilExists(allergies), "no Allergies in What to record")
        allergies.tap()
        app.scrollToAndTap("fieldEditor.suggestions.addButton")
        let alert = app.alerts.firstMatch
        XCTAssertTrue(alert.waitToExist(timeout: 5), "no New option question")
        // The question's field is not reachable by type in a SwiftUI alert: a tap where it sits gives it the keyboard.
        alert.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.43)).tap()
        app.typeText("Kit Word UI")
        alert.buttons.element(boundBy: 1).tap()
        let option = app.buttons["fieldEditor.suggestion.Kit Word UI"]
        XCTAssertTrue(option.waitToExist(timeout: 5), "the new word is not on the list")
        option.tap()

        // Nothing to confirm until the name changes; then the block shows the old and the new name.
        let save = app.buttons["personalization.renameSaveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 5), "no rename sheet")
        XCTAssertFalse(save.isEnabled, "Save before any change")
        XCTAssertFalse(app.element("beforeAfter").exists)
        app.replaceText(inField: "personalization.renameField", with: "Kit Word Renamed UI")
        let block = app.element("beforeAfter")
        XCTAssertTrue(block.waitToExist(timeout: 5), "no before → after")
        XCTAssertTrue(block.label.contains("Kit Word UI") && block.label.contains("Kit Word Renamed UI"), block.label)
        save.tap()

        XCTAssertTrue(save.waitToVanish(timeout: 5), "the sheet stayed")
        XCTAssertTrue(app.buttons["fieldEditor.suggestion.Kit Word Renamed UI"].waitToExist(timeout: 5))
        XCTAssertFalse(option.exists, "the old name is still listed")
    }
}
