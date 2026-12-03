//
//  VisitRememberUITests.swift
//  BelloHubUITests
//

import XCTest

/// Writing a visit down (10H to 10J) and what is worth remembering after it (10Q, 10R).
@MainActor
final class VisitRememberUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testReadingAboutAndMakingAFieldKeepWhatSheWrote() {
        let app = launchedOnForm()
        app.typeNotes("Pele calma")
        let about = app.element("visitForm.client")
        XCTAssertTrue(app.scrollUpUntilVisible(about))
        about.tap()
        XCTAssertTrue(app.element("aboutClient.sheet").waitToExist(timeout: 5))
        app.tapButton("aboutClient.close")

        app.scrollToAndTap("visitForm.newField")
        app.type("Tipo de extração", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.kind.text")
        app.tapButton("fieldEditor.saveButton")
        XCTAssertTrue(app.staticTexts["Tipo de extração"].firstMatch.waitToExist(timeout: 5), "the field is not there")
        let notes = app.descendants(matching: .any).matching(identifier: "treatmentFlow.form.field.notes").firstMatch
        XCTAssertTrue(app.scrollUntilExists(notes) || app.scrollUpUntilVisible(notes))
        XCTAssertTrue((notes.value as? String ?? "").contains("Pele calma"), "what she wrote is gone")
    }

    func testAfterSavingOneTapRemembersAndUndoTakesItOut() {
        let app = XCUIApplication.launchedForUITests(
            locale: "pt-BR", arguments: XCUIApplication.boardArguments("draft", ["-uiToastHold"])
        )
        app.scrollToAndTap(prefix: "home.records.")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 15))
        app.tapButton("treatmentFlow.form.saveButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToExist(timeout: 15))
        let chip = app.element(withPrefix: "rememberAlways.chip.")
        XCTAssertTrue(app.scrollUntilExists(chip), "nothing offered")
        app.bringIntoView(chip)
        XCTAssertFalse(chip.isSelected, "something came chosen")
        chip.tap()
        XCTAssertTrue(app.buttons["rememberAlways.undo"].waitToExist(timeout: 5), "not remembered")
        app.tapButton("rememberAlways.undo")
        XCTAssertTrue(app.element("rememberAlways.undo").waitToVanish(timeout: 5))
        XCTAssertFalse(chip.isSelected)
        app.tapButton("treatmentFlow.saved.doneButton")
        XCTAssertTrue(app.element("treatmentFlow.saved").waitToVanish(timeout: 10))
    }

    // MARK: - Helpers

    private func launchedOnForm() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR", arguments: XCUIApplication.boardArguments())
        XCTAssertTrue(app.element("home.next").waitToExist(timeout: 15))
        app.tapButton("home.next.open")
        app.tapButton("appointment.registerVisitButton")
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 15))
        return app
    }
}
