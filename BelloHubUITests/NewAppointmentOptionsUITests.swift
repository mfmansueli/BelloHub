//
//  NewAppointmentOptionsUITests.swift
//  BelloHubUITests
//

import XCTest

/// New appointment with a service that has options (D183): the chooser opens the options under the service, and the
/// form shows the composed name.
@MainActor
final class NewAppointmentOptionsUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testChoosingTwoAreasShowsTheComposedName() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Laser", intoField: "serviceEditor.nameField")
        XCTAssertTrue(app.scrollUntilVisible(app.buttons["serviceEditor.addToMenu"]))
        app.chooseMenuItem(
            "serviceEditor.addTo.options", englishLabel: "Options", from: "serviceEditor.addToMenu",
            opens: app.buttons["serviceEditor.addOptionButton"]
        )
        for name in ["Underarm", "Upper lip"] {
            app.scrollToAndTap("serviceEditor.addOptionButton")
            app.type(name, intoField: "serviceOption.nameField")
            app.tapButton("serviceOption.saveButton")
        }
        app.scrollToAndTap("serviceEditor.optionChoiceMenu")
        app.buttons["One or more"].tap()
        app.tapButton("serviceEditor.saveButton")
        XCTAssertTrue(app.button(prefix: "services.row.", containing: "Laser").waitToExist(timeout: 5))

        app.openNewAppointmentFromHome()
        app.tapButton("newAppointment.serviceRow")
        let laser = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", "newAppointment.service.", "Laser"
        )).firstMatch
        XCTAssertTrue(app.scrollUntilVisible(laser), "no Laser in the chooser")
        laser.tap()
        app.tapButton("newAppointment.service.option.0")
        app.tapButton("newAppointment.service.option.1")
        app.tapButton("newAppointment.service.doneButton")

        let row = app.buttons["newAppointment.serviceRow"]
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("Laser: Underarm + Upper lip"), row.label)
    }
}
