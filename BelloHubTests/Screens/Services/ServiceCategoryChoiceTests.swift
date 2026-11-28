//
//  ServiceCategoryChoiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ServiceCategoryChoice")
struct ServiceCategoryChoiceTests {
    @Test("A new name joins her categories at the end and is chosen")
    func addsNewCategory() throws {
        let result = try #require(ServiceCategoryChoice.adding("  Nails  ", to: ["Facial", "Brows"]))

        #expect(result.categories == ["Facial", "Brows", "Nails"])
        #expect(result.chosen == "Nails")
    }

    @Test("A name she already uses, in other case or accents, chooses that one instead of a twin")
    func reusesExistingCategory() throws {
        let result = try #require(ServiceCategoryChoice.adding("cilios", to: ["Facial", "Cílios"]))

        #expect(result.categories == ["Facial", "Cílios"])
        #expect(result.chosen == "Cílios")
    }

    @Test("An empty name adds nothing")
    func ignoresEmptyName() {
        #expect(ServiceCategoryChoice.adding("   ", to: ["Facial"]) == nil)
    }

    @Test("The check mark sits on the category the form names, ignoring case and spaces")
    func chosenRow() {
        #expect(ServiceCategoryChoice.chosen(" facial ", among: ["Facial", "Brows"]) == "Facial")
        #expect(ServiceCategoryChoice.chosen("", among: ["Facial"]) == nil)
        #expect(ServiceCategoryChoice.chosen("Nails", among: ["Facial"]) == nil)
    }
}
