//
//  AppleIntelligenceFormDraftModel.swift
//  BelloHub
//

import Foundation
import FoundationModels

/// The on-device Foundation Models layer (D189). Asks `SystemLanguageModel.default` at the moment of use whether it
/// is available, and for the form's language. Each prompt holds only a few flagged items of her form, in its words
/// (form import fidelity, C8); nothing else of the app, and nothing of any client, ever goes in. The model runs on the
/// iPhone: nothing leaves it.
@MainActor
struct AppleIntelligenceFormDraftModel: FormDraftModel {
    /// The verdicts the model may give.
    @Generable
    enum Verdict {
        case one
        case several
        case question
        case heading
        case instruction
    }

    @Generable
    struct Decision {
        @Guide(description: "The item's number, as given.")
        var number: Int
        var verdict: Verdict
    }

    @Generable
    struct Decisions {
        @Guide(description: "One decision for each item, in the order given.")
        var decisions: [Decision]
    }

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

    func decide(_ checks: [FormDraftCheck], locale: Locale) async throws -> [FormDraftVerdict] {
        // A new session per chunk: each request starts with an empty context.
        let session = LanguageModelSession(instructions: """
            You read items of a client form, exactly as written. For an item marked [choice], answer one if the \
            client picks a single answer, or several if she may pick more than one. For an item marked [line], \
            answer question if the client answers it, heading if it names a group of questions, or instruction if \
            it only tells her something. Never write words of your own.
            """)
        let prompt = checks.map(Self.line).joined(separator: "\n")
        let response = try await session.respond(to: prompt, generating: Decisions.self)
        let asked = Dictionary(uniqueKeysWithValues: checks.map { ($0.index, $0.question) })
        return response.content.decisions.compactMap { decision in
            guard let question = asked[decision.number] else { return nil }
            let choice = Self.choice(decision.verdict)
            let fits = question == .oneOrSeveral ? choice == .one || choice == .several : choice != .one
                && choice != .several
            return fits ? FormDraftVerdict(index: decision.number, choice: choice) : nil
        }
    }

    private static func line(_ check: FormDraftCheck) -> String {
        switch check.question {
        case .oneOrSeveral:
            "#\(check.index) [choice] \(check.text) — " + check.options.joined(separator: " / ")
        case .whatIsIt:
            "#\(check.index) [line] \(check.text)"
        }
    }

    private static func choice(_ verdict: Verdict) -> FormDraftVerdict.Choice {
        switch verdict {
        case .one: .one
        case .several: .several
        case .question: .question
        case .heading: .heading
        case .instruction: .instruction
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
