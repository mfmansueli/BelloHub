//
//  MoreViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("MoreViewModel")
@MainActor
struct MoreViewModelTests {
    @Test("With no repository the services stay unknown, so the Services row shows no count")
    func noRepository() async {
        let model = MoreViewModel()
        await model.load(nil)
        #expect(model.services == nil)
    }

    @Test("Her services are read once, for the Services row's count")
    func readsServices() async throws {
        let repository = FakeAgendaRepository()
        try await repository.inner.save([Service(name: "Peel", durationMinutes: 30, aftercareTemplate: nil)])
        let model = MoreViewModel()
        await model.load(repository)
        #expect(model.services?.map(\.name) == ["Peel"])
    }
}
