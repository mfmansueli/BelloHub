//
//  TreatmentOptionEditsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete on the visit form's lists (owner, 2026-11-28): who keeps each option, and how this visit's answer
/// follows a delete or a rename.
@Suite("TreatmentOptionEdits")
struct TreatmentOptionEditsTests {
    private func makeField(_ input: TreatmentFormField.Input, key: String = "field", tags: [String] = [])
        -> TreatmentFormField {
        var field = TreatmentFormField(key: key, name: "Field", input: input, role: .generic)
        field.tags = tags
        return field
    }

    private func makeOption(_ name: String) -> SavedOption {
        SavedOption(context: .technique, name: name, createdAt: TestClock.now)
    }

    // MARK: - Owners

    @Test("On the products row only her products are hers; the profession's actives offer neither")
    func productOwners() {
        let retinol = Product(name: "Retinol")
        let owners = TreatmentOptionEdits.owners(
            of: makeField(.products, tags: ["Vitamin C"]), products: [retinol], setting: nil, saved: []
        )
        #expect(owners == [OptionNameRules.key("Retinol"): .product(retinol)])
    }

    @Test("A choice field's choices are hers only when she made the field")
    func choiceOwners() {
        let own = RecordFieldSetting(
            profession: .esthetician, key: "custom-1", customName: "Peel", isOn: true, kind: .choice,
            options: ["Light", "Deep"]
        )
        let catalog = RecordFieldSetting(profession: .esthetician, key: "esthetician.peel", isOn: true, kind: .choice)
        let field = makeField(.choice(["Light", "Deep"]))

        let mine = TreatmentOptionEdits.owners(of: field, products: [], setting: own, saved: [])
        #expect(mine[OptionNameRules.key("deep")] == .choice(own) && mine.count == 2)
        #expect(TreatmentOptionEdits.owners(of: field, products: [], setting: catalog, saved: []).isEmpty)
    }

    @Test("A written field's answers belong to her template, then her saved words; the first owner of a name wins")
    func textOwners() {
        let setting = RecordFieldSetting(profession: .esthetician, key: "esthetician.technique", isOn: true)
        let peel = makeOption("peel")
        let mask = makeOption("Mask")
        let field = makeField(.text, key: setting.key, tags: ["Peel", "Steam"])

        let owners = TreatmentOptionEdits.owners(of: field, products: [], setting: setting, saved: [peel, mask])

        #expect(owners[OptionNameRules.key("Peel")] == .answer(setting))
        #expect(owners[OptionNameRules.key("Steam")] == .answer(setting))
        #expect(owners[OptionNameRules.key("Mask")] == .saved(mask))
        let outside = TreatmentOptionEdits.owners(of: field, products: [], setting: nil, saved: [mask])
        #expect(outside == [OptionNameRules.key("Mask"): .saved(mask)], "not in her template: only her saved words")
    }

    @Test("Numbers and yes/no have nothing to edit")
    func noOwners() {
        let retinol = Product(name: "Retinol")
        #expect(TreatmentOptionEdits.owners(
            of: makeField(.yesNo), products: [retinol], setting: nil, saved: [makeOption("Peel")]
        ).isEmpty)
    }

    // MARK: - The answer

    @Test("A deleted option leaves the answer: the item of a list, the single choice, the line of a written field")
    func removing() {
        #expect(TreatmentOptionEdits.removing("retinol", from: "Retinol\nVitamin C", input: .products) == "Vitamin C")
        #expect(TreatmentOptionEdits.removing("Deep", from: "Light\nDeep", input: .multiChoice([])) == "Light")
        #expect(TreatmentOptionEdits.removing("Deep", from: "deep", input: .choice([])) == "")
        #expect(TreatmentOptionEdits.removing("Deep", from: "Light", input: .choice([])) == "Light")
        #expect(TreatmentOptionEdits.removing("Peel", from: "Steam\npeel\nMy own words", input: .text)
            == "Steam\nMy own words")
    }

    @Test("A renamed option is renamed where it stands; when the new name is already there, the old one goes")
    func renaming() {
        #expect(TreatmentOptionEdits.renaming("Retinl", to: "Retinol", in: "Retinl\nVitamin C", input: .products)
            == "Retinol\nVitamin C")
        #expect(TreatmentOptionEdits.renaming("Peel", to: "Gentle peel", in: "peel", input: .choice([]))
            == "Gentle peel")
        #expect(TreatmentOptionEdits.renaming("Peel", to: "Mask", in: "Peel\nMask", input: .text) == "Mask")
    }

    @Test("The products answer follows her list by product: a deleted one leaves it, a renamed one is renamed")
    func followingProducts() {
        let retinol = Product(name: "Retinl")
        let serum = Product(name: "Serum")
        var fixed = retinol
        fixed.name = "Retinol"

        let value = TreatmentOptionEdits.following(
            products: [retinol, serum], to: [fixed], in: "Retinl\nSerum\nSunscreen"
        )

        #expect(value == "Retinol\nSunscreen", "Sunscreen was written on this record only and stays")
    }
}
