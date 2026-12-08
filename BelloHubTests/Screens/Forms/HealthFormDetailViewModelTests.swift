//
//  HealthFormDetailViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("HealthFormDetailViewModel")
struct HealthFormDetailViewModelTests {
    private func makeViewModel(
        health: (any HealthRepository)? = InMemoryClientRecordRepository()
    ) -> HealthFormDetailViewModel {
        HealthFormDetailViewModel(
            forms: FormsService(
                repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: false) }, now: { formsNow }
            ),
            health: health, professions: { [] }, localization: .en, now: { formsNow }
        )
    }

    @Test("Loading reads the version she asks today; a first read stores version 1")
    func loadsTheVersion() async {
        let viewModel = makeViewModel()
        #expect(viewModel.version == nil && !viewModel.hasLoaded)
        await viewModel.load()
        #expect(viewModel.version == 1 && viewModel.hasLoaded && !viewModel.isLoading)
    }

    @Test("Without the vault the line has no version and the screen still loads")
    func noVault() async {
        let viewModel = makeViewModel(health: nil)
        await viewModel.load()
        #expect(viewModel.version == nil && viewModel.hasLoaded)
    }

    @Test("Send opens the send sheet on the health form, free without Pro")
    func send() {
        let viewModel = makeViewModel()
        viewModel.send()
        #expect(viewModel.host.sending?.formID == nil && viewModel.host.proReason == nil)
    }

    @Test("Questions you ask pushes the topics screen")
    func openQuestions() {
        let viewModel = makeViewModel()
        viewModel.openQuestions()
        #expect(viewModel.host.route == .health)
    }
}
