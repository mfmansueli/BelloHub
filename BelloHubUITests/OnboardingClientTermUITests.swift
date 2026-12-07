//
//  OnboardingClientTermUITests.swift
//  BelloHubUITests
//

import XCTest

/// Forms plan 12.5: on the profession step, injectors and foot care get "Patients" already chosen, with the system
/// menu to change it; other professions see no line. Runs in English, so menu items are found by their words.
@MainActor
final class OnboardingClientTermUITests: XCTestCase {
    private let menu = "onboarding.profession.clientTermMenu"

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testInjectorsGetPatientsAndCanChangeIt() {
        let app = openProfessionStep()
        XCTAssertFalse(app.buttons[menu].exists, "no profession chosen: no line")

        app.tapButton("onboarding.profession.choice.injectables")
        let row = app.buttons[menu]
        XCTAssertTrue(row.waitToExist(timeout: 5))
        XCTAssertTrue(row.label.contains("Patients"), row.label)
        XCTAssertTrue(app.element("onboarding.profession.clientTermNote").label.contains("Suggested for"))

        app.chooseMenuItem(
            "onboarding.profession.clientTerm.client", englishLabel: "Clients", from: menu,
            opens: app.buttons.matching(NSPredicate(
                format: "identifier == %@ AND label CONTAINS %@", menu, "Clients"
            )).firstMatch
        )
        XCTAssertFalse(app.element("onboarding.profession.clientTermNote").label.contains("Suggested for"))

        // Her choice stays: turning injectables off and on again does not bring Patients back.
        app.tapButton("onboarding.profession.choice.injectables")
        app.tapButton("onboarding.profession.choice.injectables")
        XCTAssertTrue(app.buttons[menu].label.contains("Clients"), app.buttons[menu].label)
    }

    func testOtherProfessionsSeeNoLineUntilFootCare() {
        let app = openProfessionStep()
        app.tapButton("onboarding.profession.choice.nail")
        XCTAssertFalse(app.buttons[menu].exists, "nail artists keep Clients without a line")

        app.tapButton("onboarding.profession.choice.footcare")
        XCTAssertTrue(app.buttons[menu].waitToExist(timeout: 5))
        XCTAssertTrue(app.buttons[menu].label.contains("Patients"), app.buttons[menu].label)

        app.tapButton("onboarding.profession.choice.footcare")
        XCTAssertTrue(app.buttons[menu].waitToVanish(timeout: 5), "the line goes with the profession")
    }

    // MARK: - Helpers

    private func openProfessionStep() -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(locale: "en")
        app.createAccount()
        app.type("Maria", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        app.tapButton("onboarding.workplace.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.profession.title"].waitToExist(timeout: 5))
        return app
    }
}
