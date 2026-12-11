//
//  VisitLine.swift
//  BelloHub
//

import Foundation

/// The visit form as one line (D163, R1): which fields stand on it, in the sections' order with no titles, which are
/// filled, which one comes next and which are still needed to finalize. Pure, so the whole rule is tested without a
/// screen.
struct VisitLine: Equatable, Sendable {
    /// What a dot stands for.
    enum Kind: Equatable, Sendable {
        case field(TreatmentFormField)
        /// "How it went", with the reaction's own field when it shows.
        case result(reaction: TreatmentFormField?)
        /// "Come back in".
        case nextVisit
    }

    /// One dot of the line.
    struct Entry: Identifiable, Equatable, Sendable {
        let id: String
        let kind: Kind
        let isFilled: Bool
        /// She tried to finalize and her template needs it.
        let isMissing: Bool

        var field: TreatmentFormField? {
            if case .field(let field) = kind { return field }
            return nil
        }
    }

    /// Ids that are not field keys.
    static let resultID = "howItWent"
    static let nextVisitID = "comeBackIn"

    let entries: [Entry]

    var total: Int { entries.count }
    var filled: Int { entries.count(where: \.isFilled) }
    var isAllFilled: Bool { filled == total }
    var missing: [Entry] { entries.filter(\.isMissing) }

    /// The next empty field after the open one, going round to the top; nil when nothing else is empty.
    func next(after open: String?) -> Entry? {
        let start = open.flatMap { id in entries.firstIndex { $0.id == id } }.map { $0 + 1 } ?? 0
        let order = entries[start...] + entries[..<start]
        return order.first { !$0.isFilled && $0.id != open }
    }

    /// The written fields, for Previous and Next of the writing page.
    var written: [TreatmentFormField] {
        entries.compactMap(\.field).filter { $0.input == .text }
    }

    /// The entry a field is on: its own, or "How it went" for the reaction.
    func entryID(ofField key: String) -> String? {
        entries.first { entry in
            switch entry.kind {
            case .field(let field): field.key == key
            case .result(let reaction): reaction?.key == key
            case .nextVisit: false
            }
        }?.id
    }

    // MARK: - Making

    /// `missing`: the keys of needed fields to mark. `showsMore`: the fields folded for this service are on the line.
    /// `saidNoReturn`: she chose "No return visit", which leaves no words in the record. `asksReturn`: "Come back in"
    /// is on in What to record (D336).
    static func make(
        _ sections: VisitFormSections, draft: TreatmentDraft, missing: Set<String> = [], showsMore: Bool = false,
        saidNoReturn: Bool = false, asksReturn: Bool = true
    ) -> VisitLine {
        func entry(_ field: TreatmentFormField) -> Entry {
            Entry(id: field.key, kind: .field(field), isFilled: isFilled(field.key, in: draft),
                  isMissing: missing.contains(field.key))
        }
        var entries = sections.profession.map(entry)
        if showsMore { entries += sections.moreProfession.map(entry) }
        if let note = sections.quickNote { entries.append(entry(note)) }
        let reaction = sections.result.first { $0.role == .reaction }
        let showsReaction = reaction.map {
            VisitFormSections.showsReaction(result: draft.result, value: draft.value(for: $0.key))
        } ?? false
        entries.append(Entry(
            id: resultID, kind: .result(reaction: showsReaction ? reaction : nil),
            isFilled: draft.result != nil && draft.result != .notRecorded,
            isMissing: showsReaction && reaction.map { missing.contains($0.key) } ?? false
        ))
        entries += sections.result.filter { $0.role != .reaction }.map(entry)
        entries += sections.guidance.map(entry)
        if asksReturn {
            entries.append(Entry(
                id: nextVisitID, kind: .nextVisit,
                isFilled: saidNoReturn || isFilled(TreatmentFormField.nextSessionKey, in: draft), isMissing: false
            ))
        }
        return VisitLine(entries: entries)
    }

    private static func isFilled(_ key: String, in draft: TreatmentDraft) -> Bool {
        !draft.value(for: key).trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
