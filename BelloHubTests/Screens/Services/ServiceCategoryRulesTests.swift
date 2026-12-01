//
//  ServiceCategoryRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceCategoryRules")
struct ServiceCategoryRulesTests {
    private func makeService(_ name: String, category: String) -> Service {
        Service(name: name, category: category, durationMinutes: 60)
    }

    @Test("A category is the same one ignoring case, accents and spaces; an empty name names none")
    func sameCategory() {
        #expect(ServiceCategoryRules.isSame(" cilios ", "Cílios"))
        #expect(!ServiceCategoryRules.isSame("Brows", "Cílios"))
        #expect(!ServiceCategoryRules.isSame("", ""))
    }

    @Test("The count is the services in the category, whatever their spelling")
    func count() {
        let services = [
            makeService("Glow", category: "Facial"), makeService("Peel", category: "facial"),
            makeService("Lift", category: "Brows")
        ]
        #expect(ServiceCategoryRules.count(of: "FACIAL", among: services) == 2)
        #expect(ServiceCategoryRules.count(of: "Nails", among: services) == 0)
    }

    @Test("A rename takes the cleaned name; a change of case alone is a rename too")
    func newName() {
        let categories = ["Facial", "Brows"]
        #expect(ServiceCategoryRules.newName(renaming: "Facial", to: "  Face  care ", among: categories) == "Face care")
        #expect(ServiceCategoryRules.newName(renaming: "Facial", to: "FACIAL", among: categories) == "FACIAL")
    }

    @Test("An empty or identical name renames nothing")
    func noRename() {
        #expect(ServiceCategoryRules.newName(renaming: "Facial", to: "   ", among: ["Facial"]) == nil)
        #expect(ServiceCategoryRules.newName(renaming: "Facial", to: " Facial ", among: ["Facial"]) == nil)
    }

    @Test("A rename onto another of her categories joins the two under that one's spelling")
    func mergesIntoExisting() {
        let name = ServiceCategoryRules.newName(renaming: "Face", to: "facial", among: ["Facial", "Face"])
        #expect(name == "Facial")
    }

    @Test("Renaming rewrites only the services in the category")
    func renamesServices() {
        let glow = makeService("Glow", category: "Facial")
        let peel = makeService("Peel", category: "facial ")
        let lift = makeService("Lift", category: "Brows")

        let changed = ServiceCategoryRules.renaming("Facial", to: "Skin", among: [glow, peel, lift])

        #expect(Set(changed.map(\.id)) == [glow.id, peel.id])
        #expect(changed.allSatisfy { $0.category == "Skin" })
        #expect(changed.first { $0.id == glow.id }?.name == "Glow", "nothing else changes")
    }

    @Test("Deleting a category in use moves its services to no category")
    func clearsServices() {
        let glow = makeService("Glow", category: "Facial")
        let lift = makeService("Lift", category: "Brows")

        let changed = ServiceCategoryRules.clearing("facial", among: [glow, lift])

        #expect(changed.map(\.id) == [glow.id])
        #expect(changed.first?.category.isEmpty == true)
    }
}
