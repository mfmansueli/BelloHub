//
//  PhoneFieldUITests.swift
//  BelloHubUITests
//

import XCTest

/// The phone field (docs/plans/phone/plan.md, I3 and I5), in New client and in WhatsApp for clients: it formats itself,
/// can be edited in the middle, has a searchable country list, and shows one problem at a time.
@MainActor
final class PhoneFieldUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testTheNumberFormatsItselfAndBackspaceEmptiesIt() {
        let app = openNewClient()
        app.type("11981234410", intoField: "newClient.phoneField")
        let field = app.textFields["newClient.phoneField"]
        XCTAssertEqual(digits(of: field), "11981234410")
        XCTAssertNotEqual(field.value as? String, "11981234410", "the number is grouped")

        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 20))
        XCTAssertEqual(field.value as? String, field.placeholderValue, "more deletes than digits do nothing")
    }

    func testAForeignNumberKeepsItsDigitsWhenTheCountryChanges() {
        let app = openNewClient()
        app.type("912345678", intoField: "newClient.phoneField")
        app.tapButton("newClient.phoneField.countryMenu")
        XCTAssertTrue(app.element("newClient.phoneField.countryList.list").waitToExist(timeout: 5))
        let search = app.buttons["Search"].firstMatch
        if search.waitToExist(timeout: 2) { search.tap() }
        let box = app.searchFields.firstMatch
        XCTAssertTrue(box.waitToExist(timeout: 5), "the list can be searched")
        box.tap()
        box.typeText("351")
        app.tapButton("newClient.phoneField.countryList.PT")

        let field = app.textFields["newClient.phoneField"]
        XCTAssertTrue(field.waitToExist(timeout: 5))
        XCTAssertEqual(digits(of: field), "912345678")
        let country = app.buttons["newClient.phoneField.countryMenu"]
        XCTAssertTrue((country.value as? String)?.contains("351") == true, "\(String(describing: country.value))")
    }

    /// P4.9b: a bad number first, then the confirmation; the words are under the field and the text stays.
    func testOnePhoneProblemAtATime() {
        let app = openNewClient()
        app.type("Ana Costa", intoField: "newClient.nameField")
        app.type("119", intoField: "newClient.phoneField")
        app.type("118", intoField: "newClient.confirmPhoneField")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["newClient.phoneField.error"].waitToExist(timeout: 5))
        XCTAssertFalse(app.staticTexts["newClient.confirmPhoneField.error"].exists)
        XCTAssertEqual(digits(of: app.textFields["newClient.phoneField"]), "119")

        app.replaceText(inField: "newClient.phoneField", with: "11981234410")
        app.tapButton("newClient.saveButton")
        XCTAssertTrue(app.staticTexts["newClient.confirmPhoneField.error"].waitToExist(timeout: 5))
        XCTAssertFalse(app.staticTexts["newClient.phoneField.error"].exists)
    }

    // MARK: - Helpers

    private func openNewClient() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        XCTAssertTrue(app.staticTexts["home.greeting"].waitToExist(timeout: 5))
        app.openClientsTab()
        app.tapButton("clients.addButton")
        return app
    }

    private func digits(of field: XCUIElement) -> String {
        ((field.value as? String) ?? "").filter(\.isNumber)
    }
}
