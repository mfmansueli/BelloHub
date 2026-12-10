//
//  ServicesViewModelOrderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The blocks of the Services list, the order of her categories (D182) and packages (D184) through the ViewModel:
/// every change is shown only once the vault or her profile confirms it.
@MainActor
@Suite("ServicesViewModel order and packages")
struct ServicesViewModelOrderTests {
    private let english = Locale(identifier: "en_US")

    private func makeService(_ name: String, _ category: String, position: Int) -> Service {
        Service(name: name, category: category, durationMinutes: 60, position: position)
    }

    private struct Loaded {
        let model: ServicesViewModel
        let repository: FakeCatalogRepository
        let store: FakeCategoryOrderStore
    }

    private func makeLoaded(
        order: [String]? = nil
    ) async -> Loaded {
        let repository = FakeCatalogRepository()
        await repository.seed(services: [
            makeService("Glow", "Face", position: 0), makeService("Drain", "Body", position: 1),
            makeService("Peel", "Face", position: 2)
        ])
        let store = FakeCategoryOrderStore(order: order)
        let model = ServicesViewModel(repository: repository, locale: english, categoryStore: store)
        await model.loadAsync()
        return Loaded(model: model, repository: repository, store: store)
    }

    @Test("The blocks follow her order")
    func blocks() async {
        let loaded = await makeLoaded(order: ["Body"])
        let model = loaded.model
        #expect(model.blocks.map(\.categoryName) == ["Body", "Face"])
    }

    @Test("Moving a category stores the new order on her profile")
    func moveCategory() async {
        let loaded = await makeLoaded()
        let model = loaded.model
        let store = loaded.store
        await model.moveCategoryAsync("Body", by: -1)
        #expect(store.categoryOrder == ["Body", "Face"])
        #expect(model.blocks.map(\.categoryName) == ["Body", "Face"])
    }

    @Test("The block menu says when a category can move")
    func canMove() async {
        let model = await makeLoaded().model
        #expect(!model.canMoveCategory("Face", by: -1))
        #expect(model.canMoveCategory("Face", by: 1))
        #expect(!model.canMoveCategory("Body", by: 1))
    }

    @Test("A new category waits for its first service at the end, as an empty block")
    func addCategory() async {
        let loaded = await makeLoaded()
        let model = loaded.model
        let store = loaded.store
        let added = await model.addCategory(" Nails ")
        #expect(added == "Nails")
        #expect(model.categories == ["Face", "Body", "Nails"])
        #expect(model.serviceCount(in: "Nails") == 0)
        #expect(store.categoryOrder == ["Face", "Body", "Nails"])
        #expect(model.sections.last == .emptyCategory("Nails"))
        #expect(await model.addCategory("nails") == nil)
    }

    @Test("An order that cannot be stored stays as it was")
    func failedOrder() async {
        let loaded = await makeLoaded()
        let model = loaded.model
        let store = loaded.store
        store.failsSaving = true
        await model.moveCategoryAsync("Body", by: -1)
        #expect(model.categories == ["Face", "Body"])
        #expect(model.saveErrorMessage != nil)
    }

    @Test("Renaming and deleting a category keep the order in step")
    func renameAndDelete() async {
        let loaded = await makeLoaded(order: ["Body", "Face"])
        let model = loaded.model
        let store = loaded.store
        await model.renameCategory("Face", to: "Skin")
        #expect(store.categoryOrder == ["Body", "Skin"])
        await model.deleteCategory("Body")
        #expect(store.categoryOrder == ["Skin"])
    }

    @Test("A drag inside a block writes the new positions")
    func moveInBlock() async throws {
        let loaded = await makeLoaded()
        let model = loaded.model
        let repository = loaded.repository
        let face = try #require(model.blocks.first)
        await model.moveAsync(in: face, from: [1], to: 0)
        #expect(model.blocks.first?.services.map(\.name) == ["Peel", "Glow"])
        let stored = await repository.storedServices().sorted { $0.position < $1.position }
        #expect(stored.map(\.name) == ["Peel", "Glow", "Drain"])
    }

    @Test("A saved package shows in the last block")
    func savePackage() async throws {
        let loaded = await makeLoaded()
        let model = loaded.model
        var draft = PackageDraft()
        draft.serviceID = try #require(model.services.first { $0.name == "Drain" }?.id)
        draft.priceText = "1200"
        #expect(await model.savePackage(draft, editing: nil))
        #expect(model.blocks.last?.kind == .packages)
        #expect(model.blocks.last?.services.first?.package?.sessions == 10)
    }
}
