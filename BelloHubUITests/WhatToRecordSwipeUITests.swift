//
//  WhatToRecordSwipeUITests.swift
//  BelloHubUITests
//

import XCTest

/// D363 on More › What to record (FD-81): the client's built-in rows offer Edit on the trailing swipe and nothing to
/// delete; a visit's built-in row switches off from the leading swipe; her own field has Edit and Delete trailing, and
/// Delete asks first.
@MainActor
final class WhatToRecordSwipeUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testEveryRowAnswersToTheSwipe() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        openWhatToRecord(app)

        // About the client: allergies open their sheet from the trailing Edit; nothing deletes an app's own row.
        let allergy = app.element("recordTemplate.field.allergy")
        XCTAssertTrue(app.scrollUntilExists(allergy), "no allergies row")
        allergy.swipeLeft()
        let edit = app.buttons["recordTemplate.editAction.allergy"]
        XCTAssertTrue(edit.waitToExist(timeout: 5), "no Edit on the allergies swipe")
        XCTAssertFalse(app.buttons["recordTemplate.deleteAction.allergy"].exists, "the app's row offered Delete")
        edit.tap()
        let cancel = app.buttons["fieldEditor.cancelButton"]
        XCTAssertTrue(cancel.waitToExist(timeout: 5), "Edit did not open the allergies sheet")
        cancel.tap()
        XCTAssertTrue(cancel.waitToVanish(timeout: 5), "the sheet stayed")

        // After the visit: the reaction switches off from the leading swipe and back on from Off.
        app.chooseSegment("recordTemplate.tabs", index: 1)
        let reaction = app.element("recordTemplate.field.reaction")
        XCTAssertTrue(app.scrollUntilExists(reaction), "no reaction row")
        app.bringIntoView(reaction)
        reaction.swipeRight()
        let switchOff = app.buttons["recordTemplate.switchAction.reaction"]
        XCTAssertTrue(switchOff.waitToExist(timeout: 5), "no Switch off on the leading swipe")
        let offLabel = switchOff.label
        switchOff.tap()
        XCTAssertTrue(app.scrollUntilExists(reaction), "the reaction left What to record")
        app.bringIntoView(reaction)
        reaction.swipeRight()
        let switchOn = app.buttons["recordTemplate.switchAction.reaction"]
        XCTAssertTrue(switchOn.waitToExist(timeout: 5), "no Switch on in Off")
        XCTAssertNotEqual(switchOn.label, offLabel, "the reaction did not switch off")
        switchOn.tap()

        // Her own field (About the client, as Add makes it there with no more choices): Edit and Delete on the
        // trailing swipe; Delete asks first.
        // The tabs sit at the top of the list, above the Off section the reaction was swiped in.
        XCTAssertTrue(app.scrollUpUntilVisible(app.element("recordTemplate.tabs")), "the tabs are out of reach")
        app.chooseSegment("recordTemplate.tabs", index: 0)
        app.tapButton("recordTemplate.addButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.saveButton")
        let mood = app.button(prefix: "recordTemplate.field.custom-", containing: "Mood")
        XCTAssertTrue(app.scrollUntilExists(mood), "her field is not listed")
        app.bringIntoView(mood)
        mood.swipeLeft()
        XCTAssertTrue(
            app.button(withPrefix: "recordTemplate.editAction.custom-").waitToExist(timeout: 5), "no Edit on her field"
        )
        let delete = app.button(withPrefix: "recordTemplate.deleteAction.custom-")
        XCTAssertTrue(delete.waitToExist(timeout: 5), "no Delete on her field")
        delete.tap()
        XCTAssertTrue(app.buttons["recordTemplate.deleteConfirmButton"].waitToExist(timeout: 5), "Delete did not ask")
        app.cancelDeletion(confirm: "recordTemplate.deleteConfirmButton")
        XCTAssertTrue(mood.waitToExist(timeout: 3), "Cancel took her field away")
    }

    // MARK: - Helpers

    private func openWhatToRecord(_ app: XCUIApplication) {
        XCTAssertTrue(app.tab(4).waitToExist(timeout: 20), "no More tab")
        app.tab(4).tap()
        let row = app.buttons["more.recordFieldsRow"]
        XCTAssertTrue(app.scrollUntilExists(row), "no What to record row")
        row.tap()
        XCTAssertTrue(app.element("recordTemplate.tabs").waitToExist(timeout: 10), "What to record did not open")
    }
}
