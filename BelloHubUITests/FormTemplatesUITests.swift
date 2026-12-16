//
//  FormTemplatesUITests.swift
//  BelloHubUITests
//

import XCTest

/// The client forms settings (screen 6.14): switch a health question on, choose how often to ask again and save;
/// D364: her question moves among the app's, the app's switches off from the swipe, and hers deletes. No consent
/// texts live here (D55). More, which pushes this screen, belongs to another stage, so the test opens it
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
        XCTAssertTrue(app.element("formTemplates.section.questions").waitToExist(timeout: 15), "no questions")

        // An esthetician's form starts with her default questions; sun exposure starts off, under Switched off.
        let sun = app.switches["formTemplates.question.sunExposure"]
        XCTAssertTrue(app.scrollUntilExists(sun), "no sun exposure")
        XCTAssertEqual(sun.value as? String, "0")
        app.flipSwitch("formTemplates.question.sunExposure")
        XCTAssertEqual(sun.value as? String, "1")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["formTemplates.monthsMenu"]), "no months menu")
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
        XCTAssertTrue(app.scrollUntilExists(version), "no version line")
        XCTAssertTrue(version.label.contains("2"), version.label)
        XCTAssertFalse(save.isEnabled)

        // No consent text is offered anywhere on the screen (D55).
        let consentRows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'formTemplates.consent.'"))
        XCTAssertEqual(consentRows.count, 0)
    }

    /// D364: her question comes last, Move to top puts it above the app's, the app's question switches off from the
    /// leading swipe, and hers has Edit and Delete on the trailing one. Delete asks first (D363), and Save makes the
    /// next version.
    func testHerQuestionMovesAmongTheAppsAndDeletes() {
        let app = XCUIApplication.launchedOnFormTemplates()
        XCTAssertTrue(app.element("formTemplates.section.questions").waitToExist(timeout: 20), "no questions")

        let add = app.buttons["formTemplates.own.addButton"]
        XCTAssertTrue(app.scrollUntilExists(add), "no Add a question")
        app.bringIntoView(add)
        add.tap()
        app.type("Have you had keloids?", intoField: "formTemplates.own.text")
        app.tapButton("formTemplates.own.save")
        let mine = app.buttons["formTemplates.own.question.1"]
        XCTAssertTrue(mine.waitToExist(timeout: 5), "her question is not listed")

        app.bringIntoView(mine)
        mine.press(forDuration: 1)
        // The system menu drops the item's identifier: found by it or by its English words.
        let toTop = app.menuItem("reorder.moveToTop", englishLabel: "Move to top")
        XCTAssertTrue(toTop.waitToExist(timeout: 5), "no Move to top in the long press")
        toTop.tap()
        XCTAssertTrue(app.scrollUpUntilVisible(app.element("formTemplates.section.questions")), "the top is gone")
        let allergies = app.switches["formTemplates.question.allergies"]
        XCTAssertTrue(mine.waitToExist(timeout: 5) && allergies.waitToExist(timeout: 5), "the rows are gone")
        XCTAssertLessThan(mine.frame.minY, allergies.frame.minY, "Move to top did not put her question first")

        // The app's question moves too (D364 item 3): Move down from its long press, pressed on its words.
        let medication = app.switches["formTemplates.question.medication"]
        let pregnancy = app.switches["formTemplates.question.pregnancy"]
        XCTAssertTrue(medication.waitToExist(timeout: 5) && pregnancy.waitToExist(timeout: 5), "no app questions")
        XCTAssertLessThan(medication.frame.minY, pregnancy.frame.minY)
        medication.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.5)).press(forDuration: 1)
        let down = app.menuItem("reorder.moveDown", englishLabel: "Move down")
        XCTAssertTrue(down.waitToExist(timeout: 5), "no Move down on the app's question")
        down.tap()
        XCTAssertTrue(medication.waitToExist(timeout: 5), "the app's question is gone")
        XCTAssertGreaterThan(medication.frame.minY, pregnancy.frame.minY, "Move down did not move the app's question")
        XCTAssertEqual(medication.value as? String, "1", "the long press flipped the switch")

        allergies.swipeRight()
        app.tapButton("formTemplates.switchAction.allergies")
        XCTAssertTrue(app.scrollUntilExists(app.element("formTemplates.section.off")), "allergies did not switch off")

        // Her question is first now: the header above it brings it clear of the top bar.
        XCTAssertTrue(app.scrollUpUntilVisible(app.element("formTemplates.section.questions")), "the top is gone")
        mine.swipeLeft()
        XCTAssertTrue(app.buttons["formTemplates.own.editAction.1"].waitToExist(timeout: 5), "no Edit on hers")
        app.tapButton("formTemplates.own.deleteAction.1")
        // The popover draws the confirming button twice in its tree (as BookingSetupUITests finds Delete).
        let confirm = app.buttons["formTemplates.own.deleteConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "Delete did not ask (D363)")
        confirm.tap()
        XCTAssertTrue(mine.waitToVanish(timeout: 5), "Delete left her question")

        let save = app.buttons["formTemplates.saveButton"]
        XCTAssertTrue(save.isEnabled, "switching allergies off is a change")
        save.tap()
        let version = app.element("formTemplates.version")
        XCTAssertTrue(app.scrollUntilExists(version), "no version line")
        XCTAssertTrue(version.label.contains("2"), version.label)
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
