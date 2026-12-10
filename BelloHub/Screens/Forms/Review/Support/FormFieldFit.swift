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
    /// A field of several answers, and none of the client's is one of them (or it has none to choose).
    case nothingMatches([String])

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
            let options = field.setting?.options ?? []
            // With nothing to add the button would stay off with no reason said.
            return several(words, current: current, options: options).map { .fits(value: $0) }
                ?? .nothingMatches(options)
        case .yesNo:
            return yesNo(answer).map { .fits(value: $0) } ?? .onlyYesNo
        }
    }

    // MARK: - Private

    /// Added after what the field says, so nothing is lost; never twice.
    private static func joined(_ current: String, _ words: String) -> String {
        guard !current.isEmpty else { return words }
        return range(of: words, in: current, separator: "; ") == nil ? "\(current); \(words)" : current
    }

    /// Where `item` is in `list` as a whole item between separators: "No" is not in "None known", and an item may
    /// have the separator inside ("Yes, often"). The range is in `list` with a separator at each end.
    private static func range(of item: String, in list: String, separator: String) -> Range<String.Index>? {
        bounded(list, separator).range(
            of: bounded(item, separator), options: [.caseInsensitive, .diacriticInsensitive]
        )
    }

    private static func bounded(_ text: String, _ separator: String) -> String {
        separator + text + separator
    }

    private static func number(_ answer: FormAnswerValue, words: String, locale: Locale) -> String? {
        switch answer {
        case .number(let value): value.formatted(.number.grouping(.never).locale(locale))
        case .text: PriceInput(words, locale: locale).amount == nil ? nil : words
        case .choices, .signature: nil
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

    /// What she already marked, plus the answers that are also this field's options. Nil when none is.
    private static func several(_ words: String, current: String, options: [String]) -> String? {
        var rest = words
        var found: Set<String> = []
        // The longest first, so "Yes, often" is not read as "Yes".
        for option in options.sorted(by: { $0.count > $1.count }) {
            guard let place = range(of: option, in: rest, separator: ", ") else { continue }
            found.insert(option)
            rest = bounded(rest, ", ").replacingCharacters(in: place, with: ", ")
        }
        guard !found.isEmpty else { return nil }
        let items = options.filter(found.contains).reduce(TreatmentAnswerFormat.items(current)) {
            TreatmentAnswerFormat.adding($1, to: $0)
        }
        return TreatmentAnswerFormat.join(items)
    }
}
