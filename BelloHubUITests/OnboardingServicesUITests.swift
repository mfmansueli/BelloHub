//
//  OnboardingServicesUITests.swift
//  BelloHubUITests
//

import XCTest

/// The Services step of the setup: the suggestions of the business country under their ready-made categories, editing
/// one, her own, and the country change. One flow in Brazil and one in the United States; what reaches Services after
/// the setup is checked too.
@MainActor
final class OnboardingServicesUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testInBrazilSheEditsASuggestionAddsHerOwnAndBothAreSaved() {
        let app = XCUIApplication.launchedForUITests(locale: "pt-BR")
        app.openServicesStep(professions: ["esthetician"])
        XCTAssertEqual(choices(app).count, 11, "Brazil's eleven suggestions")
        // One profession: no profession heading, and its suggestions under Face, Body and Hair removal (§7).
        XCTAssertFalse(app.staticTexts["onboarding.services.section.esthetician"].exists)
        for category in ["face", "body", "hairRemoval"] {
            XCTAssertTrue(app.staticTexts["onboarding.services.category.esthetician.\(category)"].exists, category)
        }
        let deep = app.buttons["onboarding.services.choice.esthetician.deep"]
        let hydra = app.buttons["onboarding.services.choice.esthetician.hydra"]
        XCTAssertTrue(deep.isSelected && hydra.isSelected, "two start chosen")
        XCTAssertFalse(app.buttons["onboarding.services.edit.esthetician.peel"].exists, "the pencil is on chosen rows")

        // Nothing chosen: Continue is off and a line says why; one tap turns it on again.
        deep.tap()
        hydra.tap()
        let next = app.buttons["onboarding.services.continueButton"]
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { !next.isEnabled }, "nothing chosen")
        deep.tap()
        XCTAssertTrue(next.waitToBeEnabled(timeout: 5))

        // The pencil: another time and a price, then back to the suggestion, then again.
        app.tapButton("onboarding.services.edit.esthetician.deep")
        XCTAssertFalse(app.buttons["customService.restoreButton"].exists, "nothing changed yet")
        app.type("150", intoField: "customService.priceField")
        app.dismissKeyboard()
        XCTAssertTrue(app.scrollUntilExists(app.buttons["customService.restoreButton"]))
        app.tapButton("customService.restoreButton")
        XCTAssertTrue(app.waitUntilGone(app.buttons["customService.restoreButton"]))
        app.type("150", intoField: "customService.priceField")
        app.tapButton("customService.saveButton")
        XCTAssertTrue(deep.waitToExist(timeout: 5))
        XCTAssertTrue(deep.label.contains("150"), deep.label)

        // A Body suggestion goes to her services in its category.
        let lymph = app.buttons["onboarding.services.choice.esthetician.lymph"]
        XCTAssertTrue(app.scrollUntilExists(lymph))
        app.scrollAboveBottomBar(lymph)
        lymph.tap()
        XCTAssertTrue(XCUIElement.poll(timeout: 5) { lymph.isSelected }, "lymph was not chosen")

        // Waxing, under Hair removal, starts with its six areas, shown as options instead of minutes (D183).
        let waxing = app.buttons["onboarding.services.choice.esthetician.waxing"]
        XCTAssertTrue(app.scrollUntilExists(waxing))
        XCTAssertTrue(waxing.label.contains("6 opções"), waxing.label)
        app.scrollToTop(limit: 6)

        app.addOwnService("Design de sobrancelhas")
        XCTAssertEqual(choices(app).count, 12)
        XCTAssertTrue(choices(app).firstMatch.label.contains("Design de sobrancelhas"), "newest on top")
        app.tapButton("onboarding.services.continueButton")
        XCTAssertTrue(app.staticTexts["onboarding.ready.title"].waitToExist(timeout: 5))
        app.tapButton("onboarding.ready.continueButton")

        app.openSettingsRow("more.servicesRow")
        for name in ["Design de sobrancelhas", "Limpeza de pele", "Drenagem linfática"] {
            let saved = app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
            XCTAssertTrue(app.scrollUntilExists(saved), "\(name) was not saved")
        }
    }

    func testInTheUnitedStatesTwoProfessionsAndAnotherCountry() {
        let app = XCUIApplication.launchedForUITests(locale: "en", arguments: ["-uiToastHold"])
        app.openServicesStep(professions: ["hair", "barber"])
        XCTAssertTrue(app.staticTexts["onboarding.services.section.hair"].exists, "a heading per profession")
        let hair = app.buttons["onboarding.services.choice.hair.cut"]
        let barber = app.buttons["onboarding.services.choice.barber.cut"]
        XCTAssertTrue(app.scrollUntilExists(barber))
        XCTAssertTrue(barber.label.hasPrefix("Barber Cut"), "two rows, two names: \(barber.label)")
        app.scrollToTop(limit: 3)
        XCTAssertTrue(hair.label.hasPrefix("Haircut"), hair.label)

        app.addOwnService("Scalp Ritual")
        let own = choices(app).firstMatch
        XCTAssertTrue(own.label.contains("Scalp Ritual"), own.label)

        // Brazil: the list follows the country, the words stay English, hers stays.
        app.tapButton("onboarding.backButton")
        app.tapButton("onboarding.backButton")
        app.chooseCountry("BR")
        app.tapButton("onboarding.workplace.continueButton")
        app.tapButton("onboarding.profession.continueButton")
        let toast = app.staticTexts["toast.message.done"]
        XCTAssertTrue(toast.waitToExist(timeout: 5), "the new list says nothing")
        let country = app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Brazil'")).firstMatch
        XCTAssertTrue(country.exists, "the line under the title names the country")
        XCTAssertTrue(choices(app).firstMatch.label.contains("Scalp Ritual"))
        XCTAssertTrue(app.buttons["onboarding.services.choice.hair.styling"].waitToExist(timeout: 5)
            || app.scrollUntilExists(app.buttons["onboarding.services.choice.hair.styling"]), "Brazil's list")
    }

    /// E10: removing one of hers is inside the sheet, asks nothing, and Undo puts it back.
    func testRemovingHerOwnServiceCanBeUndone() {
        let app = XCUIApplication.launchedForUITests(arguments: ["-uiToastHold"])
        app.openServicesStep(professions: ["hair"])
        app.addOwnService("Brow lamination")
        let card = choices(app).firstMatch
        XCTAssertTrue(card.label.contains("Brow lamination"), card.label)
        let cardID = card.identifier
        card.tap()
        XCTAssertFalse(card.isSelected, "a tap switches it off")
        XCTAssertTrue(app.buttons[cardID].exists, "and never removes it")
        card.tap()

        app.tapButton(cardID.replacingOccurrences(of: ".choice.", with: ".edit."))
        XCTAssertTrue(app.scrollUntilExists(app.buttons["customService.removeButton"]))
        app.tapButton("customService.removeButton")
        let toast = app.staticTexts["toast.message.done"]
        XCTAssertTrue(toast.waitToExist(timeout: 5), "removing said nothing")
        XCTAssertTrue(app.waitUntilGone(app.buttons[cardID]), "the card stayed")
        app.tapButton("toast.action")
        XCTAssertTrue(app.buttons[cardID].waitToExist(timeout: 5), "Undo did not put it back")
    }

    // MARK: - Helpers

    private func choices(_ app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "onboarding.services.choice."))
    }
}
