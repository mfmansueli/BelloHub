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

    @Test("Fill in here asks who it is for, free without Pro")
    func fillHere() {
        let viewModel = makeViewModel()
        viewModel.fillHere()
        #expect(viewModel.host.fillsHealthHere && viewModel.host.proReason == nil)
    }

    @Test("See it as the client does opens her health form's questions, with no earlier answers")
    func preview() async {
        let viewModel = makeViewModel()
        #expect(!viewModel.canPreview)
        await viewModel.load()
        #expect(viewModel.canPreview)
        viewModel.preview(title: "Health form", noneLabel: "None")
        let form = try? #require(viewModel.host.tested)
        #expect(form?.title == "Health form" && !(form?.questions.isEmpty ?? true))
    }

    @Test("Without the vault there is nothing to preview")
    func noPreviewWithoutVault() async {
        let viewModel = makeViewModel(health: nil)
        await viewModel.load()
        viewModel.preview(title: "Health form", noneLabel: "None")
        #expect(!viewModel.canPreview && viewModel.host.tested == nil)
    }

    @Test("Questions you ask pushes the topics screen")
    func openQuestions() {
        let viewModel = makeViewModel()
        viewModel.openQuestions()
        #expect(viewModel.host.route == .health)
    }
}
