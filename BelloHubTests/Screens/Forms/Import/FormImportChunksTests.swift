//
//  FormImportChunksTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What the on-device model is asked and what its answers may change (form import fidelity, C8): only flagged items,
/// in chunks under its budget, and only the verdict that answers what was asked.
@Suite("FormImportChunks")
struct FormImportChunksTests {
    private func item(_ text: String, kind: FormQuestionKind = .text, options: [String] = [],
                      review: FormImportReview? = nil, line: Int = 1) -> FormImportQuestion {
        FormImportQuestion(
            question: CustomFormQuestion(text: text, kind: kind, options: options.map { FormOption(text: $0) }),
            line: line, source: text, review: review
        )
    }

    private func makeDraft() -> FormImportDraft {
        FormImportDraft(title: "Skin", questions: [
            item("Skin type?", kind: .multipleChoice, options: ["Dry", "Oily"], review: .choiceKind, line: 1),
            item("Do you smoke?", kind: .yesNo, line: 2),
            item("Please answer in capitals.", review: .unclear, line: 3),
            item("Habits", review: .unclear, line: 4),
            item("Name", review: .alreadyKnown, line: 5)
        ], leftOut: [])
    }

    @Test("Only a choice of unknown kind and an unclear text line are asked; the rest is never sent")
    func checks() {
        let checks = FormImportChunks.checks(in: makeDraft())
        #expect(checks.map(\.index) == [0, 2, 3])
        #expect(checks.map(\.question) == [.oneOrSeveral, .whatIsIt, .whatIsIt])
        #expect(checks[0].options == ["Dry", "Oily"])
    }

    @Test("Chunks keep the order and stay under the budget; a huge item is cut to half of it")
    func chunks() {
        let small = (0..<40).map {
            FormDraftCheck(index: $0, question: .whatIsIt, text: String(repeating: "a", count: 80), options: [])
        }
        let huge = FormDraftCheck(
            index: 40, question: .whatIsIt, text: String(repeating: "b", count: 5_000), options: []
        )
        let chunks = FormImportChunks.chunks(small + [huge], budget: 1_000)
        #expect(chunks.flatMap { $0 }.map(\.index) == Array(0...40))
        #expect(chunks.allSatisfy { chunk in chunk.reduce(0) { $0 + $1.size } <= 1_000 })
        #expect(chunks.last?.last?.text.count == 500)
        #expect(FormImportChunks.chunks([]).isEmpty)
    }

    @Test("Verdicts set one or several, make a heading, or leave an instruction out; the words never change")
    func merged() {
        let draft = makeDraft()
        let checks = FormImportChunks.checks(in: draft)
        let merged = FormImportChunks.merged([
            FormDraftVerdict(index: 0, choice: .one),
            FormDraftVerdict(index: 2, choice: .instruction),
            FormDraftVerdict(index: 3, choice: .heading)
        ], into: draft, asked: checks)
        #expect(merged.questions.map(\.question.text) == ["Skin type?", "Do you smoke?", "Habits", "Name"])
        #expect(merged.questions.map(\.question.kind) == [.singleChoice, .yesNo, .section, .text])
        #expect(merged.questions.map(\.review) == [nil, nil, nil, .alreadyKnown])
        #expect(merged.leftOut.map(\.text) == ["Please answer in capitals."])
        #expect(merged.leftOut.map(\.reason) == [.notAQuestion])
    }

    @Test("A verdict about an item never asked, or one that answers another question, changes nothing")
    func ignored() {
        let draft = makeDraft()
        let checks = FormImportChunks.checks(in: draft)
        let merged = FormImportChunks.merged([
            FormDraftVerdict(index: 1, choice: .several),
            FormDraftVerdict(index: 0, choice: .heading),
            FormDraftVerdict(index: 2, choice: .one),
            FormDraftVerdict(index: 99, choice: .one)
        ], into: draft, asked: checks)
        #expect(merged == draft)
    }

    @Test("A line Vision misread is never asked, and no verdict makes it a heading or leaves it out; it stays to check")
    func misreadStays() {
        var draft = makeDraft()
        draft.questions[3].isMisread = true
        #expect(FormImportChunks.checks(in: draft).map(\.index) == [0, 2])
        let asked = [FormDraftCheck(index: 3, question: .whatIsIt, text: "Habits", options: [])]
        for choice in [FormDraftVerdict.Choice.heading, .instruction, .question] {
            let verdicts = [FormDraftVerdict(index: 3, choice: choice)]
            let merged = FormImportChunks.merged(verdicts, into: draft, asked: asked)
            #expect(merged.questions.count == draft.questions.count && merged.leftOut.isEmpty)
            #expect(merged.questions[3].question.kind == .text && merged.questions[3].review == .unclear)
        }
    }

    @Test("A line of her own block the model calls a heading stays hers (C6)")
    func headingKeepsProfessional() {
        var draft = makeDraft()
        draft.questions[3].question.isForProfessional = true
        let asked = FormImportChunks.checks(in: draft)
        let merged = FormImportChunks.merged([FormDraftVerdict(index: 3, choice: .heading)], into: draft, asked: asked)
        #expect(merged.questions[3].question.kind == .section && merged.questions[3].question.isForProfessional)
    }

    @Test("A short line with no full stop the model calls an instruction is kept as a heading, never left out")
    func shortInstructionIsHeading() {
        let draft = makeDraft()
        let asked = FormImportChunks.checks(in: draft)
        let verdicts = [FormDraftVerdict(index: 3, choice: .instruction)]
        let merged = FormImportChunks.merged(verdicts, into: draft, asked: asked)
        #expect(merged.questions[3].question.kind == .section && merged.leftOut.isEmpty)
        #expect(FormImportChunks.readsAsSentence("Please answer in capitals."))
        #expect(!FormImportChunks.readsAsSentence("Rotina de manhã e à noite"))
    }
}
