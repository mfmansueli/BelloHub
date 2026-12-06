//
//  AppleIntelligenceFormDraftModel.swift
//  BelloHub
//

import Foundation
import FoundationModels

/// The on-device Foundation Models layer (D189). Asks `SystemLanguageModel.default` at the moment of use whether it
/// is available, and for the form's language. The prompt holds only the lines of her form; nothing else of the app,
/// and nothing of any client, ever goes in. The model runs on the iPhone: nothing leaves it.
@MainActor
struct AppleIntelligenceFormDraftModel: FormDraftModel {
    /// The answers the model may give for a question's kind.
    @Generable
    enum DraftKind {
        case yesNo
        case singleChoice
        case multipleChoice
        case text
        case number
    }

    @Generable
    struct DraftQuestion {
        @Guide(description: "The question exactly as written on the form, in the form's language.")
        var text: String
        @Guide(description: "How it is answered on the form.")
        var kind: DraftKind
        @Guide(description: "The choices written on the form for this question, exactly as written. Empty if none.")
        var options: [String]
    }

    @Generable
    struct DraftForm {
        @Guide(description: "Every question of the form, in the order it asks them.")
        var questions: [DraftQuestion]
    }

    /// The lines given to the model at most: a form, not a book, and the context window is small.
    static let maximumLines = 120

    func availability(for locale: Locale) -> FormDraftModelAvailability {
        let model = SystemLanguageModel.default
        switch model.availability {
        case .available:
            return model.supportsLocale(locale) ? .available : .languageNotSupported
        case .unavailable(.deviceNotEligible):
            return .deviceNotEligible
        case .unavailable(.appleIntelligenceNotEnabled):
            return .turnedOff
        case .unavailable(.modelNotReady):
            return .notReady
        case .unavailable:
            return .deviceNotEligible
        }
    }

    func questions(from lines: [String], locale: Locale) async throws -> [CustomFormQuestion] {
        let session = LanguageModelSession(instructions: """
            You copy the questions of a paper form into a list. Copy each question's words exactly as written, in \
            the form's language. Never add, rename, translate, explain, judge or conclude anything. Skip name, date, \
            signature, phone, e-mail and address lines, headings and declarations.
            """)
        let form = lines.prefix(Self.maximumLines).joined(separator: "\n")
        let response = try await session.respond(to: form, generating: DraftForm.self)
        return response.content.questions.map(Self.question)
    }

    private static func question(_ draft: DraftQuestion) -> CustomFormQuestion {
        let options = draft.options.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        switch draft.kind {
        case .yesNo:
            return CustomFormQuestion(text: draft.text, kind: .yesNo, options: [.yes, .no])
        case .singleChoice where options.count >= 2:
            return CustomFormQuestion(
                text: draft.text, kind: .singleChoice, options: options.map { FormOption(text: $0) }
            )
        case .multipleChoice where options.count >= 2:
            return CustomFormQuestion(
                text: draft.text, kind: .multipleChoice, options: options.map { FormOption(text: $0) }
            )
        case .number:
            return CustomFormQuestion(text: draft.text, kind: .number)
        case .singleChoice, .multipleChoice, .text:
            return CustomFormQuestion(text: draft.text, kind: .text)
        }
    }

    /// The model the app uses: the real one, or for a UI test the rule only (`-uiNoAI`, and by default) or the
    /// scripted one (`-uiFormModel scripted`). DEBUG launch arguments only; Release always gets the real one.
    static func make(options: LaunchOptions = .current) -> any FormDraftModel {
        #if DEBUG
        if options.formImport.noAI { return UnavailableFormDraftModel() }
        if options.formImport.model == "scripted" { return ScriptedFormDraftModel() }
        if options.isUITesting { return UnavailableFormDraftModel() }
        #endif
        return AppleIntelligenceFormDraftModel()
    }
}
