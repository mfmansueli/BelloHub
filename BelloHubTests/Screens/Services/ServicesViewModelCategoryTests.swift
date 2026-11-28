//
//  ServicesViewModelCategoryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Renaming and deleting her service categories (PICK-2): every service in the category is rewritten in one write,
/// and only once the vault confirms.
@MainActor
@Suite("ServicesViewModel categories")
struct ServicesViewModelCategoryTests {
    private let english = Locale(identifier: "en_US")

    private func makeService(_ name: String, category: String, position: Int) -> Service {
        Service(name: name, category: category, durationMinutes: 60, position: position)
    }

    /// Glow and Peel in Facial, Lift in Brows.
    private func makeLoaded(toasts: ToastService? = nil) async -> (ServicesViewModel, FakeCatalogRepository) {
        let repository = FakeCatalogRepository()
        await repository.seed(services: [
            makeService("Glow", category: "Facial", position: 0), makeService("Peel", category: "facial", position: 1),
            makeService("Lift", category: "Brows", position: 2)
        ])
        let model = ServicesViewModel(repository: repository, locale: english, toasts: toasts)
        await model.loadAsync()
        return (model, repository)
    }

    @Test("Her categories and how many services each has")
    func categories() async {
        let (model, _) = await makeLoaded()
        #expect(model.categories == ["Facial", "Brows"])
        #expect(model.serviceCount(in: "Facial") == 2 && model.serviceCount(in: "Brows") == 1)
    }

    @Test("A rename updates every service using it, in one write")
    func rename() async {
        let (model, repository) = await makeLoaded()

        let name = await model.renameCategory("Facial", to: " Skin ")

        #expect(name == "Skin")
        #expect(model.categories == ["Skin", "Brows"])
        let stored = await repository.storedServices()
        #expect(stored.map(\.category) == ["Skin", "Skin", "Brows"])
        #expect(await repository.bulkWriteCount == 1)
    }

    @Test("A rename onto another category joins the two")
    func renameMerges() async {
        let (model, repository) = await makeLoaded()

        let name = await model.renameCategory("Brows", to: "FACIAL")

        #expect(name == "Facial")
        #expect(model.categories == ["Facial"])
        #expect(await repository.storedServices().last?.category == "Facial")
    }

    @Test("A category only the form knows is renamed without a write")
    func renameUnsaved() async {
        let (model, repository) = await makeLoaded()

        let name = await model.renameCategory("Nails", to: "Hands", among: ["Facial", "Brows", "Nails"])

        #expect(name == "Hands")
        #expect(await repository.writeCount == 0)
    }

    @Test("Deleting a category in use moves its services to no category and keeps the services")
    func delete() async {
        let probe = SettingsToastProbe()
        let (model, repository) = await makeLoaded(toasts: probe.service)

        let deleted = await model.deleteCategory("Facial")

        #expect(deleted)
        #expect(model.services.count == 3 && model.categories == ["Brows"])
        #expect(await repository.storedServices().map(\.category) == ["", "", "Brows"])
        #expect(probe.message == ServicesToast.categoryDeleted.message && probe.actionTitle == nil)
    }

    @Test("A failed write keeps every category as it was and says so")
    func failure() async {
        let (model, repository) = await makeLoaded()
        await repository.setFailsWrites(true)

        let renamed = await model.renameCategory("Facial", to: "Skin")
        let deleted = await model.deleteCategory("Brows")

        #expect(renamed == nil && !deleted)
        #expect(model.categories == ["Facial", "Brows"] && model.saveErrorMessage != nil)
    }
}
