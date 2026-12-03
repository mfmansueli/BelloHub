//
//  FormFieldFit.swift
//  BelloHub
//

import Foundation

/// Whether an answer can go in one of her client fields, and what the field would say. A field's own kind decides: a
/// choice takes only its options, a number only a number, and a written field keeps what it already says. No IO.
enum FormFieldFit: Equatable, Sendable {
    /// What the field would say, ready to check and change.
    case fits(value: String)
    case onlyOptions([String])
    case onlyNumber
    case onlyYesNo

    var value: String? {
        if case .fits(let value) = self { return value }
        return nil
    }

    /// - Parameters:
    ///   - answer: what the client answered.
    ///   - words: the answer as it reads (her options' words; Yes and No in the reader's language).
    static func make(
        answer: FormAnswerValue, words: String, field: ClientFieldRows.Row, locale: Locale
    ) -> FormFieldFit {
        let current = field.entry?.value.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        switch field.setting?.kind ?? field.entry?.kind ?? .text {
        case .text:
            return .fits(value: joined(current, words))
        case .number:
            return number(answer, words: words, locale: locale).map { .fits(value: $0) } ?? .onlyNumber
        case .choice:
            let options = field.setting?.options ?? []
            return matching(words, in: options).map { .fits(value: $0) } ?? .onlyOptions(options)
        case .multiChoice:
            return .fits(value: several(words, current: current, options: field.setting?.options ?? []))
        case .yesNo:
            return yesNo(answer).map { .fits(value: $0) } ?? .onlyYesNo
        }
    }

    // MARK: - Private

    /// Added after what the field says, so nothing is lost; never twice.
    private static func joined(_ current: String, _ words: String) -> String {
        guard !current.isEmpty else { return words }
        let already = current.range(of: words, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        return already ? current : "\(current); \(words)"
    }

    private static func number(_ answer: FormAnswerValue, words: String, locale: Locale) -> String? {
        switch answer {
        case .number(let value): value.formatted(.number.grouping(.never).locale(locale))
        case .text: PriceInput(words, locale: locale).amount == nil ? nil : words
        case .choices: nil
        }
    }

    private static func yesNo(_ answer: FormAnswerValue) -> String? {
        switch answer.choiceIDs {
        case [FormOption.yesID]: RecordFieldEntry.yes
        case [FormOption.noID]: RecordFieldEntry.no
        default: nil
        }
    }

    private static func matching(_ words: String, in options: [String]) -> String? {
        options.first { $0.compare(words, options: [.caseInsensitive, .diacriticInsensitive]) == .orderedSame }
    }

    /// What she already marked, plus the answers that are also this field's options.
    private static func several(_ words: String, current: String, options: [String]) -> String {
        let found = words.components(separatedBy: ", ").compactMap { matching($0, in: options) }
        let items = found.reduce(TreatmentAnswerFormat.items(current)) { TreatmentAnswerFormat.adding($1, to: $0) }
        return TreatmentAnswerFormat.join(items)
    }
}
