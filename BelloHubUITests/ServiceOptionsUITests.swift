//
//  ServiceOptionsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Services by category (D182-D184): a service with options made in the form, a package from the "+" menu, and a new
/// category on the Categories screen. The vault of a UI-test launch is in memory, so each test builds what it checks.
@MainActor
final class ServiceOptionsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testAServiceWithOptionsReadsAsOptionsOnItsRow() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        addLaserWithTwoAreas(app)

        let laser = app.button(prefix: "services.row.", containing: "Laser hair removal")
        XCTAssertTrue(laser.waitToExist(timeout: 5))
        XCTAssertTrue(laser.label.contains("2 options"), laser.label)

        // Opened again, the options are there and the length and price rows stay hidden.
        laser.tap()
        XCTAssertTrue(app.buttons["serviceEditor.option.1"].waitToExist(timeout: 5))
        XCTAssertFalse(app.textFields["serviceEditor.priceField"].exists, "options carry the price")
        XCTAssertTrue(app.buttons["serviceEditor.optionChoiceMenu"].exists)
        app.tapButton("serviceEditor.cancelButton")
    }

    func testANewPackageGoesInTheLastBlock() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        app.tapButton("services.addButton")
        app.tapButton("services.add.package")
        app.choose("packageEditor.service.0", from: "packageEditor.serviceRow")
        app.type("500", intoField: "packageEditor.priceField")
        app.tapButton("packageEditor.saveButton")

        XCTAssertTrue(app.element("services.block.packages").waitToExist(timeout: 5), "no Packages block")
        let package = app.button(prefix: "services.row.", containing: "10 sessions")
        XCTAssertTrue(package.waitToExist(timeout: 5))
    }

    func testANewCategoryWaitsForItsFirstService() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        app.scrollToAndTap("services.categoriesLink")
        app.tapButton("serviceCategories.newButton")
        // The system alert's field and Add button, by identifier or by the alert's own controls.
        let field = app.textFields["serviceCategories.nameField"]
        let alertField = app.alerts.textFields.firstMatch
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { field.exists || alertField.exists }, "no New category alert")
        let target = field.exists ? field : alertField
        target.tap()
        target.typeText("Body")
        let add = app.buttons["serviceCategories.addButton"].firstMatch
        (add.exists ? add : app.alerts.buttons["Add"]).tap()

        let list = app.descendants(matching: .any)["serviceCategories.list"]
        XCTAssertTrue(list.waitToExist(timeout: 5))
        let named = NSPredicate(format: "label CONTAINS %@", "Body")
        let body = list.descendants(matching: .any).matching(named).firstMatch
        XCTAssertTrue(body.waitToExist(timeout: 5), "the new category is not listed")
        let empty = NSPredicate(format: "label CONTAINS %@", "No services yet")
        let emptyLine = list.descendants(matching: .any).matching(empty).firstMatch
        XCTAssertTrue(emptyLine.exists, "no line for an empty category")
    }

    // MARK: - Helpers

    private func addLaserWithTwoAreas(_ app: XCUIApplication) {
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Laser hair removal", intoField: "serviceEditor.nameField")
        for (name, price) in [("Underarm", "60"), ("Upper lip", "40")] {
            app.scrollToAndTap("serviceEditor.addOptionButton")
            app.type(name, intoField: "serviceOption.nameField")
            app.type(price, intoField: "serviceOption.priceField")
            app.tapButton("serviceOption.saveButton")
            XCTAssertTrue(app.buttons["serviceEditor.addOptionButton"].waitToExist(timeout: 5))
        }
        app.tapButton("serviceEditor.saveButton")
    }
}
