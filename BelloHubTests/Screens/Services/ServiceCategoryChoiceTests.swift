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

    // MARK: - Rename and delete (PICK-2)

    @Test("A renamed category keeps its place in the list")
    func renamesInPlace() {
        let list = ServiceCategoryChoice.renaming("facial", to: "Skin", in: ["Brows", "Facial", "Nails"])
        #expect(list == ["Brows", "Skin", "Nails"])
    }

    @Test("A rename onto another category leaves one row of the two")
    func renameMerges() {
        #expect(ServiceCategoryChoice.renaming("Face", to: "Facial", in: ["Facial", "Face"]) == ["Facial"])
        let merged = ServiceCategoryChoice.renaming("Face", to: "Facial", in: ["Face", "Brows", "Facial"])
        #expect(merged == ["Facial", "Brows"])
    }

    @Test("A deleted category leaves the list")
    func removes() {
        #expect(ServiceCategoryChoice.removing("FACIAL", from: ["Facial", "Brows"]) == ["Brows"])
    }

    @Test("The form follows a rename or a deletion only when it was in that category")
    func formFollows() {
        #expect(ServiceCategoryChoice.current("facial", after: "Facial", becomes: "Skin") == "Skin")
        #expect(ServiceCategoryChoice.current("Facial", after: "Facial", becomes: "").isEmpty, "deleted: no category")
        #expect(ServiceCategoryChoice.current("Brows", after: "Facial", becomes: "") == "Brows")
    }
}
