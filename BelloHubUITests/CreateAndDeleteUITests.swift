//
//  CreateAndDeleteUITests.swift
//  BelloHubUITests
//

import XCTest

/// Owner, 2026-11-28 (D108): whatever she can create from a pushed choice list ("New …") she can also delete from
/// it, with the same question as its management screen, and once deleted it is gone everywhere it was offered. Each
/// test creates one kind of item from the list, deletes it from the same list by its swipe, and checks the form and the
/// item's management screen. Some run in dark mode, where the tab tint once turned the Delete swipe white on white.
/// With `TEST_RUNNER_SCREENSHOT_DIR` set, the open swipes are saved as PNGs for review.
@MainActor
final class CreateAndDeleteUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    /// In Brazilian Portuguese and dark mode: the words of the swipe and the dialog are read in the screenshot.
    func testAServiceCategoryIsCreatedAndDeletedFromItsList() {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR", arguments: ["-uiSeed", "onboarded", "-uiDark"])
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        glow.tap()

        // New category, from the list the Category row pushes: it comes back chosen and is saved with the service.
        let categoryRow = app.buttons["serviceEditor.categoryRow"]
        XCTAssertTrue(categoryRow.waitToExist(timeout: 5))
        app.scrollUntilVisible(categoryRow)
        categoryRow.tap()
        app.tapButton("serviceEditor.category.newButton")
        typeInAlert("Lash Lift UI", field: "serviceEditor.category.nameField")
        app.tapButton("serviceEditor.category.addButton")
        XCTAssertTrue(categoryRow.waitToExist(timeout: 5))
        XCTAssertTrue(categoryRow.label.contains("Lash Lift UI"), categoryRow.label)
        app.tapButton("serviceEditor.saveButton")

        // Deleted from the same list: asked first, then gone from the list and from the form's choice.
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        glow.tap()
        XCTAssertTrue(categoryRow.waitToExist(timeout: 5))
        app.scrollUntilVisible(categoryRow)
        XCTAssertTrue(categoryRow.label.contains("Lash Lift UI"), "saved with the service: \(categoryRow.label)")
        categoryRow.tap()
        let row = app.button(prefix: "serviceEditor.category.", containing: "Lash Lift UI")
        swipeDelete(row, prefix: "serviceEditor.category.", in: app, screenshot: "category-swipe-dark")
        // The dialog's button is reported twice (the button and its label); either is the same tap.
        let confirm = app.buttons["serviceEditor.category.deleteConfirmButton"].firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5))
        save(app, "category-confirm-dark")
        confirm.tap()
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the category left the list")
        app.goBack()
        XCTAssertTrue(categoryRow.waitToExist(timeout: 5))
        XCTAssertFalse(categoryRow.label.contains("Lash Lift UI"), categoryRow.label)
        app.tapButton("serviceEditor.cancelButton")
        dismissDiscardIfAsked(app)

        // Gone everywhere: the Categories screen of Services no longer has it.
        let categoriesLink = app.buttons["services.categoriesLink"]
        XCTAssertTrue(app.scrollUntilVisible(categoriesLink))
        categoriesLink.tap()
        XCTAssertTrue(app.element("serviceCategories.list").waitToExist(timeout: 5)
            || app.element("serviceCategories.empty").waitToExist(timeout: 5))
        XCTAssertFalse(app.button(prefix: "serviceCategories.", containing: "Lash Lift UI").exists)
    }

    func testAServiceIsCreatedAndDeletedFromNewAppointment() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiHome"])
        openNewAppointment(app)

        // New service, from the list the Service row pushes: saved to her catalog and chosen.
        let serviceRow = app.buttons["newAppointment.serviceRow"]
        XCTAssertTrue(serviceRow.waitToExist(timeout: 5))
        app.scrollUntilVisible(serviceRow)
        serviceRow.tap()
        app.tapButton("newAppointment.service.newButton")
        app.type("Brow Tint UI", intoField: "serviceEditor.nameField")
        app.tapButton("serviceEditor.saveButton")
        XCTAssertTrue(serviceRow.waitToExist(timeout: 10))
        XCTAssertTrue(serviceRow.label.contains("Brow Tint UI"), serviceRow.label)

        // Deleted from the same list, with the Services question; the form's choice drops it.
        app.scrollUntilVisible(serviceRow)
        serviceRow.tap()
        let row = app.button(prefix: "newAppointment.service.", containing: "Brow Tint UI")
        swipeDelete(row, prefix: "newAppointment.service.", in: app, screenshot: "service-swipe")
        app.tapButton("newAppointment.service.deleteConfirmButton")
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the service left the list")
        app.goBack()
        XCTAssertTrue(serviceRow.waitToExist(timeout: 5))
        XCTAssertFalse(serviceRow.label.contains("Brow Tint UI"), serviceRow.label)

        // Gone everywhere: Services no longer lists it.
        app.tapButton("newAppointment.cancelButton")
        dismissDiscardIfAsked(app)
        app.openBusinessScreen(row: "more.servicesRow")
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Glow Facial").waitToExist(timeout: 5))
        XCTAssertFalse(app.button(prefix: "services.row.", containing: "Brow Tint UI").exists)
    }

    func testATagIsCreatedAndDeletedFromTheClientForm() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDark"])
        app.openClientsTab()
        app.tapButton("clients.addButton")
        let tagsRow = app.buttons["newClient.tagsRow"]
        XCTAssertTrue(tagsRow.waitToExist(timeout: 5))
        // Clear of the Save bar that floats over the form: a tap under it would press Save.
        app.bringIntoView(tagsRow, clearOf: app.buttons["newClient.saveButton"])
        tagsRow.tap()

        // New tag, from the list: saved to her tags and ticked.
        app.tapButton("newClient.tag.newButton")
        typeInAlert("Fringe UI", field: "newClient.tag.nameField")
        app.tapButton("newClient.tag.addButton")
        let row = app.button(prefix: "newClient.tag.", containing: "Fringe UI")
        XCTAssertTrue(row.waitToExist(timeout: 5), "the new tag is on the list")
        XCTAssertTrue(row.isSelected, "and ticked")

        // Deleted from the same list with the Tags question; it leaves the list and the choice.
        swipeDelete(row, prefix: "newClient.tag.", in: app, screenshot: "tag-swipe-dark")
        app.tapButton("tags.deleteConfirmButton")
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the tag left the list")
        app.tapButton("newClient.tag.doneButton")
        XCTAssertTrue(tagsRow.waitToExist(timeout: 5))
        XCTAssertFalse(tagsRow.label.contains("Fringe UI"), tagsRow.label)
        app.tapButton("newClient.cancelButton")
        dismissDiscardIfAsked(app)

        // Gone everywhere: the Tags screen no longer has it.
        app.tab(4).tap()
        let tagsLink = app.buttons["more.tagsRow"]
        XCTAssertTrue(app.scrollUntilVisible(tagsLink))
        tagsLink.tap()
        XCTAssertTrue(app.navigationBars.firstMatch.waitToExist(timeout: 5))
        XCTAssertFalse(app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH 'tags.' AND label CONTAINS 'Fringe UI'"
        )).firstMatch.exists)
    }

    func testAProductIsCreatedAndDeletedFromTheVisitForm() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        let productsRow = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'treatmentFlow.form.field.' AND identifier ENDSWITH '.products'"
        )).firstMatch
        XCTAssertTrue(productsRow.waitToExist(timeout: 10), "no products row")
        app.scrollAboveBottomBar(productsRow)
        let prefix = productsRow.identifier + ".product."
        productsRow.tap()

        // New product, from the list: saved to her products and ticked.
        app.tapButton(prefix + "newButton")
        app.type("Peptide Serum UI", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let row = app.button(prefix: prefix, containing: "Peptide Serum UI")
        search("Peptide Serum UI", in: app)
        XCTAssertTrue(row.waitToExist(timeout: 5), "the new product is on the list")

        // Cancel keeps it: the row is still there and still counted (a swipe Delete with the destructive role took the
        // row out before the answer, and the list's next update stopped the app).
        swipeDelete(row, prefix: prefix, in: app, screenshot: "product-swipe")
        cancelDeletion(in: app)
        XCTAssertTrue(row.waitToExist(timeout: 3), "Cancel kept the product on the list")

        // Deleted from the same list with the Products question.
        swipeDelete(row, prefix: prefix, in: app, screenshot: "product-swipe-again")
        app.tapButton("products.deleteConfirmButton")
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the product left the list")
        endSearch(in: app)
        app.tapButton(prefix + "doneButton")
        XCTAssertTrue(productsRow.waitToExist(timeout: 5))
        XCTAssertFalse(productsRow.label.contains("Peptide Serum UI"), productsRow.label)

        // Gone everywhere: open again, the list no longer offers it.
        productsRow.tap()
        XCTAssertTrue(app.buttons[prefix + "newButton"].waitToExist(timeout: 5))
        search("Peptide Serum UI", in: app)
        XCTAssertFalse(app.button(prefix: prefix, containing: "Peptide Serum UI").waitToExist(timeout: 2))
    }

    func testASavedFieldAnswerIsCreatedAndDeletedFromTheVisitForm() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        // Skin condition has twelve quick answers: past six they are a row that pushes the list.
        let answersRow = app.buttons["treatmentFlow.form.field.esthetician.skinCondition.options"]
        XCTAssertTrue(answersRow.waitToExist(timeout: 10), "no Skin condition answers row")
        app.scrollAboveBottomBar(answersRow)
        let prefix = "treatmentFlow.form.field.esthetician.skinCondition.option."
        answersRow.tap()

        // New answer, saved to reuse (the sheet's default): on the list and ticked.
        app.tapButton(prefix + "newButton")
        app.type("Glass Skin UI", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let row = app.button(prefix: prefix, containing: "Glass Skin UI")
        search("Glass Skin UI", in: app)
        XCTAssertTrue(row.waitToExist(timeout: 5), "the new answer is on the list")

        // Deleted from the same list with the question of the place that keeps it.
        swipeDelete(row, prefix: prefix, in: app, screenshot: "field-answer-swipe")
        let confirmIDs = ["recordTemplate.optionDeleteConfirmButton", "personalization.deleteConfirmButton"]
        let confirm = app.buttons.matching(NSPredicate(format: "identifier IN %@", confirmIDs)).firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "no delete question")
        confirm.tap()
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the answer left the list")
        endSearch(in: app)
        app.tapButton(prefix + "doneButton")
        XCTAssertTrue(answersRow.waitToExist(timeout: 5))
        XCTAssertFalse(answersRow.label.contains("Glass Skin UI"), answersRow.label)

        // Gone everywhere: open again, the list no longer offers it.
        answersRow.tap()
        XCTAssertTrue(app.buttons[prefix + "newButton"].waitToExist(timeout: 5))
        search("Glass Skin UI", in: app)
        XCTAssertFalse(app.button(prefix: prefix, containing: "Glass Skin UI").waitToExist(timeout: 2))
    }

    func testAQuickReplyIsCreatedAndDeletedFromTheMessageSheet() {
        let app = XCUIApplication.launchedOnHome()
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        app.scrollToAndTap(prefix: "home.today.reminders")
        XCTAssertTrue(app.elements(prefix: "followUps.reason.reminder:").firstMatch.waitToExist(timeout: 5))
        app.scrollToAndTap(prefix: "followUps.action.reminder:")
        XCTAssertTrue(app.element("messageClient.form").waitToExist(timeout: 5))
        let replyRow = app.buttons["messageClient.replyRow"]
        XCTAssertTrue(app.scrollUntilVisible(replyRow), "no Quick reply row")
        replyRow.tap()

        // New reply, from the list: saved to her quick replies.
        app.tapButton("messageClient.reply.newButton")
        app.type("Thanks UI", intoField: "quickReplyEditor.nameField")
        let message = app.textViews["quickReplyEditor.messageField"].exists
            ? app.textViews["quickReplyEditor.messageField"] : app.textFields["quickReplyEditor.messageField"]
        XCTAssertTrue(message.waitToExist(timeout: 5))
        message.tap()
        message.typeText("See you soon!")
        app.tapButton("quickReplyEditor.saveButton")
        let close = app.buttons["quickReplyEditor.closeButton"]
        if close.waitToExist(timeout: 2) { close.tap() }
        if replyRow.waitToExist(timeout: 3) { replyRow.tap() }
        let row = app.button(prefix: "messageClient.reply.", containing: "Thanks UI")
        XCTAssertTrue(row.waitToExist(timeout: 5), "the new reply is on the list")

        // Deleted from the same list with the Quick replies question; the sheet's choice drops it.
        swipeDelete(row, prefix: "messageClient.reply.", in: app, screenshot: "reply-swipe")
        app.tapButton("quickReplyEditor.deleteConfirmButton")
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the reply left the list")
        app.goBack()
        XCTAssertTrue(replyRow.waitToExist(timeout: 5))
        XCTAssertFalse(replyRow.label.contains("Thanks UI"), replyRow.label)
        app.tapButton("messageClient.closeButton")

        // Gone everywhere: Quick replies no longer has it.
        app.tab(4).tap()
        let repliesLink = app.buttons["more.quickRepliesRow"]
        XCTAssertTrue(app.scrollUntilVisible(repliesLink))
        repliesLink.tap()
        XCTAssertTrue(app.buttons["quickReplies.newButton"].waitToExist(timeout: 5))
        XCTAssertFalse(app.button(prefix: "quickReplies.row.", containing: "Thanks UI").exists)
    }

}

// MARK: - Helpers

extension CreateAndDeleteUITests {
    /// Opens New appointment from Home's quick actions.
    private func openNewAppointment(_ app: XCUIApplication) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10))
        let newAppointment = app.buttons["home.quick.newAppointment"]
        XCTAssertTrue(newAppointment.waitToExist(timeout: 5))
        if !newAppointment.isHittable { app.swipeUp() }
        newAppointment.tap()
        XCTAssertTrue(app.buttons["newAppointment.cancelButton"].waitToExist(timeout: 5))
    }

    /// Types into the system alert's text field (the alert gives it the focus; the identifier may not reach it).
    private func typeInAlert(_ text: String, field identifier: String) {
        let app = XCUIApplication()
        let byID = app.textFields[identifier]
        let field = byID.waitToExist(timeout: 3) ? byID : app.alerts.textFields.firstMatch
        XCTAssertTrue(field.waitToExist(timeout: 5), "no field \(identifier)")
        field.tap()
        field.typeText(text)
    }

    /// Opens a row's trailing swipe and taps its Delete (`<prefix><index>.deleteAction`).
    private func swipeDelete(_ row: XCUIElement, prefix: String, in app: XCUIApplication, screenshot: String) {
        XCTAssertTrue(row.waitToExist(timeout: 5), "no row to delete")
        app.scrollUntilVisible(row)
        row.swipeLeft()
        let delete = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND identifier ENDSWITH '.deleteAction'", prefix
        )).firstMatch
        XCTAssertTrue(delete.waitToExist(timeout: 5), "no Delete on the swipe")
        save(app, screenshot)
        delete.tap()
    }

    /// Answers Cancel to the deletion question: its Cancel button, or a tap outside where the system shows the question
    /// as a popover without one.
    private func cancelDeletion(in app: XCUIApplication) {
        let cancel = app.buttons["deletionDialog.cancelButton"]
        if cancel.waitToExist(timeout: 3), cancel.isHittable {
            cancel.tap()
        } else {
            let outside = app.otherElements["PopoverDismissRegion"]
            if outside.exists {
                outside.tap()
            } else {
                app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.08)).tap()
            }
        }
        XCTAssertTrue(app.buttons["products.deleteConfirmButton"].waitToVanish(timeout: 3), "the question closed")
    }

    /// Narrows a long list with its system search, so the row is in view (a list builds only the rows near the screen,
    /// and the floating search bar covers the top one).
    private func search(_ text: String, in app: XCUIApplication) {
        let field = app.searchFields.firstMatch
        guard field.waitToExist(timeout: 2) else { return }
        field.tap()
        field.typeText(text)
    }

    /// Closes an active search, which hides the bar's Done and Back while it is open.
    private func endSearch(in app: XCUIApplication) {
        let close = app.buttons.matching(NSPredicate(format: "label IN %@", ["Cancel", "Close"])).firstMatch
        if close.waitToExist(timeout: 2), close.isHittable { close.tap() }
    }

    /// Leaving a form with changes asks first; this test means to leave.
    private func dismissDiscardIfAsked(_ app: XCUIApplication) {
        let discard = app.buttons.matching(NSPredicate(format: "identifier ENDSWITH 'discardButton'")).firstMatch
        if discard.waitToExist(timeout: 2) { discard.tap() }
    }

    /// A review screenshot, only when `TEST_RUNNER_SCREENSHOT_DIR` is set.
    private func save(_ app: XCUIApplication, _ name: String) {
        guard let path = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !path.isEmpty else { return }
        let folder = URL(fileURLWithPath: path, isDirectory: true)
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try? app.screenshot().pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))
    }
}
