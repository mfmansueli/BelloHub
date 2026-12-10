//
//  FormsSendUITests.swift
//  BelloHubUITests
//

import XCTest

/// Sending from Forms and consents (D220, F6-para): Send on a form's detail asks only "Who is it for?" in the client
/// list, and picking her makes the link and sends it at once (her chat, or the share sheet with no number). From the
/// record (F8a) the client is known: the forms she sent last come first, and "Or create one now" opens a template's
/// copy in place, which comes back chosen.
@MainActor
final class FormsSendUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testSendOnTheDetailAsksWhoAndSendsAtOnce() {
        let app = launchedOnForms()
        app.openBoardForm()
        app.tapButton("formPage.send")
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 10), "the client is not asked")
        XCTAssertTrue(app.element("formSend.who.note").exists, "it does not say her chat opens")
        app.tapButton("clientPicker.client.B0A2D500-0000-4000-8000-000000000001")
        app.expectFormLinkSent()
        XCTAssertFalse(app.element("formSend.client").exists, "no To row: she already said who")
    }

    func testFromTheRecordFormsSentLastComeFirstAndATemplateComesBackChosen() {
        let app = launchedOnForms()
        app.openClientsTab()
        let row = app.clientRows.matching(NSPredicate(format: "label CONTAINS 'Marina Costa'")).firstMatch
        XCTAssertTrue(app.scrollUntilExists(row), "no Marina Costa")
        app.scrollAboveBottomBar(row)
        row.tap()
        app.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        XCTAssertFalse(app.element("formSend.client").exists, "the record already said who: no To row (F8a)")
        app.openOtherFormChoices()
        XCTAssertTrue(app.element("formSend.recent").waitToExist(timeout: 10), "the forms sent last are not first")
        app.scrollUntilHittable(app.buttons["formSend.create.template"])
        XCTAssertTrue(app.buttons["formSend.create.template"].isHittable, "no From a template")
        app.tapButton("formSend.create.template")
        let template = app.button(withPrefix: "formTemplate.row.")
        XCTAssertTrue(template.waitToExist(timeout: 10), "no templates")
        XCTAssertFalse(app.buttons["formTemplate.blank"].exists, "Blank is offered again behind From a template")
        template.tap()
        app.tapButton("formTemplate.use")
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
}
