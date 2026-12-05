//
//  BoardsFormsUITests+Sending.swift
//  BelloHubUITests
//

import XCTest

/// The boards of sending a form, and of the plan that allows it.
extension BoardsFormsUITests {
    func testSendFromTheForm() {
        let app = launch()
        openForms(app)
        app.openBoardForm()
        app.tapButton("formPage.send")
        shot(app, "1R", "clientPicker.list")
        pick(app, "Marina Costa")
        shot(app, "1S", "formSend.chosenForm")
        app.createFormLink()
        shot(app, "1T", "formLink.status")
        app.tapButton("formSend.closeButton")
        _ = app.element("formLink.status").waitToVanish(timeout: 5)
        app.tapButton("formPage.send")
        pick(app, "Carla Souza")
        shot(app, "2F", "formLink.reusedNotice")
    }

    func testSendWithoutConnection() {
        for (code, failure) in [("1X", "offline"), ("1Y", "notPublished")] {
            let app = launch(["-uiFormFailure", failure])
            openForms(app)
            app.openBoardForm()
            app.tapButton("formPage.send")
            pick(app, "Marina Costa")
            app.tapButton("formSend.createLinkButton")
            shot(app, code, "formSend.error")
            app.terminate()
        }
    }

    func testSendFromTheRecord() {
        let app = launch()
        openClient(app, "Marina Costa")
        app.tapButton("clientRecord.menu")
        shot(app, "2A", "clientRecord.menu.sendForm")
        app.tapButton("clientRecord.menu.sendForm")
        shot(app, "2C", "formSend.choose")
        app.tapButton("formSend.createForm")
        app.tapButton("formsNew.blank")
        app.type("Preparo da pele", intoField: "formBuilder.titleField")
        app.addFormQuestion()
        app.dismissKeyboard()
        app.scrollToTop()
        shot(app, "2D", "formBuilder.returns")
        app.tapButton("formBuilder.save")
        _ = app.element("formBuilder.titleField").waitToVanish(timeout: 5)
        shot(app, "2E", "formSend.createLinkButton")
        app.tapButton("formSend.closeButton")
        app.showRecordSection(3)
        shot(app, "2B", "clientRecord.sections")
    }

    // MARK: - Pro

    func testWithoutPro() {
        let app = launch(plan: "none")
        openForms(app)
        shot(app, "12B", "forms.ended")
        app.tapButton("forms.createButton")
        shot(app, "12A", "paywall.closeButton")
        app.tapButton("paywall.closeButton")
        _ = app.buttons["paywall.closeButton"].waitToVanish(timeout: 5)
        app.openBoardForm()
        shot(app, "12C", "formPage.sendLocked")
        app.terminate()

        let record = launch(plan: "none")
        openClient(record, "Marina Costa")
        record.chooseRecordMenuItem("clientRecord.menu.sendForm", expecting: "formSend.choose")
        shot(record, "12D", "formSend.choose")
        record.button(withPrefix: "formSend.choice.B0A2D500").tap()
        shot(record, "12F", "plan.buyButton")
        record.tapButton("plan.buyButton")
        record.tapButton("plan.welcome.continueButton")
        _ = record.buttons["plan.buyButton"].waitToVanish(timeout: 10)
        shot(record, "12E", "formSend.createLinkButton")
    }

    // MARK: - Helpers

    func openLink(_ app: XCUIApplication, of name: String) {
        let row = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'formLinks.row.' AND label CONTAINS %@", name
        )).firstMatch
        // The line is lazy: an older link is built only when it comes near the screen.
        app.scrollUntilHittable(row)
        XCTAssertTrue(row.exists, "no link of \(name)")
        row.tap()
    }

    func pick(_ app: XCUIApplication, _ name: String) {
        let row = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'clientPicker.client.' AND label CONTAINS %@", name
        )).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "no \(name) to choose")
        row.tap()
    }
}
