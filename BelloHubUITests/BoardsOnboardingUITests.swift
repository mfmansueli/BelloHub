//
//  BoardsOnboardingUITests.swift
//  BelloHubUITests
//

import XCTest

/// One picture of the app per approved board of the onboarding services (docs/plans/w8/onboarding.md), in the board's
/// state, language, theme and text size. It checks nothing else (`OnboardingServicesUITests` does); it runs in the
/// Audit plan.
@MainActor
final class BoardsOnboardingUITests: XCTestCase {
    private static let professions = [
        "esthetician", "hair", "lash", "nail", "makeup", "tattoo", "barber", "massage", "waxing", "braids",
        "injectables", "footcare", "other"
    ]

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testFlow() {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR")
        app.createAccount()
        app.type("Maria Silva", intoField: "onboarding.about.nameField")
        app.tapButton("onboarding.about.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.workplace.title"].waitToExist(timeout: 5))
        board(app, "15A")
        app.tapButton("onboarding.workplace.countryRow")
        XCTAssertTrue(app.buttons["onboarding.workplace.country.BR"].waitToExist(timeout: 5))
        board(app, "15B")
        app.buttons["onboarding.workplace.country.BR"].tap()
        app.tapButton("onboarding.workplace.continueButton")
        XCTAssertTrue(app.buttons["onboarding.profession.choice.esthetician"].waitToExist(timeout: 5))
        board(app, "15C")
        app.tapButton("onboarding.profession.choice.esthetician")
        app.tapButton("onboarding.profession.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5))
        board(app, "15D")
        app.tapButton("onboarding.services.edit.esthetician.deep")
        XCTAssertTrue(app.buttons["customService.saveButton"].waitToExist(timeout: 5))
        board(app, "15E")
        app.tapButton("customService.cancelButton")
        app.tapButton("onboarding.services.addCustomButton")
        XCTAssertTrue(app.buttons["customService.addButton"].waitToExist(timeout: 5))
        board(app, "15F")
        app.tapButton("customService.cancelButton")
        app.tapButton("onboarding.services.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        board(app, "15G")
    }

    func testNoneChosen() {
        let app = open(["esthetician"])
        app.tapButton("onboarding.services.choice.esthetician.deep")
        app.tapButton("onboarding.services.choice.esthetician.hydra")
        board(app, "15H")
    }

    func testThreeProfessions() {
        board(open(["hair", "barber", "nail"]), "15I")
    }

    func testEditedService() {
        let app = open(["esthetician"])
        edit(app)
        board(app, "15J")
    }

    func testHerOwnService() {
        let app = open(["esthetician"])
        app.addOwnService("Massagem relaxante", category: "Massagem", price: "120")
        board(app, "15K")
    }

    func testCountryChanged() {
        let app = open(["esthetician"], arguments: ["-uiToastHold"])
        edit(app)
        app.addOwnService("Massagem relaxante", category: "Massagem", price: "120")
        app.tapButton("onboarding.backButton")
        app.tapButton("onboarding.backButton")
        app.chooseCountry("US")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.continueButton")
        XCTAssertTrue(app.staticTexts["toast.message.done"].waitToExist(timeout: 5))
        board(app, "15L")
    }

    func testDark() {
        board(open(["esthetician"], arguments: ["-uiDark"]), "15M")
    }

    func testLargestText() {
        board(open(["esthetician"], largestText: true), "15N")
    }

    func testBrazilLists() {
        lists("BR", locale: "pt-BR")
    }

    func testUnitedStatesLists() {
        lists("US", locale: "en")
    }

    // MARK: - Helpers

    private func open(
        _ professions: [String], locale: String = "pt-BR", largestText: Bool = false, arguments: [String] = []
    ) -> XCUIApplication {
        let app = XCUIApplication.launchedForUITests(locale: locale, largestText: largestText, arguments: arguments)
        app.openServicesStep(professions: professions)
        return app
    }

    /// Her time and price on the first suggestion, as the board has them.
    private func edit(_ app: XCUIApplication) {
        app.tapButton("onboarding.services.edit.esthetician.deep")
        app.tapButton("customService.durationMenu")
        let longer = app.buttons.matching(NSPredicate(format: "label BEGINSWITH '105'")).firstMatch
        XCTAssertTrue(longer.waitToExist(timeout: 5), "no 105 minutes in the menu")
        longer.tap()
        app.type("150", intoField: "customService.priceField")
        app.tapButton("customService.saveButton")
        XCTAssertTrue(app.waitUntilGone(app.buttons["customService.saveButton"]))
    }

    /// The thirteen lists of a country: one profession at a time.
    private func lists(_ region: String, locale: String) {
        let app = open([Self.professions[0]], locale: locale)
        for (index, profession) in Self.professions.enumerated() {
            XCTAssertTrue(app.staticTexts["onboarding.services.title"].waitToExist(timeout: 5), profession)
            // The toast of the profession turned off lies over Back, and the picture shows the list without it.
            app.staticTexts["toast.message.done"].waitToVanish(timeout: 12)
            board(app, "15\(region)\(index + 1)")
            guard index + 1 < Self.professions.count else { return }
            app.tapButton("onboarding.backButton")
            // The next one first: turning one off shows a toast above Continue, over the grid's last row, where the
            // injector's card is (overnight 2026-12-06: its tap landed on the toast and nothing was chosen).
            app.tapButton("onboarding.profession.choice.\(Self.professions[index + 1])")
            app.tapButton("onboarding.profession.choice.\(profession)")
            app.tapButton("onboarding.profession.continueButton")
        }
    }

    private func board(_ app: XCUIApplication, _ code: String) {
        app.windows.firstMatch.waitToExist(timeout: 2)
        waitUntilStill(app.windows.firstMatch)
        keepScreenshot(app, named: "board-\(code)")
    }
}
