//
//  FormImportProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The bar's numbers (form import fidelity, C10): one fraction over the three stages that only goes up, clamped, whole
/// percent rounded down, the page being read.
@Suite("FormImportProgress")
struct FormImportProgressTests {
    @Test("Page 4 of 13 is 13%: three of the thirteen pages are done, and reading is the first 60% of the bar")
    func reading() {
        let progress = FormImportProgress(stage: .reading, done: 3, total: 13)
        #expect(progress.currentPage == 4)
        #expect(progress.stageFraction == 3.0 / 13)
        #expect(progress.percent == 13)
    }

    @Test("Never past 100% or below its stage's start, and a zero total counts as one")
    func clamped() {
        #expect(FormImportProgress(stage: .resolving, done: 9, total: 3).percent == 100)
        #expect(FormImportProgress(stage: .resolving, done: -2, total: 3).percent == 70)
        #expect(FormImportProgress(stage: .reading, done: -2, total: 3).percent == 0)
        #expect(FormImportProgress(stage: .building, done: 0, total: 0).total == 1)
        #expect(FormImportProgress(stage: .reading, done: 13, total: 13).currentPage == 13)
    }

    @Test("Each stage starts where the one before ends: the end of reading is the start of building, and so on")
    func stagesFollowEachOther() {
        #expect(FormImportProgress(stage: .reading, done: 0, total: 5).fraction == 0)
        #expect(FormImportProgress(stage: .reading, done: 5, total: 5).fraction
            == FormImportProgress(stage: .building, done: 0, total: 1).fraction)
        #expect(FormImportProgress(stage: .building, done: 1, total: 1).fraction
            == FormImportProgress(stage: .resolving, done: 0, total: 4).fraction)
        #expect(FormImportProgress(stage: .resolving, done: 4, total: 4).fraction == 1)
    }

    @Test("A whole import, read then built then checked, only goes up, and the label's percent is the bar's")
    func wholeImportOnlyGoesUp() {
        let raw = (0...3).map { FormImportProgress(stage: .reading, done: $0, total: 3) }
            + (0...1).map { FormImportProgress(stage: .building, done: $0, total: 1) }
            + (0...2).map { FormImportProgress(stage: .resolving, done: $0, total: 2) }
        let shown = held(raw)
        #expect(shown.map(\.fraction) == shown.map(\.fraction).sorted())
        #expect(shown.map(\.percent) == shown.map(\.percent).sorted())
        #expect(shown.allSatisfy { $0.percent == Int(($0.fraction * 100).rounded(.down)) })
        // The device case (2026-12-09): the first chunk of Apple Intelligence's check is not "0%".
        #expect(shown.first { $0.stage == .resolving }?.percent == 70)
        #expect(shown.last?.percent == 100)
        #expect(shown.dropLast().allSatisfy { $0.percent < 100 })
    }

    @Test("A Word file drawn as a PDF and read again from its first page holds the bar where it was")
    func wordFileHolds() {
        let raw = (0...1).map { FormImportProgress(stage: .reading, done: $0, total: 1) }
            + [0, 1, 3].map { FormImportProgress(stage: .reading, done: $0, total: 3) }
        let shown = held(raw)
        #expect(shown.map(\.fraction) == [0, 0.6, 0.6, 0.6, 0.6])
        // The words still follow the new read: page 2 of 3.
        #expect(shown[3].currentPage == 2 && shown[3].total == 3)
    }

    @Test("Held after nothing, a step shows its own value")
    func heldAfterNothing() {
        let step = FormImportProgress(stage: .building, done: 1, total: 1)
        #expect(step.held(after: nil).fraction == step.fraction)
    }

    @Test("The bar's words: the page, then the order, then Apple Intelligence")
    func wording() {
        #expect(FormImportWording.progress(FormImportProgress(stage: .reading, done: 0, total: 2)).key
            == "formImport.progress.reading")
        #expect(FormImportWording.progress(FormImportProgress(stage: .building, done: 0, total: 1)).key
            == "formImport.progress.building")
        #expect(FormImportWording.progress(FormImportProgress(stage: .resolving, done: 0, total: 1)).key
            == "formImport.progress.resolving")
    }

    @Test("The summary counts the document's questions, sections, photo requests, signature and what to check")
    func summary() {
        func item(_ kind: FormQuestionKind, review: FormImportReview? = nil, addition: Bool = false,
                  professional: Bool = false) -> FormImportQuestion {
            FormImportQuestion(
                question: CustomFormQuestion(text: "q", kind: kind, isForProfessional: professional),
                line: 1, source: "q", review: review, isAddition: addition
            )
        }
        let summary = FormImportSummary([
            item(.section), item(.text), item(.yesNo, review: .unclear), item(.photoRequest),
            item(.photoRequest, addition: true), item(.text, professional: true), item(.signature)
        ])
        #expect(summary.questions == 4)
        #expect(summary.sections == 1)
        #expect(summary.photoRequests == 2)
        #expect(summary.hasSignature)
        #expect(summary.toCheck == 1)
    }

    // MARK: - Helpers

    /// What the screen's model shows for each step: each held after the one before (`FormImportViewModel`).
    private func held(_ steps: [FormImportProgress]) -> [FormImportProgress] {
        var shown: [FormImportProgress] = []
        for step in steps { shown.append(step.held(after: shown.last)) }
        return shown
    }
}
