//
//  FormAnswersViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormAnswersViewModel")
struct FormAnswersViewModelTests {
    private let repository = InMemoryClientRecordRepository()

    private func makeViewModel(isOpen: Bool = true, filter: FormAnswersViewModel.Filter = .toSee) async throws
        -> (FormAnswersViewModel, FormResponseService) {
        let forms = FormsService(repository: repository, now: { formsNow })
        try await forms.load()
        let responses = FormResponseService(source: { [repository] in isOpen ? repository : nil }, now: { formsNow })
        let viewModel = FormAnswersViewModel(
            formID: makeID(1), forms: forms, responses: responses, clients: repository, filter: filter
        )
        return (viewModel, responses)
    }

    @Test("Each answer says who, when and the points of its own version; the new ones are told apart")
    func rows() async throws {
        let ana = makeClient(name: "Ana")
        _ = try await repository.save(ana)
        try await repository.save(makeSkinForm())
        _ = await repository.importFormResponse(makeAnswer(reviewedAnswers, clientID: ana.id))
        _ = await repository.importFormResponse(makeAnswer(earlierAnswers, clientID: ana.id, reviewedAt: formsNow))
        let (viewModel, _) = try await makeViewModel()
        #expect(viewModel.count(.all) == nil, "not read yet is not zero")
        await viewModel.load()
        #expect(viewModel.shown.map(\.clientName) == ["Ana"])
        #expect(viewModel.shown.first?.points == [FormAnswerRow.Points(points: 7, maxPoints: 8)])
        #expect(viewModel.count(.toSee) == 1 && viewModel.count(.all) == 2)
        viewModel.filter = .all
        #expect(viewModel.shown.count == 2)
    }

    @Test("Opening the list marks nothing as seen")
    func readingChangesNothing() async throws {
        try await repository.save(makeSkinForm())
        _ = await repository.importFormResponse(makeFormResponse())
        let (viewModel, _) = try await makeViewModel()
        await viewModel.load()
        viewModel.filter = .all
        #expect(await repository.newFormResponses().count == 1)
    }

    @Test("Answers that could not be read say so and count nothing")
    func failure() async throws {
        let (viewModel, _) = try await makeViewModel(isOpen: false)
        await viewModel.load()
        #expect(viewModel.loadFailed && viewModel.count(.all) == nil)
    }

    @Test("A review made anywhere changes the revision, so the list reads again")
    func revision() async throws {
        try await repository.save(makeSkinForm())
        let response = makeFormResponse()
        _ = await repository.importFormResponse(response)
        let (viewModel, responses) = try await makeViewModel()
        await viewModel.load()
        let before = viewModel.revision
        _ = try await responses.review(response, note: "", decision: .historyOnly)
        #expect(viewModel.revision != before)
        await viewModel.load()
        #expect(viewModel.shown.isEmpty && viewModel.count(.all) == 1)
    }

    @Test("A form without points, or whose version is gone, has no points to show")
    func noPoints() {
        var plain = makeSkinForm()
        plain.scoresPoints = false
        #expect(FormAnswerRow.make(makeAnswer(reviewedAnswers), clientName: nil, form: plain).points.isEmpty)
        #expect(FormAnswerRow.make(makeAnswer(reviewedAnswers), clientName: nil, form: nil).points.isEmpty)
    }
}
