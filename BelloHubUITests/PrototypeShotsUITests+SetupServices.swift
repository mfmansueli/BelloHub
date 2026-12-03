//
//  PrototypeShotsUITests+SetupServices.swift
//  BelloHubUITests
//

import XCTest

/// EN: the services step of the set-up in its states, and its nine lists, in Portuguese for Brazil and in English for
/// the United States.
extension PrototypeShotsUITests {
    private static let professions = [
        "esthetician", "hair", "lash", "nail", "makeup", "tattoo", "barber", "massage", "other"
    ]
    /// The first Brazilian list is EN-12.
    private static let brazil = [nil, "EN-55", "EN-56", "EN-57", "EN-58", "EN-59", "EN-60", "EN-61", "EN-62"]
    private static let unitedStates = [
        "EN-63", "EN-64", "EN-65", "EN-66", "EN-67", "EN-68", "EN-69", "EN-70", "EN-71"
    ]

    func walkSetupServices() {
        walkServicesStep(["esthetician"]) { screen in
            screen.tap("onboarding.services.choice.esthetician.deep")
            screen.tap("onboarding.services.choice.esthetician.hydra")
            screen.strayed()
            screen.shot("EN-49", "onboarding.services.title")
        }
        walkServicesStep(["hair", "barber", "nail"]) { screen in
            screen.strayed()
            screen.shot("EN-50", "onboarding.services.title")
        }
        walkServicesStep(["esthetician"]) { screen in
            editSuggestion(screen)
            screen.strayed()
            screen.shot("EN-51", "onboarding.services.title")
            screen.tap("onboarding.services.edit.esthetician.deep")
            screen.shot("EN-72", "customService.restoreButton")
        }
        walkServicesStep(["esthetician"]) { screen in
            addService(screen)
            screen.strayed()
            screen.shot("EN-52", "onboarding.services.title")
            screen.tap(screen.app.button(
                prefix: "onboarding.services.edit.", containing: "Massagem relaxante"
            ), named: "the pencil of her own service")
            screen.shot("EN-73", "customService.removeButton")
        }
        walkServicesStep(["esthetician"], ["-uiDark"]) { screen in
            screen.strayed()
            screen.shot("EN-54", "onboarding.services.title")
        }
    }

    func walkSetupCountry() {
        walkServicesStep(["esthetician"], ["-uiToastHold"]) { screen in
            editSuggestion(screen)
            addService(screen)
            screen.tap("onboarding.backButton")
            screen.waits("onboarding.profession.title")
            screen.tap("onboarding.backButton")
            screen.waits("onboarding.workplace.title")
            screen.tap("onboarding.workplace.countryRow")
            screen.tap("onboarding.workplace.country.US")
            screen.waits("onboarding.workplace.countryRow")
            screen.tap("onboarding.workplace.continueButton")
            screen.tap("onboarding.profession.continueButton")
            screen.strayed()
            screen.shot("EN-53", "toast.message.done")
        }
    }

    func walkSetupLists() {
        walkLists(Self.brazil, locale: "pt-BR")
        walkLists(Self.unitedStates, locale: "en")
    }

    // MARK: - Steps

    private func walkServicesStep(
        _ professions: [String], _ arguments: [String] = [], locale: String = PrototypeShotsUITests.locale,
        _ steps: (PrototypeWalk) -> Void
    ) {
        walk(arguments, locale: locale) { screen in
            guard signIn(screen, phone: locale == "en" ? "+14155552671" : Self.phone),
                  screen.type("Maria Silva", "onboarding.about.nameField"),
                  screen.tap("onboarding.about.continueButton"),
                  screen.tap("onboarding.workplace.continueButton") else { return }
            for profession in professions { chooseProfession(profession, screen) }
            guard screen.tap("onboarding.profession.continueButton"),
                  screen.waits("onboarding.services.title") else { return }
            steps(screen)
        }
    }

    private func chooseProfession(_ profession: String, _ screen: PrototypeWalk) {
        screen.tap("onboarding.profession.choice.\(profession)")
    }

    /// The nine lists of a country, one profession at a time.
    private func walkLists(_ codes: [String?], locale: String) {
        walkServicesStep([Self.professions[0]], locale: locale) { screen in
            for (index, code) in codes.enumerated() {
                guard screen.waits("onboarding.services.title") else { return }
                // The toast of the profession turned off lies over Back, and the picture shows the list without it.
                _ = screen.app.staticTexts["toast.message.done"].waitToVanish(timeout: 12)
                if let code {
                    screen.strayed()
                    screen.shot(code, "onboarding.services.title")
                }
                guard index + 1 < codes.count else { return }
                screen.tap("onboarding.backButton")
                chooseProfession(Self.professions[index], screen)
                chooseProfession(Self.professions[index + 1], screen)
                screen.tap("onboarding.profession.continueButton")
            }
        }
    }

    /// Her time and price on the first suggestion.
    private func editSuggestion(_ screen: PrototypeWalk) {
        screen.tap("onboarding.services.edit.esthetician.deep")
        screen.tap("customService.durationMenu")
        let longer = screen.app.buttons.matching(NSPredicate(format: "label BEGINSWITH '105'")).firstMatch
        guard longer.waitToBeHittable(timeout: 5) else { return screen.miss("no 105 minutes in the menu") }
        longer.tap()
        screen.type("150", "customService.priceField")
        screen.app.dismissKeyboard()
        screen.tap("customService.saveButton")
        _ = screen.app.buttons["customService.saveButton"].waitToVanish(timeout: 8)
    }

    private func addService(_ screen: PrototypeWalk) {
        screen.tap("onboarding.services.addCustomButton")
        screen.type("Massagem relaxante", "customService.nameField")
        screen.type("Massagem", "customService.categoryField")
        screen.type("120", "customService.priceField")
        screen.app.dismissKeyboard()
        screen.tap("customService.addButton")
        _ = screen.app.buttons["customService.addButton"].waitToVanish(timeout: 8)
        screen.app.scrollToTop(limit: 3)
    }
}
