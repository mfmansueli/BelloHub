//
//  XCUIApplication+OnboardingServices.swift
//  BelloHubUITests
//

import XCTest

/// Steps of the setup's Services screen, shared by its flows and by the pictures of its boards.
extension XCUIApplication {
    /// From Welcome to the Services step with these professions, in this order.
    @MainActor
    func openServicesStep(professions: [String]) {
        createAccount()
        type("Maria Silva", intoField: "onboarding.about.nameField")
        tapButton("onboarding.about.continueButton")
        tapButton("onboarding.workplace.continueButton")
        for profession in professions {
            let card = buttons["onboarding.profession.choice.\(profession)"]
            XCTAssertTrue(scrollUntilExists(card))
            if !card.isHittable { scrollAboveBottomBar(card) }
            tapButton("onboarding.profession.choice.\(profession)")
        }
        tapButton("onboarding.profession.continueButton")
        XCTAssertTrue(staticTexts["onboarding.services.title"].waitToExist(timeout: 5))
    }

    /// Adds a service of hers from the Services step; the sheet's other values stay.
    @MainActor
    func addOwnService(_ name: String, category: String? = nil) {
        let add = buttons["onboarding.services.addCustomButton"]
        XCTAssertTrue(scrollUntilExists(add))
        // Always: hittable is true under the floating Continue bar, so a tap there continued the setup (W2's checked
        // list made the rows shorter and put the button right under the bar).
        scrollAboveBottomBar(add)
        add.tap()
        typeServiceName(name)
        if let category { chooseServiceCategory(category) }
        tapButton("customService.addButton")
        XCTAssertTrue(waitUntilGone(buttons["customService.addButton"]))
        scrollToTop(limit: 3)
    }

    /// In the setup's service sheet: the category from its pushed list, one of her setup's or a new one named in the
    /// system alert. Back on the sheet with the row saying it.
    @MainActor
    func chooseServiceCategory(_ name: String) {
        let row = buttons["customService.categoryRow"]
        dismissKeyboard()
        XCTAssertTrue(row.waitToExist(timeout: 5), "no category row")
        row.tap()
        XCTAssertTrue(element("customService.category.list").waitToExist(timeout: 5), "no category list")
        let existing = buttons.matching(NSPredicate(
            format: "identifier BEGINSWITH 'customService.category.' AND label == %@", name
        )).firstMatch
        if existing.exists {
            existing.tap()
        } else {
            tapButton("customService.category.newButton")
            let byID = textFields["customService.category.nameField"]
            let field = byID.waitToExist(timeout: 3) ? byID : alerts.textFields.firstMatch
            XCTAssertTrue(field.waitToExist(timeout: 5), "no new-category field")
            field.tap()
            field.typeText(name)
            tapButton("customService.category.addButton")
        }
        XCTAssertTrue(row.waitToExist(timeout: 5), "the list did not come back to the sheet")
        XCTAssertTrue(row.label.contains(name), row.label)
    }

    /// The name field grows with the text, so it is a text view for the test.
    @MainActor
    func typeServiceName(_ name: String) {
        let field = element("customService.nameField")
        XCTAssertTrue(field.waitToExist(timeout: 5), "no name field")
        field.tap()
        field.typeText(name)
    }

    /// Chooses the business country on the Where step.
    @MainActor
    func chooseCountry(_ code: String) {
        tapButton("onboarding.workplace.countryRow")
        let row = buttons["onboarding.workplace.country.\(code)"]
        XCTAssertTrue(scrollUntilExists(row), "no country \(code)")
        if !row.isHittable { scrollAboveBottomBar(row) }
        row.tap()
        XCTAssertTrue(buttons["onboarding.workplace.countryRow"].waitToExist(timeout: 5))
    }
}
