//
//  HealthOwnQuestionWording.swift
//  BelloHub
//

import Foundation

/// The words of her own health questions (12.2): how each is answered, and what the client sees under it. One owner
/// for the list and the editor.
enum HealthOwnQuestionWording {
    /// The kinds she picks from, in the editor's order.
    static let kinds: [HealthQuestionKind] = [.yesNo, .choices, .text]

    static func kind(_ kind: HealthQuestionKind) -> LocalizedStringResource {
        switch kind {
        case .yesNo: LocalizedStringResource("formTemplates.own.kind.yesNo")
        case .choices: LocalizedStringResource("formTemplates.own.kind.choices")
        case .text: LocalizedStringResource("formTemplates.own.kind.text")
        }
    }

    /// "Yes or no", or "Choices: dry, oily, combination".
    static func kind(_ question: HealthOwnQuestion) -> LocalizedStringResource {
        guard question.kind == .choices, !question.options.isEmpty else { return kind(question.kind) }
        let names = question.options.map(\.name).joined(separator: ", ")
        return LocalizedStringResource("formTemplates.own.kind.choicesList", defaultValue: "Choices: \(names)")
    }
}
