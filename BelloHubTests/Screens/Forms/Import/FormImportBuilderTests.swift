//
//  FormImportBuilderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The import's build (D189; form import fidelity, C8, C10) with a fake model: the parser reads the whole document on
/// every iPhone; an available model is asked only about the flagged items, in chunks, and only changes their kind;
/// every availability branch, and every failure, keeps the parser's draft.
@MainActor
@Suite("FormImportBuilder")
struct FormImportBuilderTests {
    private let lines = [
        "SKIN FORM",
        "Name: ________",
        "Do you use acids on your skin? ( ) Yes ( ) No",
        "Treatments: ( ) Peeling ( ) Laser ( ) Microneedling",
        "Products you use at home:"
    ]
    private let locale = Locale(identifier: "en_US")

    private func read() -> FormReadText {
        FormReadText(lines: lines, pageCount: 1, fileName: "Skin form.pdf")
    }

    /// A draft as words, kinds and marks: each parse makes new question ids.
    private func shape(_ draft: FormImportDraft) -> [String] {
        draft.questions.map { "\($0.question.kind.rawValue) \($0.question.text) \($0.review?.rawValue ?? "-")" }
            + draft.leftOut.map { "out \($0.text)" }
    }

    @Test("Not available: the parser's draft, and the model is never asked", arguments: [
        FormDraftModelAvailability.deviceNotEligible, .turnedOff, .notReady, .languageNotSupported
    ])
    func unavailable(state: FormDraftModelAvailability) async {
        let model = FakeFormDraftModel(state) { _ in .one }
        let (draft, method) = await FormImportBuilder(model: model).draft(from: read(), locale: locale)
        #expect(method == .rule && model.calls == 0)
        #expect(shape(draft) == shape(FormLayoutParser.draft(from: read().layout)))
    }

    @Test("Available: only the flagged choice is asked, and its verdict sets one answer, without changing a word")
    func available() async throws {
        let parsed = FormLayoutParser.draft(from: read().layout)
        let flagged = try #require(parsed.questions.firstIndex { $0.review == .choiceKind })
        let model = FakeFormDraftModel(.available) { _ in .one }
        let (draft, method) = await FormImportBuilder(model: model).draft(from: read(), locale: locale)
        #expect(method == .intelligence && model.calls == 1)
        #expect(model.chunks.flatMap { $0 }.map(\.index) == [flagged])
        #expect(draft.questions[flagged].question.kind == .singleChoice)
        #expect(draft.questions[flagged].review == nil)
        #expect(draft.questions.map(\.question.text) == parsed.questions.map(\.question.text))
        #expect(draft.questions[flagged].question.options.map(\.text)
            == parsed.questions[flagged].question.options.map(\.text))
    }

    @Test("A model that fails, or decides nothing, leaves the parser's draft with its marks")
    func failures() async {
        let parsed = FormLayoutParser.draft(from: read().layout)
        let failing = FakeFormDraftModel(.available)
        failing.fails = true
        let (failedDraft, failed) = await FormImportBuilder(model: failing).draft(from: read(), locale: locale)
        #expect(failed == .rule && failing.calls == 1 && shape(failedDraft) == shape(parsed))

        let silent = FakeFormDraftModel(.available)
        let (silentDraft, undecided) = await FormImportBuilder(model: silent).draft(from: read(), locale: locale)
        #expect(undecided == .rule && shape(silentDraft) == shape(parsed))
    }

    @Test("The build says how far it is: building, then each chunk, ending at 100%")
    func progress() async {
        let model = FakeFormDraftModel(.available) { _ in .several }
        var steps: [FormImportProgress] = []
        _ = await FormImportBuilder(model: model).draft(from: read(), locale: locale) { steps.append($0) }
        #expect(steps.first?.stage == .building)
        #expect(steps.last == FormImportProgress(stage: .resolving, done: 1, total: 1))
        #expect(steps.map(\.fraction) == steps.map(\.fraction).sorted())
        #expect(steps.last?.percent == 100)
    }

    @Test("The door shows Apple Intelligence where the iPhone has it on, even before the model is ready")
    func showsIntelligence() {
        #expect(FormDraftModelAvailability.available.showsIntelligence)
        #expect(FormDraftModelAvailability.notReady.showsIntelligence)
        #expect(FormDraftModelAvailability.languageNotSupported.showsIntelligence)
        #expect(!FormDraftModelAvailability.deviceNotEligible.showsIntelligence)
        #expect(!FormDraftModelAvailability.turnedOff.showsIntelligence)
        #expect(FormDraftModelAvailability.allUsing == [.available])
    }
}

private extension FormDraftModelAvailability {
    static var allUsing: [FormDraftModelAvailability] {
        [.available, .deviceNotEligible, .turnedOff, .notReady, .languageNotSupported].filter(\.usesModel)
    }
}
