//
//  SetPricesViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Set prices saves every typed value at once and changes her services only after the store confirms (V4).
@MainActor
@Suite("SetPricesViewModel")
struct SetPricesViewModelTests {
    private let english = Locale(identifier: "en_US")

    private func makeModel(
        _ services: [Service], toasts: ToastService? = nil
    ) async -> (SetPricesViewModel, FakeCatalogRepository) {
        let repository = FakeCatalogRepository()
        await repository.seed(services: services)
        let model = SetPricesViewModel(repository: repository, locale: english, toasts: toasts)
        await model.loadAsync()
        return (model, repository)
    }

    private func suggestions() -> [Service] {
        ["Brows", "Henna", "Lamination"].enumerated().map { Service(name: $1, durationMinutes: 30, position: $0) }
    }

    @Test("It lists the services waiting for a value and saves the typed ones in one write")
    func savesTyped() async throws {
        let probe = SettingsToastProbe()
        let (model, repository) = await makeModel(suggestions(), toasts: probe.service)
        #expect(model.rows.map(\.serviceName) == ["Brows", "Henna", "Lamination"])
        #expect(!model.canSave)

        model.set("60", for: model.rows[0])
        model.set("75", for: model.rows[1])
        #expect(model.canSave)

        #expect(await model.saveAsync())

        let stored = await repository.storedServices()
        #expect(stored.map(\.priceAmount) == [60, 75, nil], "the empty row stays without a value")
        #expect(await repository.bulkWriteCount == 1)
        #expect(model.didSave)
        #expect(probe.message == "Prices saved")
    }

    @Test("Text that is not a number holds Save (V3)")
    func invalidHoldsSave() async {
        let (model, _) = await makeModel(suggestions())
        model.set("60", for: model.rows[0])
        model.set("1oo", for: model.rows[1])

        #expect(model.isInvalid(model.rows[1]) && !model.isInvalid(model.rows[0]))
        #expect(!model.canSave)
        #expect(!(await model.saveAsync()))
    }

    @Test("A failed write keeps the sheet and what she typed, and offers Try again")
    func failedWrite() async {
        let probe = SettingsToastProbe()
        let (model, repository) = await makeModel(suggestions(), toasts: probe.service)
        model.set("60", for: model.rows[0])
        await repository.setFailsWrites(true)

        #expect(!(await model.saveAsync()))

        #expect(!model.didSave)
        #expect(model.binding(for: model.rows[0]) == "60")
        #expect(probe.actionTitle == .tryAgain)
        #expect(await repository.storedServices().allSatisfy { $0.priceAmount == nil })
    }

    @Test("A read that fails says so; nothing to price says so too")
    func readStates() async {
        let repository = FakeCatalogRepository()
        await repository.setFailsReads(true)
        let failing = SetPricesViewModel(repository: repository, locale: english)
        await failing.loadAsync()
        #expect(failing.errorMessage != nil)

        let (done, _) = await makeModel([Service(name: "Brows", durationMinutes: 30, priceAmount: 60)])
        #expect(done.hasLoaded && done.rows.isEmpty)
    }
}
