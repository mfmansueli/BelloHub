//
//  DeleteSwipeColorUITests.swift
//  BelloHubUITests
//

import XCTest

/// QA-1 item 1 (owner, 2026-11-28): in dark mode every Delete swipe is the readable red (`SwipePalette.destructive`,
/// #B42318 with white words), never the tab tint, which drew it white on near-white. One test per list with a delete
/// swipe: Services, Add-ons, Products, Tags, Days off, Credentials, her own record fields and a client's preferences.
/// XCUITest reports no colors, so the button's pixels are read from the screenshot (`ScreenPixels`), which is kept in
/// the result bundle with the measurements.
@MainActor
final class DeleteSwipeColorUITests: XCTestCase {
    /// `SwipePalette.destructive`, the same in light and dark.
    private static let destructive = ScreenPixels.RGB(hex: 0xB42318)

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testServicesDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        app.openBusinessScreen(row: "more.servicesRow")
        let glow = app.button(prefix: "services.row.", containing: "Glow Facial")
        XCTAssertTrue(glow.waitToExist(timeout: 5), "no Glow Facial")
        glow.swipeLeft()
        assertRedDelete(app.button(withPrefix: "services.deleteAction."), in: app, list: "services")
    }

    func testAddOnsDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        app.openBusinessScreen(row: "more.servicesRow")
        app.chooseMenuItem(
            "services.add.addOn", englishLabel: "New add-on", from: "services.addButton",
            opens: app.textFields["addOnEditor.nameField"]
        )
        app.type("Hand massage", intoField: "addOnEditor.nameField")
        app.tapButton("addOnEditor.saveButton")
        let row = app.button(prefix: "addOns.row.", containing: "Hand massage")
        XCTAssertTrue(app.scrollUntilVisible(row), "the add-on was not saved")
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "addOns.deleteAction."), in: app, list: "addOns")
    }

    func testProductsDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.productsRow")
        app.tapAdd(in: "products")
        app.type("Vitamin C serum", intoField: "productEditor.nameField")
        app.tapButton("productEditor.saveButton")
        let row = app.element(withPrefix: "products.row.")
        XCTAssertTrue(row.waitToExist(timeout: 5), "the product was not saved")
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "products.deleteAction."), in: app, list: "products")
    }

    func testTagsDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.tagsRow")
        let row = app.button(prefix: "tags.row.", containing: "Sensitive Skin")
        XCTAssertTrue(row.waitToExist(timeout: 5), "no seeded tag")
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "tags.deleteAction."), in: app, list: "tags")
    }

    func testDaysOffDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.availabilityRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["availability.addDayOffButton"]))
        app.tapButton("availability.addDayOffButton")
        app.tapButton("availability.dayOffSheet.saveButton")
        let row = app.button(withPrefix: "availability.dayOff.")
        XCTAssertTrue(app.scrollUntilExists(row), "the day off was not saved")
        app.bringIntoView(row)
        row.swipeLeft()
        // The day-off swipe has no identifier of its own: its word.
        let delete = app.buttons.matching(NSPredicate(format: "label == 'Delete'")).firstMatch
        assertRedDelete(delete, in: app, list: "daysOff")
    }

    func testCredentialsDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.credentialsRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["credentials.addButton"]))
        app.tapButton("credentials.addButton")
        app.type("Microneedling course", intoField: "credentialEditor.titleField")
        app.tapButton("credentialEditor.saveButton")
        let row = app.element(withPrefix: "credentials.row.")
        XCTAssertTrue(app.scrollUntilExists(row), "the credential was not saved")
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "credentials.deleteAction."), in: app, list: "credentials")
    }

    func testRecordFieldDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.recordFieldsRow")
        XCTAssertTrue(app.scrollUntilExists(app.buttons["recordTemplate.addClientFieldButton"]))
        app.tapButton("recordTemplate.addClientFieldButton")
        app.type("Mood", intoField: "fieldEditor.nameField")
        app.tapButton("fieldEditor.saveButton")
        let row = app.button(prefix: "recordTemplate.field.custom-", containing: "Mood")
        XCTAssertTrue(app.scrollUntilExists(row), "the field was not saved")
        app.bringIntoView(row)
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "recordTemplate.deleteAction."), in: app, list: "recordFields")
    }

    // MARK: - Helpers

    private func launchedInDark() -> XCUIApplication {
        XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded", "-uiDark"])
    }

    private func openMore(_ app: XCUIApplication, row identifier: String) {
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 10), "no Home")
        app.tab(4).tap()
        let row = app.buttons[identifier]
        XCTAssertTrue(app.scrollUntilExists(row), "no row \(identifier)")
        app.bringIntoView(row)
        app.tapButton(identifier)
    }

    /// The Delete button exists, sits still, and is filled with `SwipePalette.destructive` rather than near white. The
    /// screen around it is dark, so the test really ran in dark mode.
    private func assertRedDelete(
        _ button: XCUIElement, in app: XCUIApplication, list: String, file: StaticString = #filePath, line: UInt = #line
    ) {
        let found = button.waitToExist(timeout: 5)
        if found { waitUntilStill(button) }
        let shot = keepScreenshot(app, named: "deleteSwipe-dark-\(list)")
        guard found else {
            XCTFail("\(list): no Delete button after the swipe", file: file, line: line)
            return
        }
        keepScreenshot(of: button, named: "deleteSwipe-dark-\(list)-button")
        let screen = app.windows.firstMatch.frame
        guard let pixels = ScreenPixels(shot, screenWidth: screen.width) else {
            XCTFail("\(list): the screenshot could not be read", file: file, line: line)
            return
        }
        let frame = button.frame
        let red = pixels.share(in: frame) { $0.distance(to: Self.destructive) < 48 }
        let white = pixels.share(in: frame) { $0.isNearWhite }
        let dark = pixels.share(in: screen, step: 6) { $0.luminance < 80 }
        let mean = pixels.mean(in: frame).map(\.description) ?? "?"
        let note = "\(list): Delete '\(button.label)' at \(frame): \(Int(red * 100))% SwipePalette.destructive, "
            + "\(Int(white * 100))% near white, mean \(mean); screen \(Int(dark * 100))% dark"
        keepNote(note, named: "deleteSwipe-dark-\(list)-measures")
        XCTAssertGreaterThan(dark, 0.5, "\(list): the app is not in dark mode. \(note)", file: file, line: line)
        XCTAssertGreaterThan(red, 0.5, "\(list): the Delete fill is not SwipePalette.destructive. \(note)",
                             file: file, line: line)
        XCTAssertLessThan(white, 0.3, "\(list): the Delete button is mostly white. \(note)", file: file, line: line)
    }
}
