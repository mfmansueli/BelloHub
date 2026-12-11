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
        // "Who is it for?" sends at once (D220): the sheet with the chosen form between (the old board 1S) is gone.
        pick(app, "Marina Costa")
        XCTAssertTrue(app.element("formLink.status").waitToExist(timeout: 15), "no link after choosing who")
        app.closeShareSheet()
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
        // The record's Send shows what she needs first (D250): "Other" opens the rest and the create doors.
        app.openOtherFormChoices()
        app.scrollUntilHittable(app.buttons["formSend.create.blank"])
        app.tapButton("formSend.create.blank")
        app.type("Preparo da pele", intoField: "formBuilder.titleField")
        app.addFormQuestion()
        app.dismissKeyboard()
        // Back up to the notice one short drag at a time: a drag past the top would close the builder's sheet.
        scrollUp(app, to: app.element("formBuilder.returns"))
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
        app.startBlankForm()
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
        record.openOtherFormChoices()
        let locked = record.button(withPrefix: "formSend.choice.B0A2D500")
        record.scrollUntilHittable(locked)
        locked.tap()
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

    /// Drags down until the element is on screen, and no further.
    func scrollUp(_ app: XCUIApplication, to element: XCUIElement, limit: Int = 8) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.35))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        var drags = 0
        while !(element.exists && !element.frame.isEmpty && element.isHittable), drags < limit {
            start.press(forDuration: 0.05, thenDragTo: end)
            drags += 1
        }
    }

    func pick(_ app: XCUIApplication, _ name: String) {
        let row = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'clientPicker.client.' AND label CONTAINS %@", name
        )).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 10), "no \(name) to choose")
        row.tap()
    }
}
