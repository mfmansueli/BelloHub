//
//  FormsLibraryViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormsLibraryViewModel")
struct FormsLibraryViewModelTests {
    private func makeViewModel(
        hasPro: Bool, repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository()
    ) -> FormsLibraryViewModel {
        let forms = FormsService(
            repository: repository, access: { FormsAccess(hasPro: hasPro) }, now: { formsNow }
        )
        return FormsLibraryViewModel(forms: forms, professions: { [.esthetician] }, localization: .en)
    }

    @Test("Create opens the New form sheet with Pro and the Pro sheet without")
    func create() {
        let pro = makeViewModel(hasPro: true)
        pro.create()
        #expect(pro.showsNewForm && !pro.showsPro)
        let free = makeViewModel(hasPro: false)
        free.create()
        #expect(free.showsPro && !free.showsNewForm)
    }

    @Test("Use makes her own copy of a template in the builder; without Pro it opens the Pro sheet")
    func useTemplate() throws {
        let pro = makeViewModel(hasPro: true)
        let template = try #require(pro.templates.first)
        pro.use(template)
        #expect(pro.builder?.draft.templateKey == template.key)
        #expect(pro.builder?.draft.formID != template.form.formID)
        let free = makeViewModel(hasPro: false)
        free.use(template)
        #expect(free.builder == nil && free.showsPro)
    }

    @Test("What she picks in the New form sheet opens once the sheet has gone")
    func pickThenOpen() {
        let viewModel = makeViewModel(hasPro: true)
        viewModel.create()
        viewModel.pick(nil)
        #expect(!viewModel.showsNewForm)
        #expect(viewModel.builder == nil)
        viewModel.newFormSheetDismissed()
        #expect(viewModel.builder?.draft.questions.isEmpty == true)
        viewModel.builder = nil
        viewModel.newFormSheetDismissed()
        #expect(viewModel.builder == nil)
    }

    @Test("Her forms load and stay open without Pro")
    func loadsWithoutPro() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm())
        let viewModel = makeViewModel(hasPro: false, repository: repository)
        await viewModel.load()
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.yours.map(\.formID) == [makeID(1)])
        let form = try #require(viewModel.yours.first)
        viewModel.open(form)
        #expect(viewModel.builder?.draft.formID == makeID(1))
    }
}
