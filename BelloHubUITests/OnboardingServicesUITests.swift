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

        // The pencil: another time, then back to the suggestion, then again. The row shows the time, never a price.
        app.tapButton("onboarding.services.edit.esthetician.deep")
        XCTAssertFalse(app.buttons["customService.restoreButton"].exists, "nothing changed yet")
        chooseDuration("105", in: app)
        XCTAssertTrue(app.scrollUntilExists(app.buttons["customService.restoreButton"]))
        app.tapButton("customService.restoreButton")
        XCTAssertTrue(app.waitUntilGone(app.buttons["customService.restoreButton"]))
        chooseDuration("105", in: app)
        app.tapButton("customService.saveButton")
        XCTAssertTrue(deep.waitToExist(timeout: 5))
        XCTAssertTrue(deep.label.contains("105"), deep.label)
        XCTAssertFalse(deep.label.contains("R$"), deep.label)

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

    /// Canvas O1 and O3 (D259): the step asks no value and ends with one calm line; the sheet asks only name, duration
    /// and category (from the pushed list), says where the rest is set, and its one action is in the corner.
    func testTheServiceSheetAsksOnlyTheBasics() {
        let app = XCUIApplication.launchedForUITests()
        app.openServicesStep(professions: ["esthetician"])
        XCTAssertTrue(app.scrollUntilExists(app.element("onboarding.services.laterNote")), "no calm line on the step")
        app.scrollToTop(limit: 6)

        let add = app.buttons["onboarding.services.addCustomButton"]
        XCTAssertTrue(app.scrollUntilExists(add))
        if !add.isHittable { app.scrollAboveBottomBar(add) }
        add.tap()
        let confirm = app.buttons["customService.addButton"]
        XCTAssertTrue(confirm.waitToExist(timeout: 5))
        XCTAssertFalse(confirm.isEnabled, "no name yet")
        for basic in ["customService.nameField", "customService.durationMenu", "customService.categoryRow",
                      "customService.laterNote"] {
            XCTAssertTrue(app.element(basic).exists, basic)
        }
        for gone in ["customService.priceField", "customService.categoryField", "customService.followUpMenu",
                     "customService.photosToggle", "customService.aftercareToggle"] {
            XCTAssertFalse(app.element(gone).exists, gone)
        }

        app.typeServiceName("Brow lamination")
        app.chooseServiceCategory("Brows")
        XCTAssertTrue(confirm.waitToBeEnabled(timeout: 5))
        confirm.tap()
        XCTAssertTrue(app.waitUntilGone(confirm))
        let own = choices(app).firstMatch
        XCTAssertTrue(own.label.contains("Brow lamination") && own.label.contains("60"), own.label)
        XCTAssertFalse(own.label.contains("$"), "never a price: \(own.label)")

        // Edited again, the category she named is there, chosen, beside the suggestions' own.
        app.tapButton(own.identifier.replacingOccurrences(of: ".choice.", with: ".edit."))
        let category = app.buttons["customService.categoryRow"]
        XCTAssertTrue(category.waitToExist(timeout: 5))
        XCTAssertTrue(category.label.contains("Brows"), category.label)
        category.tap()
        XCTAssertTrue(app.element("customService.category.list").waitToExist(timeout: 5))
        let rows = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'customService.category.'"))
        let face = rows.matching(NSPredicate(format: "label CONTAINS 'Face'")).firstMatch
        let brows = rows.matching(NSPredicate(format: "label CONTAINS 'Brows'")).firstMatch
        XCTAssertTrue(face.exists, "the suggestions' categories are offered")
        XCTAssertTrue(brows.isSelected, "hers is there, chosen")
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

    /// Picks a time in the sheet's duration menu by the start of its words ("105 min").
    private func chooseDuration(_ minutes: String, in app: XCUIApplication) {
        app.tapButton("customService.durationMenu")
        let choice = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", minutes)).firstMatch
        XCTAssertTrue(choice.waitToExist(timeout: 5), "no \(minutes) minutes in the menu")
        choice.tap()
    }

    private func choices(_ app: XCUIApplication) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "onboarding.services.choice."))
    }
}
