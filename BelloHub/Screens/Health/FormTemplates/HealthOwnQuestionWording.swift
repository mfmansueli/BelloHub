//
//  HealthOwnQuestionWording.swift
//  BelloHub
//

import Foundation

/// The words of the health form's questions (12.2, D364): how each is answered. One owner for the list (the app's
/// questions and hers) and her editor.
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
    static func kind(_ question: HealthQuestion) -> LocalizedStringResource {
        guard question.kind == .choices, !question.options.isEmpty else { return kind(question.kind) }
        let names = question.options.map(\.name).joined(separator: ", ")
        return LocalizedStringResource("formTemplates.own.kind.choicesList", defaultValue: "Choices: \(names)")
    }
}
