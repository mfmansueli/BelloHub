//
//  ConsentEditorViewModelPaperTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D226, F5a and F5c: a new consent brings its words from paper; the words to check are fixed or kept by her.
@MainActor
@Suite("ConsentEditorViewModel paper")
struct ConsentEditorViewModelPaperTests {
    private func makeModel(
        reader: FakeFormTextReader? = FakeFormTextReader(lines: []), form: CustomForm? = nil
    ) -> ConsentEditorViewModel {
        let forms = FormsService(repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: true) })
        let paper = FormReadText(layout: ScriptedFormTextReader.consentLayout, pageCount: 1)
        reader?.result = .success(paper)
        return ConsentEditorViewModel(
            form: form ?? ConsentEditorRules.blank(now: formsNow, rule: .off), rule: .off, forms: forms,
            reader: reader
        )
    }

    @Test("Scan paper and From a file are offered on a new consent with no words, and read the paper into it")
    func readsPaper() async throws {
        let viewModel = makeModel()
        #expect(viewModel.canReadPaper)
        await viewModel.readPaperAsync(.success(.images([])))
        #expect(viewModel.title == "Consent for a skin cleansing")
        #expect(viewModel.text.hasPrefix("I declare that I was told about the skin cleansing"))
        #expect(!viewModel.canReadPaper, "her words are never replaced")
        let marks = try #require(viewModel.paper?.marks)
        #expect(marks.map(\.kind) == [.signature, .initials, .date])
        #expect(viewModel.wordsToCheck.map(\.word) == ["rednes"])
        #expect(!makeModel(reader: nil).canReadPaper, "without a reader there are no paper buttons")
    }

    @Test("A fix changes only that word; Keep leaves it; either way it is no longer to check")
    func fixAndKeep() async throws {
        let viewModel = makeModel()
        await viewModel.readPaperAsync(.success(.images([])))
        let word = try #require(viewModel.wordsToCheck.first)
        viewModel.fix(word, with: "redness")
        #expect(viewModel.text.contains("passing redness.") && !viewModel.text.contains("rednes."))
        #expect(viewModel.wordsToCheck.isEmpty)

        let kept = makeModel()
        await kept.readPaperAsync(.success(.images([])))
        let before = kept.text
        try kept.keep(#require(kept.wordsToCheck.first))
        #expect(kept.text == before && kept.wordsToCheck.isEmpty)
    }

    @Test("A paper that cannot be opened says why and keeps the empty text")
    func failure() async {
        let viewModel = makeModel()
        await viewModel.readPaperAsync(.failure(.unreadable))
        #expect(viewModel.paperError == .unreadable && viewModel.text.isEmpty && viewModel.paper == nil)
    }
}
