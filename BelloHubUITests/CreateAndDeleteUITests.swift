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

        // Gone everywhere: the Services list has no block for it.
        XCTAssertTrue(glow.waitToExist(timeout: 5))
        let block = app.descendants(matching: .any).matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label CONTAINS %@", "services.block.", "Lash Lift UI"
        )).firstMatch
        XCTAssertFalse(block.exists, "the deleted category still has a block")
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

    /// The visit form shows products as a list with a check (D163, R3): "New option" chooses the product, and "Save to
    /// suggestions" under it saves it to her list (D297). By touch, a long press renames it and the visit keeps it
    /// chosen; Delete asks and takes it out.
    func testAProductIsCreatedFromTheVisitForm() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.openVisitRow("esthetician.products")
        let field = "treatmentFlow.form.field.esthetician.products"
        let add = app.buttons[field + ".addOption"]
        XCTAssertTrue(app.scrollUntilVisible(add), "no New option on the products")
        app.scrollAboveBottomBar(add)
        add.tap()
        app.type("Peptide Serum UI", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let chip = app.buttons[field + ".Peptide Serum UI"]
        XCTAssertTrue(chip.waitToExist(timeout: 5), "the new product is not on the form")
        XCTAssertTrue(chip.isSelected, "the new product is not chosen")
        app.scrollToAndTap("visitForm.saveToSuggestions.esthetician.products")

        app.scrollAboveBottomBar(chip)
        chip.press(forDuration: 1.0)
        app.tapButton("optionChips.renameButton")
        app.replaceText(inField: "productEditor.nameField", with: "Peptide Cream UI")
        app.tapButton("productEditor.saveButton")
        let renamed = app.buttons[field + ".Peptide Cream UI"]
        XCTAssertTrue(renamed.waitToExist(timeout: 5), "the product did not change its name")
        XCTAssertTrue(renamed.isSelected, "renaming took the product out of the visit")

        app.scrollAboveBottomBar(renamed)
        renamed.press(forDuration: 1.0)
        app.tapButton("optionChips.deleteButton")
        app.tapButton("products.deleteConfirmButton")
        XCTAssertTrue(renamed.waitToVanish(timeout: 5), "Delete did not take the product out")
    }

    /// Cancel keeps a product: the row is still there (a swipe Delete with the destructive role took the row out before
    /// the answer, and the list's next update stopped the app); Delete then removes it. The treatment-flow launch ends
    /// in a closed flow, not Home, so this half starts from Home.
    func testCancelKeepsAProductAndDeleteRemovesIt() {
        let app = XCUIApplication.launchedOnHome()
        // Products live in the products field of What to record (MR-S1, D292).
        app.openBusinessScreen(row: "more.recordFieldsRow")
        // Products is a field of the visit, the second of What to record's two moments (D187).
        app.chooseSegment("recordTemplate.tabs", index: 1)
        let field = app.button(prefix: "recordTemplate.field.", containing: "Products")
        XCTAssertTrue(app.scrollUntilExists(field), "no products field in What to record")
        field.tap()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["fieldEditor.products.addButton"]))
        app.tapButton("fieldEditor.products.addButton")
        app.type("Peptide Serum UI", intoField: "productEditor.nameField")
        app.tapButton("productEditor.saveButton")
        let row = app.button(prefix: "products.row.", containing: "Peptide Serum UI")
        XCTAssertTrue(app.scrollUntilExists(row), "the product made on the form is not in the field's sheet")
        row.tap()
        app.scrollToAndTap("productEditor.deleteButton")
        app.cancelDeletion(confirm: "productEditor.deleteConfirmButton")
        app.tapButton("productEditor.cancelButton")
        XCTAssertTrue(row.waitToExist(timeout: 3), "Cancel kept the product")
        row.tap()
        app.scrollToAndTap("productEditor.deleteButton")
        app.tapButton("productEditor.deleteConfirmButton")
        XCTAssertTrue(row.waitToVanish(timeout: 5), "the product left the list")
    }

    /// Skin condition's quick answers are a list on the visit form: "New option" chooses the answer for this visit,
    /// "Save to suggestions" under it keeps it (D297); a long press offers Delete from list (D137), which asks the
    /// question of the place that keeps it and takes it off the form.
    func testASavedFieldAnswerIsCreatedAndDeletedFromTheVisitForm() {
        let app = XCUIApplication.launchedOnTreatmentFlow()
        XCTAssertTrue(app.element("treatmentFlow.form").waitToExist(timeout: 30))
        app.openVisitRow("esthetician.skinCondition")
        let prefix = "treatmentFlow.form.field.esthetician.skinCondition.option."
        let add = app.buttons["treatmentFlow.form.field.esthetician.skinCondition.addOption"]
        XCTAssertTrue(app.scrollUntilVisible(add), "no New option on Skin condition")
        app.scrollAboveBottomBar(add)
        add.tap()
        app.type("Glass Skin UI", intoField: "optionAdd.field")
        app.tapButton("optionAdd.confirm")
        let chip = app.buttons[prefix + "Glass Skin UI"]
        XCTAssertTrue(chip.waitToExist(timeout: 5), "the new answer is not on the form")
        XCTAssertTrue(chip.isSelected, "the new answer is not chosen")
        // The link sits low in a long list: lift it above the bottom bar first, or the tap lands on Next.
        let saveLink = app.buttons["visitForm.saveToSuggestions.esthetician.skinCondition"]
        XCTAssertTrue(app.scrollUntilVisible(saveLink), "no Save to suggestions")
        app.scrollAboveBottomBar(saveLink)
        saveLink.tap()
        XCTAssertTrue(saveLink.waitToVanish(timeout: 5), "Save to suggestions is offered once")
        XCTAssertTrue(chip.exists, "the answer's field stays open after saving it")

        chip.press(forDuration: 1.0)
        app.tapButton("optionChips.deleteButton")
        let confirmIDs = ["recordTemplate.optionDeleteConfirmButton", "personalization.deleteConfirmButton"]
        let confirm = app.buttons.matching(NSPredicate(format: "identifier IN %@", confirmIDs)).firstMatch
        XCTAssertTrue(confirm.waitToExist(timeout: 5), "no delete question")
        save(app, "field-answer-delete")
        confirm.tap()
        XCTAssertTrue(chip.waitToVanish(timeout: 5), "the answer is still offered on the form")
        XCTAssertTrue(app.buttons[prefix + "Oily"].exists, "the other answers stay")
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
        // Save in the corner closes the editor (R2).
        app.tapButton("quickReplyEditor.saveButton")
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
        // Home lays the quick actions out after they exist: asking whether a button with no frame yet can be tapped
        // is itself a failure ("Activation point invalid", overnight 2026-12-06), so it waits for the frame first.
        XCTAssertTrue(XCUIElement.poll(timeout: 10) { !newAppointment.frame.isEmpty }, "New appointment has no frame")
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
