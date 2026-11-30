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
        app.tapButton("services.addOnsLink")
        app.tapButton("addOns.addButton")
        app.type("Hand massage", intoField: "addOnEditor.nameField")
        app.tapButton("addOnEditor.saveButton")
        let row = app.button(prefix: "addOns.row.", containing: "Hand massage")
        XCTAssertTrue(row.waitToExist(timeout: 5), "the add-on was not saved")
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "addOns.deleteAction."), in: app, list: "addOns")
    }

    func testProductsDeleteIsRedInDarkMode() {
        let app = launchedInDark()
        openMore(app, row: "more.productsRow")
        app.tapButton("products.addButton")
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
        XCTAssertTrue(row.waitToExist(timeout: 5), "the day off was not saved")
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
        XCTAssertTrue(row.waitToExist(timeout: 5), "the credential was not saved")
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
        XCTAssertTrue(row.waitToExist(timeout: 5), "the field was not saved")
        app.bringIntoView(row)
        row.swipeLeft()
        assertRedDelete(app.button(withPrefix: "recordTemplate.deleteAction."), in: app, list: "recordFields")
    }

    /// The knowledge lists are held in edit mode, so the swipe may not open: the row's minus button shows the same
    /// trailing action.
    func testClientPreferenceRemoveIsRedInDarkMode() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "clientWithHealth", "-uiDark"])
        app.openClientsTab()
        let client = app.clientRows.firstMatch
        XCTAssertTrue(client.waitToExist(timeout: 15), "no client")
        client.tap()
        XCTAssertTrue(app.staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no client record")
        app.showRecordSection(2)
        app.tapRow("clientProfile.knowledgeEditButton", expecting: "clientKnowledge.lists")
        let add = app.textFields["clientKnowledge.addField.preferences"]
        XCTAssertTrue(app.scrollUntilExists(add), "no preferences list")
        app.bringIntoView(add)
        app.type("Quiet room", intoField: "clientKnowledge.addField.preferences")
        app.tapButton("clientKnowledge.addButton.preferences")
        let entry = app.textFields["clientKnowledge.entry.preferences.0"]
        XCTAssertTrue(entry.waitToExist(timeout: 5), "the preference was not added")
        app.dismissKeyboard()
        app.bringIntoView(entry)
        entry.swipeLeft()
        let remove = app.buttons.matching(NSPredicate(format: "label == 'Remove' OR label == 'Delete'")).firstMatch
        if !remove.waitToExist(timeout: 3) { tapEditModeMinus(beside: entry, in: app) }
        assertRedDelete(remove, in: app, list: "clientPreferences")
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

    /// The red minus a list in edit mode puts before a row: the button on the row's line, before its text. The list
    /// does not always expose it as a button (run 2 found none among the screen's buttons), so the tap then goes to
    /// where it is drawn, 28 pt before the entry's text on the entry's line.
    private func tapEditModeMinus(beside entry: XCUIElement, in app: XCUIApplication) {
        let line = entry.frame
        let minus = app.buttons.allElementsBoundByIndex.first { button in
            let frame = button.frame
            return frame.maxX <= line.minX + 4 && abs(frame.midY - line.midY) < line.height / 2 && frame.width < 80
        }
        let found = minus.map { "\($0.label) \($0.frame)" } ?? "not a button; tapped 28 pt before the entry \(line)"
        keepNote("the swipe opened nothing; edit-mode minus: \(found)", named: "clientPreferences-minus")
        if let minus {
            minus.tap()
        } else {
            entry.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5)).withOffset(CGVector(dx: -28, dy: 0)).tap()
        }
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
