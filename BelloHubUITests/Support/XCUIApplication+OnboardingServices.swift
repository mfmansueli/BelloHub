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
    func addOwnService(_ name: String, category: String? = nil, price: String? = nil) {
        let add = buttons["onboarding.services.addCustomButton"]
        XCTAssertTrue(scrollUntilExists(add))
        if !add.isHittable { scrollAboveBottomBar(add) }
        add.tap()
        typeServiceName(name)
        if let category { type(category, intoField: "customService.categoryField") }
        if let price { type(price, intoField: "customService.priceField") }
        tapButton("customService.addButton")
        XCTAssertTrue(waitUntilGone(buttons["customService.addButton"]))
        scrollToTop(limit: 3)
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
