//
//  FormTemplatesUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client forms settings (screen 6.14): switch a health question on, choose how often to ask again and save.
/// No consent texts live here (D55). More, which pushes this screen, belongs to another stage, so the test opens it
/// directly (`-uiRoute formTemplates`).
@MainActor
final class FormTemplatesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChangeTheQuestionsAndHowOftenToAskAgain() {
        let app = XCUIApplication.launchedOnFormTemplates()

        let save = app.buttons["formTemplates.saveButton"]
        XCTAssertTrue(save.waitToExist(timeout: 20))
        XCTAssertFalse(save.isEnabled, "nothing has changed yet")
        XCTAssertTrue(app.element("formTemplates.version").label.contains("1"))

        // An esthetician's form starts with her default questions; sun exposure starts off.
        let sun = app.switches["formTemplates.question.sunExposure"]
        XCTAssertTrue(sun.waitToExist(timeout: 15))
        XCTAssertEqual(sun.value as? String, "0")
        app.flipSwitch("formTemplates.question.sunExposure")
        XCTAssertEqual(sun.value as? String, "1")
        // How often is a native menu on one row (PICK-1, D108): choosing 6 months shows it as the row's value.
        let sixMonths = app.buttons.matching(NSPredicate(
            format: "identifier == 'formTemplates.monthsMenu' AND label CONTAINS '6 months'"
        )).firstMatch
        app.chooseMenuItem(
            "formTemplates.months.6", englishLabel: "6 months", from: "formTemplates.monthsMenu", opens: sixMonths
        )
        XCTAssertTrue(save.isEnabled)
        save.tap()

        // Saved: the questions changed, so this is the next version.
        let version = app.element("formTemplates.version")
        XCTAssertTrue(version.waitToExist(timeout: 15))
        XCTAssertTrue(version.label.contains("2"), version.label)
        XCTAssertFalse(save.isEnabled)

        // No consent text is offered anywhere on the screen (D55).
        let consentRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'formTemplates.consent.'"))
        XCTAssertEqual(consentRows.count, 0)
    }

    /// P0.1 (A19-detalhe): the health row opens its detail, whose Send opens the send sheet on the health form.
    func testTheHealthRowOpensItsDetailWithSend() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiInbox", "fixtures"]
        )
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        let row = app.buttons["forms.healthRow"]
        app.scrollUntilHittable(row)
        row.tap()
        XCTAssertTrue(app.buttons["healthFormDetail.questions"].waitToExist(timeout: 10), "no detail")
        app.tapButton("healthFormDetail.send")
        XCTAssertTrue(app.element("clientPicker.list").waitToExist(timeout: 10), "the send sheet did not ask who")
        app.tapButton("clientPicker.client.B0A2D500-0000-4000-8000-000000000001")
        app.expectFormLinkSent()
    }

    /// A19-detalhe: "See it as the client does" shows her health form's questions, and "Fill in here" asks who it is
    /// for, then opens client mode on the health form.
    func testTheHealthDetailPreviewsAndFillsInHere() {
        let app = XCUIApplication.launchedForUITests(
            arguments: ["-uiSeed", "onboarded", "-uiHome", "-uiFormBoards", "-uiInbox", "fixtures"]
        )
        app.openSettingsRow("more.formsRow")
        XCTAssertTrue(app.element("forms.scroll").waitToExist(timeout: 10), "Forms did not open")
        let row = app.buttons["forms.healthRow"]
        app.scrollUntilHittable(row)
        row.tap()
        let preview = app.buttons["healthFormDetail.seeAsClient"]
        XCTAssertTrue(preview.waitToExist(timeout: 10), "no See it as the client does")
        app.scrollUntilHittable(preview)
        preview.tap()
        XCTAssertTrue(app.element("formTest.strip").waitToExist(timeout: 10), "the preview did not open")
        app.tapButton("formTest.close")
        XCTAssertTrue(app.element("formTest.strip").waitToVanish(timeout: 10), "the preview did not close")
        app.tapButton("healthFormDetail.fillHere")
        XCTAssertTrue(app.element("clientMode.who.note").waitToExist(timeout: 10), "Fill in here did not ask who")
        // The first client of the list, as FormPageUITests picks for a form: the list puts the latest first.
        let client = app.button(withPrefix: "clientPicker.client.")
        XCTAssertTrue(client.waitToExist(timeout: 10), "no client to pick")
        client.tap()
        XCTAssertTrue(app.element("clientMode.header").waitToExist(timeout: 15), "client mode did not open")
    }
}
