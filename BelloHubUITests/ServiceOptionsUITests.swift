//
//  ServiceOptionsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Services by category (D182-D184, D262): a service with options made in the form, a package from the "Add" menu, and
/// a new category from the same menu, which stays in the list as an empty block. The vault of a UI-test launch is in
/// memory, so each test builds what it checks.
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

        // Opened again, the options are there; the price card reads the cheapest option and has no field of its own.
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
        app.tapButton("services.addButton")
        let newCategory = app.menuItem("services.add.category", englishLabel: "New category")
        XCTAssertTrue(newCategory.waitToBeHittable(timeout: 5), "no New category in Add")
        newCategory.tap()
        // The system alert's field and Add button, by identifier or by the alert's own controls.
        let field = app.textFields["services.newCategory.nameField"]
        let alertField = app.alerts.textFields.firstMatch
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { field.exists || alertField.exists }, "no New category alert")
        let target = field.exists ? field : alertField
        target.tap()
        target.typeText("Body")
        let add = app.buttons["services.newCategory.addButton"].firstMatch
        (add.exists ? add : app.alerts.buttons["Add"]).tap()

        // The next step is the category's first service; she leaves it for later.
        XCTAssertTrue(app.buttons["serviceEditor.cancelButton"].waitToExist(timeout: 5), "no first service form")
        app.tapButton("serviceEditor.cancelButton")

        // L12: the category stays in the list as its own block, with "No services yet" and Add service.
        let block = app.element("services.block.category.body")
        XCTAssertTrue(app.scrollUntilVisible(block), "the new category has no block")
        XCTAssertTrue(app.buttons["services.emptyCategory.addButton.body"].exists, "no Add service in the empty block")
        let empty = NSPredicate(format: "label CONTAINS %@", "No services yet")
        XCTAssertTrue(app.staticTexts.matching(empty).firstMatch.exists, "no line for an empty category")
    }

    // MARK: - Helpers

    private func addLaserWithTwoAreas(_ app: XCUIApplication) {
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Laser hair removal", intoField: "serviceEditor.nameField")
        // Options come in through "Add to service" (E11); the section then has its own Add option.
        XCTAssertTrue(app.scrollUntilVisible(app.buttons["serviceEditor.addToMenu"]))
        app.chooseMenuItem(
            "serviceEditor.addTo.options", englishLabel: "Options", from: "serviceEditor.addToMenu",
            opens: app.buttons["serviceEditor.addOptionButton"]
        )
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
