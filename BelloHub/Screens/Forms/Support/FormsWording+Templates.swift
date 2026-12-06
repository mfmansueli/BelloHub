//
//  FormsWording+Templates.swift
//  BelloHub
//

import Foundation

/// The words of a template before she uses it (D188, A3; canvas formularios-refino items 1 and 2).
extension FormsWording {
    /// How many questions a template's card shows under its name.
    static let templatePeekCount = 2

    /// The first questions of a template, for its card.
    static func peek(_ form: CustomForm) -> [String] {
        form.questions.prefix(templatePeekCount).map(\.text)
    }

    /// "4 questions · about 2 minutes for the client".
    static func templateLength(_ form: CustomForm, locale: Locale) -> String {
        let minutes = FormPageRules.minutes(for: PublicForm(form))
        return [
            questions(form.questions.count).resolved(in: locale),
            LocalizedStringResource("formTemplate.minutes", defaultValue: "about \(minutes) minutes for the client")
                .resolved(in: locale)
        ].joined(separator: " · ")
    }

    /// "One choice · Dry, combination, oily, normal": how a question of the template is answered and its answers.
    static func templateLine(_ question: CustomFormQuestion, locale: Locale) -> String {
        if question.kind.isRequest { return requestSummary(question, locale: locale) }
        var parts = [kind(question.kind).resolved(in: locale)]
        if question.kind.hasOwnOptions {
            let words = question.options.map { optionText(id: $0.id, text: $0.text, locale: locale) }
            parts.append(words.formatted(.list(type: .and).locale(locale)))
        }
        return parts.joined(separator: " · ")
    }
}
