//
//  AnswerUsage.swift
//  BelloHub
//

import Foundation

/// How many records (or clients) already use each answer of a list, for "Usada em 2 registros" and for the rename's
/// "Eles mantêm as palavras antigas" (D130). Records and clients keep the words themselves, so an answer counts where
/// the written text holds it as one whole item (ignoring case and accents): "Niacinamida" counts in "Vitamina C,
/// Niacinamida" but not in "Niacinamida 10%".
enum AnswerUsage {
    /// What separates the items of a written answer: a multi-choice's lines, and the commas and middle dots she types.
    private static let separators: Set<Character> = ["\n", ",", ";", "·"]

    /// The count for each answer, nil for a list whose answers are not counted (a client field's values live with
    /// the client record, D130).
    static func counts(
        of answers: [String], in list: SavedAnswerList, records: [TreatmentRecord], clients: [Client]
    ) -> [String: Int]? {
        let texts: [[String]]
        switch list {
        case .saved(let context):
            switch context {
            case .technique: texts = records.map { [$0.technique].compactMap { $0 } }
            case .reaction: texts = records.map { [$0.reaction].compactMap { $0 } }
            case .aftercare: texts = records.map { [$0.aftercare].compactMap { $0 } }
            case .allergy: texts = clients.map(\.allergies)
            case .sensitivity: texts = clients.map(\.sensitivities)
            case .preference: texts = clients.map(\.preferences)
            case .recurringRequest: texts = clients.map(\.recurringRequests)
            }
        case .field(_, let key):
            texts = records.map { record in (record.fieldEntries ?? []).filter { $0.key == key }.map(\.value) }
        }
        let items = texts.map { pieces in pieces.flatMap(Self.items(of:)) }
        var counts: [String: Int] = [:]
        for answer in answers {
            counts[answer] = items.filter { OptionNameRules.match(answer, in: $0) != nil }.count
        }
        return counts
    }

    /// The whole items of one written text.
    static func items(of text: String) -> [String] {
        text.split(whereSeparator: { separators.contains($0) })
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}
