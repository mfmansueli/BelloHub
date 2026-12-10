//
//  ServicesShotsUITests.swift
//  BelloHubUITests
//

import XCTest

/// Review shots of services by category (D182-D184): the list with a package, the form with options, the package
/// sheet and the New appointment chooser with a service's options open. Saved as PNGs for a person to look at. Runs
/// only when `TEST_RUNNER_SHOTS_DIR` is set (it skips otherwise, so no plan pays for it).
@MainActor
final class ServicesShotsUITests: XCTestCase {
    private var folder: URL!

    override func setUp() async throws {
        continueAfterFailure = true
        guard let path = ProcessInfo.processInfo.environment["SHOTS_DIR"], !path.isEmpty else {
            throw XCTSkip("SHOTS_DIR is not set")
        }
        folder = URL(fileURLWithPath: path, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    func testServicesShots() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiSeed", "onboarded"])
        app.openBusinessScreen(row: "more.servicesRow")

        // A service with three options, one or more of them per visit.
        app.tapButton("services.addButton")
        app.tapButton("services.add.service")
        app.type("Laser hair removal", intoField: "serviceEditor.nameField")
        app.scrollToAndTap("serviceEditor.addToMenu")
        app.tapButton("serviceEditor.addTo.options")
        for (name, price) in [("Underarm", "60"), ("Upper lip", "40"), ("Full legs", "150")] {
            app.scrollToAndTap("serviceEditor.addOptionButton")
            app.type(name, intoField: "serviceOption.nameField")
            app.type(price, intoField: "serviceOption.priceField")
            app.tapButton("serviceOption.saveButton")
        }
        app.scrollToAndTap("serviceEditor.optionChoiceMenu")
        app.buttons["One or more"].tap()
        _ = app.scrollUntilVisible(app.buttons["serviceEditor.option.0"])
        save(app, "2-editor-options")
        app.tapButton("serviceEditor.saveButton")

        // A package of the first service.
        app.tapButton("services.addButton")
        app.tapButton("services.add.package")
        app.choose("packageEditor.service.0", from: "packageEditor.serviceRow")
        app.type("1200", intoField: "packageEditor.priceField")
        save(app, "3-package")
        app.tapButton("packageEditor.saveButton")
        XCTAssertTrue(app.element("services.block.packages").waitToExist(timeout: 5))
        save(app, "1-services")

        // New appointment: the chooser with the laser's options open.
        app.openNewAppointmentFromHome()
        app.tapButton("newAppointment.serviceRow")
        let laser = app.buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH %@ AND label BEGINSWITH %@", "newAppointment.service.", "Laser"
        )).firstMatch
        if app.scrollUntilVisible(laser) { laser.tap() }
        app.tapButton("newAppointment.service.option.0")
        save(app, "4-new-appointment-chooser")
    }

    // MARK: - Helpers

    private func save(_ app: XCUIApplication, _ name: String) {
        _ = app.wait(for: .runningForeground, timeout: 2)
        let png = XCUIScreen.main.screenshot().pngRepresentation
        XCTAssertNoThrow(try png.write(to: folder.appendingPathComponent("\(name).png")))
    }
}
