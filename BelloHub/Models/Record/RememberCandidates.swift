//
//  RememberCandidates.swift
//  BelloHub
//

import Foundation

/// What a visit offers to remember always: the day's answers that can be true every time (how the client felt, the
/// result, the products, her own fields), never what About already says. Nothing is chosen for her.
enum RememberCandidates {
    /// Few enough to read at a glance; anything else she writes.
    static let maxCount = 8
    /// A longer answer is a note of that day, not a line to remember.
    static let maxLength = 60

    /// `answer` writes a field's answer (Yes, "6 mm"); `locale` is for the labels.
    static func make(
        values: RecordCurrentValues, client: Client, locale: Locale, answer: (RecordFieldEntry) -> String
    ) -> [RememberCandidate] {
        var found: [RememberCandidate] = []
        func offer(_ key: String, label: String, value: String, chip: String?) {
            let words = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !words.isEmpty, words.count <= maxLength, !words.contains(where: \.isNewline) else { return }
            let line = line(label: label, value: words, locale: locale)
            let id = "\(key).\(words)"
            guard !found.contains(where: { $0.id == id }), !isKnown(words, line: line, client: client) else { return }
            found.append(RememberCandidate(id: id, value: chip ?? words, line: line))
        }
        func add(_ field: RecordCorrectableField) {
            offer(field.rawValue, label: field.title.resolved(in: locale), value: values.value(field) ?? "", chip: nil)
        }
        add(.reaction)
        add(.resultDetail)
        let products = RecordCorrectableField.productsUsed
        for product in values.products {
            offer(products.rawValue, label: products.title.resolved(in: locale), value: product, chip: nil)
        }
        for entry in values.entries() { offerAnswer(of: entry, answer: answer, offer: offer) }
        return Array(found.prefix(maxCount))
    }

    /// A yes or no and a number say nothing without their field's name, so their chip has it.
    private static func offerAnswer(
        of entry: RecordFieldEntry, answer: (RecordFieldEntry) -> String,
        offer: (String, String, String, String?) -> Void
    ) {
        switch entry.kind {
        case .multiChoice: entry.options.forEach { offer(entry.key, entry.name, $0, nil) }
        case .text, .choice: offer(entry.key, entry.name, answer(entry), nil)
        case .yesNo, .number: offer(entry.key, entry.name, answer(entry), "\(entry.name): \(answer(entry))")
        }
    }

    private static func line(label: String, value: String, locale: Locale) -> String {
        LocalizedStringResource("importantToKnow.field", defaultValue: "\(label): \(value)").resolved(in: locale)
    }

    private static func isKnown(_ words: String, line: String, client: Client) -> Bool {
        if RememberedLines.isRemembered(words, about: client) || RememberedLines.isRemembered(line, about: client) {
            return true
        }
        let key = ClientMerger.comparisonKey(words)
        return (client.fieldEntries ?? []).contains { entry in
            entry.options.contains { ClientMerger.comparisonKey($0) == key }
                || ClientMerger.comparisonKey(entry.value) == key
        }
    }
}
