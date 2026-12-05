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
    private let repository = InMemoryClientRecordRepository()

    private func makeViewModel(
        hasPro: Bool = true, isKnown: Bool = true, responses: FormResponseService? = nil,
        clients: (any ClientRepository)? = nil, toasts: ToastService? = nil
    ) -> FormsLibraryViewModel {
        let forms = FormsService(
            repository: repository, access: { FormsAccess(hasPro: hasPro, isKnown: isKnown) }, now: { formsNow }
        )
        return FormsLibraryViewModel(
            forms: forms, professions: { [.esthetician] }, localization: .en, responses: responses,
            clients: clients, toasts: toasts
        )
    }

    @Test("Her forms, drafts and archived ones are told apart, with or without Pro")
    func loads() async throws {
        try await repository.save(makeSkinForm())
        let old = CustomForm(formID: makeID(2), title: "Old", questions: [makeQuestion(10)], createdAt: formsNow)
        try await repository.save(CustomFormRules.archived(old, at: formsNow))
        await repository.save(makeDraft(makeID(90), title: "Half done"))
        let viewModel = makeViewModel(hasPro: false)
        await viewModel.load()
        #expect(viewModel.errorMessage == nil)
        #expect(viewModel.yours.map(\.formID) == [makeID(1)])
        #expect(viewModel.drafts.map(\.id) == [makeID(90)])
        #expect(viewModel.archivedCount == 1 && !viewModel.isEmpty)
        #expect(viewModel.planEnded)
    }

    @Test("Not read yet is not empty: the templates of a first visit show only once she is known to have no form")
    func emptyOnlyOnceRead() async {
        let viewModel = makeViewModel()
        #expect(viewModel.isLoading && !viewModel.isEmpty)
        await viewModel.load()
        #expect(!viewModel.isLoading && viewModel.isEmpty)
    }

    @Test("A first reading that fails says so and is not an empty library")
    func firstReadingFails() async {
        let viewModel = FormsLibraryViewModel(
            forms: FormsService(vault: VaultService(repository: nil), subscription: makeSubscriptionService()),
            professions: { [.esthetician] }, localization: .en
        )
        await viewModel.load()
        #expect(viewModel.errorMessage != nil && !viewModel.isEmpty && !viewModel.isLoading)
    }

    @Test("Holding a form offers no Delete while its links are not known")
    func noDelete() async throws {
        try await repository.save(makeSkinForm())
        let viewModel = makeViewModel(responses: FormResponseService(
            source: { [repository] in repository }, now: { formsNow }
        ))
        await viewModel.load()
        #expect(viewModel.actions(for: makeSkinForm()).delete == nil)
    }

    @Test("Only a long list has a search, over her forms and her drafts")
    func search() async throws {
        for number in 1...7 {
            try await repository.save(CustomForm(
                formID: makeID(number), title: "Skin \(number)", questions: [makeQuestion(10)], createdAt: formsNow
            ))
        }
        let few = makeViewModel()
        await few.load()
        few.query = "Skin 3"
        #expect(!few.showsSearch && few.shownForms.count == 7, "a search that cannot be seen filters nothing")

        await repository.save(makeDraft(makeID(90), title: "Lashes"))
        let viewModel = makeViewModel()
        await viewModel.load()
        #expect(viewModel.showsSearch && viewModel.shownForms.count == 7 && viewModel.shownDrafts.count == 1)
        viewModel.query = " skin 3 "
        #expect(viewModel.shownForms.map(\.formID) == [makeID(3)] && viewModel.shownDrafts.isEmpty)
        viewModel.query = "lash"
        #expect(viewModel.shownForms.isEmpty && viewModel.shownDrafts.map(\.id) == [makeID(90)])
        #expect(!viewModel.hasNoMatch)
        viewModel.query = "zzz"
        #expect(viewModel.hasNoMatch)
    }

    @Test("A plan not known yet is never said to have ended")
    func unknownPlan() async throws {
        try await repository.save(makeSkinForm())
        let viewModel = makeViewModel(hasPro: false, isKnown: false)
        await viewModel.load()
        #expect(!viewModel.planEnded)
    }

    @Test("A form opens its own page, never the builder")
    func opens() {
        let viewModel = makeViewModel()
        viewModel.open(makeSkinForm())
        #expect(viewModel.host.route == .page(formID: makeID(1)) && viewModel.host.builder == nil)
    }

    @Test("Counts that could not be read are unknown, and said once")
    func unknownCounts() async throws {
        try await repository.save(makeSkinForm())
        let responses = FormResponseService(source: { nil }, now: { formsNow })
        let viewModel = makeViewModel(responses: responses)
        await viewModel.load()
        #expect(viewModel.countsFailed)
        #expect(viewModel.responses(for: makeSkinForm()) == nil)
    }

    @Test("Archiving takes the form out of the list and keeps its versions and answers")
    func archives() async throws {
        try await repository.save(makeSkinForm(usedAt: formsNow))
        _ = await repository.importFormResponse(makeFormResponse())
        let viewModel = makeViewModel()
        await viewModel.load()
        await viewModel.archiveNow(makeSkinForm())
        #expect(viewModel.yours.isEmpty && viewModel.archivedCount == 1)
        #expect(await repository.customForms().count == 1)
        #expect(await repository.formResponses(for: makeID(500)).count == 1)
    }

    @Test("Archiving asks nothing and its toast brings the form back")
    func archiveUndo() async throws {
        try await repository.save(makeSkinForm())
        let toasts = ToastService()
        let viewModel = makeViewModel(toasts: toasts)
        await viewModel.load()
        await viewModel.archiveNow(makeSkinForm())
        let undo = try #require(toasts.current?.action)
        undo.perform()
        await Wait.untilMain { viewModel.yours.count == 1 }
        #expect(viewModel.yours.count == 1 && viewModel.archivedCount == 0)
    }

    @Test("To see has the newest answers that wait, with who answered and the points")
    func toSee() async throws {
        try await repository.save(makeSkinForm())
        _ = try await repository.save(makeClient(id: makeID(500), name: "Ana Costa"))
        _ = await repository.importFormResponse(makeAnswer(reviewedAnswers))
        _ = await repository.importFormResponse(makeAnswer(earlierAnswers, reviewedAt: formsNow))
        // A client who is no longer on this iPhone has no face.
        _ = await repository.importFormResponse(makeAnswer(reviewedAnswers, clientID: makeID(599)))
        let repository = repository
        let responses = FormResponseService(source: { repository }, now: { formsNow })
        let viewModel = makeViewModel(responses: responses, clients: repository)
        await viewModel.load()
        #expect(viewModel.waiting.map(\.clientName) == ["Ana Costa"])
        #expect(viewModel.waiting.first?.points == [.init(points: 7, maxPoints: 8)])
    }

    @Test("Discarding a draft removes only the draft")
    func discards() async throws {
        try await repository.save(makeSkinForm())
        await repository.save(makeDraft(makeID(90), title: "Half done"))
        let viewModel = makeViewModel()
        await viewModel.load()
        await viewModel.discardNow(try #require(viewModel.drafts.first))
        #expect(viewModel.drafts.isEmpty && viewModel.yours.count == 1)
        #expect(await repository.customFormDrafts().isEmpty)
    }

    private func makeDraft(_ id: UUID, title: String) -> CustomFormDraft {
        CustomFormDraft(
            form: CustomForm(formID: id, title: title, createdAt: formsNow), baseVersion: nil, openQuestion: nil,
            openIndicator: nil, updatedAt: formsNow
        )
    }
}
