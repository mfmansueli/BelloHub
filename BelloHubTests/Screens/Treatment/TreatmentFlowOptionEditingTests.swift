//
//  TreatmentFlowOptionEditingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete of her own options on the visit form's lists (owner, 2026-11-28): each goes where the option is
/// kept, through the same call as its own screen, and this visit's answer follows.
@MainActor
@Suite("TreatmentFlowViewModel (option editing)", .serialized)
struct TreatmentFlowOptionEditingTests {
    private func makeChoiceSetting(_ options: [String]) -> RecordFieldSetting {
        RecordFieldSetting(
            profession: .esthetician, key: RecordFieldSetting.customKeyPrefix + "peel", customName: "Peel depth",
            isOn: true, kind: .choice, options: options
        )
    }

    /// Saves `settings` as her template and builds the form's fields again, as the screen does when it changes.
    private func useTemplate(_ settings: [RecordFieldSetting], in world: TreatmentFlowWorld) async throws {
        try await world.model.profile.saveTemplate(
            RecordTemplate(fields: settings, updatedAt: TestClock.now)
        )
        world.model.buildFieldsKeepingAnswers()
    }

    private func field(_ key: String, in world: TreatmentFlowWorld) throws -> TreatmentFormField {
        try #require(world.model.fields.first { $0.key == key })
    }

    // MARK: - Products

    @Test("A product deleted from her list, as Products does, leaves this visit's products; a rename follows")
    func productDeleted() async throws {
        let retinol = Product(name: "Retinol", position: 0)
        let serum = Product(name: "Serum", position: 1)
        let world = try await TreatmentFlowWorld.make(seed: { repository, _ in
            try await repository.save([retinol, serum])
        })
        let products = TreatmentFormField(key: "products", name: "Products", input: .products, role: .products)
        #expect(world.model.optionOwners(for: products)[OptionNameRules.key("Retinol")] == .product(retinol))
        world.model.set("Retinol\nSerum\nSunscreen", for: products.key)

        let list = ProductsViewModel(repository: world.repository, toasts: nil)
        await list.loadAsync()
        #expect(await list.delete(retinol))
        var renamed = serum
        renamed.name = "Hydrating serum"
        try await world.repository.save(renamed)
        await world.model.refreshProducts(fieldKey: products.key)

        #expect(world.model.draft.value(for: products.key) == "Hydrating serum\nSunscreen")
        #expect(world.model.productNames == ["Hydrating serum"])
        #expect(world.model.optionOwners(for: products)[OptionNameRules.key("Retinol")] == nil)
    }

    // MARK: - Saved words

    @Test("A saved aftercare word deleted from its list, as What to record does, takes its line out of this visit")
    func savedWordDeleted() async throws {
        let world = try await TreatmentFlowWorld.make()
        let options = OptionCatalogService(vault: VaultService(repository: world.repository), now: { TestClock.now })
        let drainage = try await options.add("Lymphatic drainage", to: .aftercare)
        let model = TreatmentFlowViewModel(
            request: TreatmentFlowRequest(clientID: world.client.id), repository: world.repository,
            profile: world.model.profile, options: options,
            names: .init(serviceFallback: "Treatment", notes: "Observations", recommendation: "Recommendation"),
            autosaveDelay: .zero, now: { TestClock.now }
        )
        await model.load()
        let technique = TreatmentFormField(
            key: TreatmentFormField.aftercareKey, name: "Aftercare", input: .text, role: .aftercare
        )
        #expect(model.optionOwners(for: technique)[OptionNameRules.key(drainage.name)] == .saved(drainage))
        model.set("Lymphatic drainage\nSlow pressure", for: technique.key)

        #expect(await SavedWordsViewModel(options: options).deleteAsync(drainage.id))
        model.optionDeleted(drainage.name, field: technique)

        #expect(model.draft.value(for: technique.key) == "Slow pressure")
        #expect(model.quickTags(for: technique).isEmpty)
    }

    @Test("A new word is used for this visit only; Save to suggestions, once, keeps it in the thing's list (MR-C16)")
    func newWordOfferedOnce() async throws {
        let world = try await TreatmentFlowWorld.make()
        let options = OptionCatalogService(vault: VaultService(repository: world.repository), now: { TestClock.now })
        let model = TreatmentFlowViewModel(
            request: TreatmentFlowRequest(clientID: world.client.id), repository: world.repository,
            profile: world.model.profile, options: options,
            names: .init(serviceFallback: "Treatment", notes: "Observations", recommendation: "Recommendation"),
            autosaveDelay: .zero, now: { TestClock.now }
        )
        await model.load()
        let aftercare = TreatmentFormField(
            key: TreatmentFormField.aftercareKey, name: "Aftercare", input: .text, role: .aftercare
        )
        model.addTag("Ice for ten minutes", save: false, field: aftercare)

        #expect(model.draft.value(for: aftercare.key) == "Ice for ten minutes")
        #expect(model.offeredSuggestion == OfferedSuggestion(fieldKey: aftercare.key, word: "Ice for ten minutes"))
        #expect(options.names(in: .aftercare).isEmpty)
        #expect(model.quickTags(for: aftercare).first == "Ice for ten minutes", "this visit's word leads its list")

        model.saveOfferedSuggestion()

        #expect(model.offeredSuggestion == nil)
        #expect(await Wait.untilMain { options.names(in: .aftercare) == ["Ice for ten minutes"] })
    }

    // MARK: - Her template

    @Test("A quick answer deleted from the list leaves her template, as the Options sheet does, and this visit")
    func answerDeleted() async throws {
        let probe = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: probe)
        let key = "esthetician.skinCondition"
        let setting = RecordFieldSetting(
            profession: .esthetician, key: key, isOn: true, options: ["Oily", "Dry", "Couperose"]
        )
        try await useTemplate([setting], in: world)
        let skin = try field(key, in: world)
        #expect(world.model.optionOwners(for: skin)[OptionNameRules.key("Dry")] == .answer(setting))
        world.model.set("Oily\nDry", for: key)

        #expect(await world.model.deleteAnswer("Dry", field: skin))

        #expect(world.model.profile.template?.fields.first { $0.key == key }?.options == ["Oily", "Couperose"])
        #expect(try field(key, in: world).tags == ["Oily", "Couperose"])
        #expect(world.model.draft.value(for: key) == "Oily")
        #expect(probe.lines.contains(TreatmentToast.optionDeleted))
    }

    @Test("A choice of her own field deleted from the list leaves the field and unticks it on this visit")
    func choiceDeleted() async throws {
        let world = try await TreatmentFlowWorld.make()
        let setting = makeChoiceSetting(["Light", "Medium", "Deep"])
        try await useTemplate([setting], in: world)
        let peel = try field(setting.key, in: world)
        #expect(world.model.optionOwners(for: peel)[OptionNameRules.key("Deep")] == .choice(setting))
        world.model.set("Deep", for: setting.key)

        #expect(await world.model.deleteChoice("Deep", field: peel))

        #expect(world.model.profile.template?.fields.first { $0.key == setting.key }?.options == ["Light", "Medium"])
        #expect(try field(setting.key, in: world).input == .choice(["Light", "Medium"]))
        #expect(world.model.draft.value(for: setting.key).isEmpty)
    }

    @Test("A choice field keeps two choices: deleting one of the last two is refused and says why")
    func choiceKeepsTwo() async throws {
        let probe = ToastProbe()
        let world = try await TreatmentFlowWorld.make(toasts: probe)
        let setting = makeChoiceSetting(["Light", "Deep"])
        try await useTemplate([setting], in: world)
        let peel = try field(setting.key, in: world)
        world.model.set("Deep", for: setting.key)

        #expect(await world.model.deleteChoice("Deep", field: peel) == false)

        #expect(world.model.profile.template?.fields.first { $0.key == setting.key }?.options == ["Light", "Deep"])
        #expect(world.model.draft.value(for: setting.key) == "Deep")
        #expect(probe.current?.message == TreatmentToast.optionKeepsTwo)
        #expect(probe.current?.kind == .problem)
    }

    @Test("The profession's reactions and a word written on this record only offer neither Edit nor Delete")
    func notHers() async throws {
        let world = try await TreatmentFlowWorld.make()
        var reaction = TreatmentFormField(
            key: TreatmentFormField.reactionKey, name: "Reaction", input: .text, role: .reaction
        )
        reaction.tags = ["Mild redness"]
        world.model.set("Mild redness\nItching", for: reaction.key)

        #expect(world.model.optionOwners(for: reaction).isEmpty)
    }
}
