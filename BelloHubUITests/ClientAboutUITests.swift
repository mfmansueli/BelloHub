//
//  ClientAboutUITests.swift
//  BelloHubUITests
//

import XCTest

/// About, inside the client's record (14C to 14M): a field made there is filled at once, and the note's lines are
/// corrected or taken out with Undo.
@MainActor
final class ClientAboutUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAFieldMadeInTheRecordIsThereToFillAndKeepsTheAnswer() {
        let app = XCUIApplication.launchedOnBoardClient()
        app.showRecordSection(2)
        app.scrollToAndTap("clientRecord.about.add")
        app.tapButton("clientRecord.remember.newField")
        app.type("Durante o atendimento", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.saveButton")

        let row = app.button(prefix: "clientProfile.knowledge.field.", containing: "Durante o atendimento")
        XCTAssertTrue(app.scrollUntilExists(row), "the new field is not in About")
        app.bringIntoView(row)
        row.tap()
        let field = app.descendants(matching: .any).matching(
            NSPredicate(format: "identifier BEGINSWITH 'clientRecord.fillField.' AND elementType IN %@", [
                XCUIElement.ElementType.textView.rawValue, XCUIElement.ElementType.textField.rawValue
            ])
        ).firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 5), "nothing to type in")
        // The sheet is still taking its height when the field appears, so a first tap can be lost.
        app.typeIntoField("Prefere silêncio", identifier: field.identifier)
        app.tapButton("clientRecord.fillField.saveButton")
        XCTAssertTrue(
            app.element("clientRecord.fillField.saveButton").waitToVanish(timeout: 5), "the sheet did not close"
        )
        XCTAssertTrue(app.button(
            prefix: "clientProfile.knowledge.field.", containing: "Prefere silêncio"
        ).waitToExist(timeout: 5), "About does not show the answer")
    }

    func testALineOfTheNoteIsTakenOutAndComesBackWithUndo() {
        let app = XCUIApplication.launchedOnBoardClient(words: "line", arguments: ["-uiToastHold"])
        app.showRecordSection(2)
        let note = app.buttons["clientProfile.knowledge.note"]
        XCTAssertTrue(app.scrollUntilExists(note))
        XCTAssertTrue(note.label.contains("Leve ardência"), note.label)
        app.bringIntoView(note)
        note.tap()
        XCTAssertTrue(app.element("clientNote.sheet").waitToExist(timeout: 5))
        let remove = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'clientNote.remove.' AND label CONTAINS 'Leve ardência'"
        )).firstMatch
        XCTAssertTrue(remove.waitToExist(timeout: 5), "no line to take out")
        remove.tap()
        XCTAssertTrue(remove.waitToVanish(timeout: 5), "the line is still there")
        app.tapButton("toast.action")
        XCTAssertTrue(remove.waitToExist(timeout: 5), "Undo did not bring it back")
        app.tapButton("clientNote.cancelButton")
        XCTAssertTrue(note.waitToExist(timeout: 5))
        XCTAssertTrue(note.label.contains("Leve ardência"), note.label)
    }
}
