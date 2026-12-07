//
//  FormImportBuilderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The Apple Intelligence layer (D189) with a fake model: every availability branch, and every failure, falls back to
/// the plain rule; an available model's questions are held to the paper.
@MainActor
@Suite("FormImportBuilder")
struct FormImportBuilderTests {
    private let lines = [
        "SKIN FORM",
        "Name: ________",
        "Do you use acids on your skin? ( ) Yes ( ) No",
        "Which products do you use at home?"
    ]
    private let locale = Locale(identifier: "en_US")

    @Test("Available: the model builds the questions, on their lines, and the rule keeps the title and left-out lines")
    func available() async {
        let model = FakeFormDraftModel(.available, answer: [
            CustomFormQuestion(text: "Do you use acids on your skin?", kind: .yesNo, options: [.yes, .no]),
            CustomFormQuestion(text: "Which products do you use at home?", kind: .multipleChoice,
                               options: [FormOption(text: "acids"), FormOption(text: "products")])
        ])
        let (draft, method) = await FormImportBuilder(model: model).draft(from: lines, locale: locale)
        #expect(method == .intelligence && model.calls == 1)
        #expect(draft.questions.map(\.question.kind) == [.yesNo, .multipleChoice])
        #expect(draft.questions.map(\.line) == [3, 4])
        #expect(draft.title == "Skin form")
        #expect(draft.leftOut.map(\.line) == [2])
    }

    @Test("Not available: the rule builds them and the model is never asked", arguments: [
        FormDraftModelAvailability.deviceNotEligible, .turnedOff, .notReady, .languageNotSupported
    ])
    func unavailable(state: FormDraftModelAvailability) async {
        let model = FakeFormDraftModel(state, answer: [CustomFormQuestion(text: "Do you use acids?", kind: .yesNo)])
        let (draft, method) = await FormImportBuilder(model: model).draft(from: lines, locale: locale)
        #expect(method == .rule && model.calls == 0)
        let ruled = FormImportRules.draft(from: lines)
        #expect(draft.questions.map(\.question.text) == ruled.questions.map(\.question.text))
        #expect(draft.questions.map(\.question.kind) == [.yesNo, .text])
        #expect(draft.title == ruled.title && draft.leftOut == ruled.leftOut)
    }

    @Test("A model that fails, or that only makes things up, falls back to the rule")
    func failures() async {
        let failing = FakeFormDraftModel(.available)
        failing.fails = true
        let (_, failed) = await FormImportBuilder(model: failing).draft(from: lines, locale: locale)
        #expect(failed == .rule && failing.calls == 1)

        let inventing = FakeFormDraftModel(.available, answer: [
            CustomFormQuestion(text: "Have you been diagnosed with rosacea?", kind: .yesNo)
        ])
        let (draft, invented) = await FormImportBuilder(model: inventing).draft(from: lines, locale: locale)
        #expect(invented == .rule)
        #expect(draft.questions.count == 2)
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
