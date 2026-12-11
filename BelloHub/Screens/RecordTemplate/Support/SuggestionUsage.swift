//
//  SuggestionUsage.swift
//  BelloHub
//

import Foundation

/// How many records (or clients) already use each suggestion of a thing, for "Used on 12 records" in its sheet and
/// for the rename's "They keep the old words" (D130, MR-C4). Records and clients keep the words themselves, so a
/// suggestion counts where the written text holds it as one whole item (ignoring case and accents): "Niacinamide"
/// counts in "Vitamin C, Niacinamide" but not in "Niacinamide 10%". Moved here from Saved options, which is gone.
enum SuggestionUsage {
    /// Where a thing's words are written.
    enum Source: Equatable, Sendable {
        /// One of the app's own things with a list (the client's allergies…, the visit's reaction, aftercare).
        case builtIn(BuiltInThing)
        /// A field of her template: a visit field is read from the record's own property its role feeds
        /// (technique, products, result, aftercare) or from the record's field entries; a client field from the
        /// client's.
        case field(key: String, place: RecordFieldPlace)
    }

    /// What separates the items of a written answer: a multi-choice's lines, and the commas and middle dots she types.
    private static let separators: Set<Character> = ["\n", ",", ";", "·"]

    /// The count for each suggestion.
    static func counts(
        of suggestions: [String], in source: Source, records: [TreatmentRecord], clients: [Client]
    ) -> [String: Int] {
        let texts = texts(of: source, records: records, clients: clients)
        let items = texts.map { pieces in pieces.flatMap(Self.items(of:)) }
        var counts: [String: Int] = [:]
        for suggestion in suggestions {
            counts[suggestion] = items.filter { OptionNameRules.match(suggestion, in: $0) != nil }.count
        }
        return counts
    }

    /// The whole items of one written text.
    static func items(of text: String) -> [String] {
        text.split(whereSeparator: { separators.contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    /// What each record or client wrote for the thing, one list per record or client.
    private static func texts(of source: Source, records: [TreatmentRecord], clients: [Client]) -> [[String]] {
        switch source {
        case .builtIn(let thing): builtInTexts(of: thing, records: records, clients: clients)
        case .field(let key, .client):
            clients.map { client in (client.fieldEntries ?? []).filter { $0.key == key }.map(\.value) }
        case .field(let key, .visit): records.map { visitTexts(of: key, in: $0) }
        }
    }

    private static func builtInTexts(
        of thing: BuiltInThing, records: [TreatmentRecord], clients: [Client]
    ) -> [[String]] {
        switch thing {
        case .allergy: clients.map(\.allergies)
        case .sensitivity: clients.map(\.sensitivities)
        case .preference: clients.map(\.preferences)
        case .recurringRequest: clients.map(\.recurringRequests)
        case .importantNote: clients.map { [$0.importantNote].compactMap { $0 } }
        case .reaction: records.map { [$0.reaction].compactMap { $0 } }
        case .aftercare: records.map { [$0.aftercare].compactMap { $0 } }
        case .notes: records.map { [$0.notes].compactMap { $0 } }
        case .nextSession: []
        }
    }

    /// A visit field reads the record property its role feeds; her own fields read the record's entries.
    private static func visitTexts(of key: String, in record: TreatmentRecord) -> [String] {
        switch TreatmentFormFields.role(forKey: key) {
        case .technique: [record.technique].compactMap { $0 }
        case .products: record.productsUsed
        case .result: [record.resultDetail].compactMap { $0 }
        case .aftercare: [record.aftercare].compactMap { $0 }
        default: (record.fieldEntries ?? []).filter { $0.key == key }.map(\.value)
        }
    }
}
