//
//  FormsSendUITests.swift
//  BelloHubUITests
//

import XCTest

/// Sending from the Forms screen (D188, A2, A4): each form has Send on its own row, which asks who it is for and
/// opens the send sheet with that form chosen; in the send sheet the forms she sent last come first, and "Or create
/// one now" opens a template's copy in place, which comes back chosen.
@MainActor
final class FormsSendUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSendOnTheRowAsksWhoAndKeepsTheFormChosen() {
        let app = launchedOnForms()
        openSendFromRow(app)
        app.createFormLink()
    }

    func testFormsSentLastComeFirstAndATemplateComesBackChosen() {
        let app = launchedOnForms()
        openSendFromRow(app)
        // The chosen form's row opens the whole list.
        app.tapButton("formSend.chosenForm")
        XCTAssertTrue(app.element("formSend.recent").waitToExist(timeout: 10), "the forms sent last are not first")
        app.scrollUntilHittable(app.buttons["formSend.create.template"])
        XCTAssertTrue(app.buttons["formSend.create.template"].isHittable, "no From a template")
        app.tapButton("formSend.create.template")
        let template = app.button(withPrefix: "formsNew.template.")
        XCTAssertTrue(template.waitToExist(timeout: 10), "no templates")
        XCTAssertFalse(app.buttons["formsNew.blank"].exists, "Blank is offered again behind From a template")
        template.tap()
        XCTAssertTrue(app.element("formBuilder.titleField").waitToExist(timeout: 10), "no builder on the copy")
        app.tapButton("formBuilder.save")
        XCTAssertTrue(app.element("formBuilder.titleField").waitToVanish(timeout: 10), "the builder stayed")
        let made = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formSend.choice.' AND selected == true"
        )).firstMatch
        XCTAssertTrue(made.waitToExist(timeout: 10), "the new form does not come back chosen")
    }

    // MARK: - Helpers

    private func launchedOnForms() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(arguments: [
            "-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiPlan", "active", "-uiInbox", "fixtures"
        ])
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        return app
    }

    /// Send on the boards' skin form, then its first client: the sheet opens with that form chosen.
    private func openSendFromRow(_ app: XCUIApplication, file: StaticString = #filePath, line: UInt = #line) {
        let send = app.buttons["forms.send.\(XCUIApplication.boardFormID)"]
        app.scrollUntilHittable(send)
        XCTAssertTrue(send.isHittable, "no Send on the form's row", file: file, line: line)
        send.tap()
        XCTAssertTrue(
            app.element("clientPicker.list").waitToExist(timeout: 10), "the client is not asked", file: file, line: line
        )
        app.tapButton("clientPicker.client.B0A2D500-0000-4000-8000-000000000001", file: file, line: line)
        XCTAssertTrue(
            app.element("formSend.chosenForm").waitToExist(timeout: 10), "the form is not the one chosen",
            file: file, line: line
        )
    }
}
