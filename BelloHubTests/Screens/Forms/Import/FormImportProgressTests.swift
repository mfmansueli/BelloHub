//
//  FormImportProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The bar's numbers (form import fidelity, C10): clamped, whole percent rounded down, the page being read.
@Suite("FormImportProgress")
struct FormImportProgressTests {
    @Test("Page 4 of 13 is 23%: three pages are done")
    func reading() {
        let progress = FormImportProgress(stage: .reading, done: 3, total: 13)
        #expect(progress.currentPage == 4)
        #expect(progress.percent == 23)
    }

    @Test("Never past 100% or below 0, and a zero total counts as one")
    func clamped() {
        #expect(FormImportProgress(stage: .resolving, done: 9, total: 3).percent == 100)
        #expect(FormImportProgress(stage: .resolving, done: -2, total: 3).percent == 0)
        #expect(FormImportProgress(stage: .building, done: 0, total: 0).total == 1)
        #expect(FormImportProgress(stage: .reading, done: 13, total: 13).currentPage == 13)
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
}
