//
//  VisitFieldText.swift
//  BelloHub
//

import Foundation

/// What a field of the visit's line says: its name with the unit, its answer, and the first options while it is empty
/// (D163, R1: the options themselves, never the word Add). Pure.
enum VisitFieldText {
    /// How many options the gray line names.
    static let hintOptions = 3

    /// "Concentration (%)" for a number with its unit.
    static func name(_ field: TreatmentFormField) -> String {
        if case .number(let unit?) = field.input { return "\(field.name) (\(unit))" }
        return field.name
    }

    static func value(_ value: String, of field: TreatmentFormField, locale: Locale) -> String {
        if case .text = field.input { return value }
        return TreatmentAnswerFormat.display(
            value, input: field.input,
            yes: LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale),
            no: LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale), locale: locale
        )
    }

    /// What an empty field can be answered with, as the form has it now.
    struct Offers: Equatable, Sendable {
        var options: [String] = []
        var tags: [String] = []
        var products: [String] = []
    }

    static func hint(
        _ field: TreatmentFormField, offers: Offers, formatters: Formatters, locale: Locale
    ) -> String {
        switch field.input {
        case .choice, .multiChoice: first(offers.options, formatters: formatters)
        case .products: first(offers.products, formatters: formatters)
        case .yesNo:
            first([
                LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale),
                LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale)
            ], formatters: formatters)
        case .number: LocalizedStringResource("visitForm.row.number").resolved(in: locale)
        case .text where field.role == .notes:
            LocalizedStringResource("visitForm.write.private").resolved(in: locale)
        case .text where offers.tags.isEmpty || field.role == .nextVisitReminder:
            LocalizedStringResource("visitForm.row.write").resolved(in: locale)
        case .text: first(offers.tags, formatters: formatters)
        }
    }

    /// "Oily, Dry, Combination…", with the dots only when there are more.
    static func first(_ options: [String], formatters: Formatters) -> String {
        guard !options.isEmpty else { return "" }
        let words = options.prefix(hintOptions).map(BidiIsolate.wrap)
        let separator = formatters.locale.language.languageCode == .arabic ? "، " : ", "
        return words.joined(separator: separator) + (options.count > hintOptions ? "…" : "")
    }
}
