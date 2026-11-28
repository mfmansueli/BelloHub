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
        let confirm = app.buttons["serviceEditor.category.deleteConfirmButton"]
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

    // MARK: - Helpers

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
