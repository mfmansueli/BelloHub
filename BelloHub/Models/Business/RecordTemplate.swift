//
//  RecordTemplate.swift
//  BelloHub
//

import Foundation

/// "What to record": the fields of the record she keeps per profession, and which of the app's own suggestion lists
/// she made hers. One per vault. Stored in the clear (the field *names* and the profession's words are not clinical;
/// what she writes about a client is, and that lives sealed in `TreatmentRecord` and `Client`). The words she saves
/// for reactions, aftercare and the client's allergies, sensitivities, preferences and requests are sealed in
/// `SavedOption`, never here (D292).
struct RecordTemplate: Identifiable, Hashable, Codable, Sendable {
    static let singletonID = UUID(uuidString: "B3110000-0000-4000-8000-000000000002") ?? UUID()

    let id: UUID
    var fields: [RecordFieldSetting]
    /// The app's own lists (reaction, aftercare) whose suggestions she changed: from then on they are only her saved
    /// words, and the profession's words are no longer mixed in (`ThingSuggestionRules`). "Restore your profession's
    /// suggestions" takes a list out again.
    var ownedLists: [OptionContext]
    /// The app's own things she switched off in What to record (D293, D336), by their key (`BuiltInThing` raw
    /// values): the record no longer asks them; what records already hold stays.
    var switchedOffThings: [String]
    var updatedAt: Date

    init(
        fields: [RecordFieldSetting], ownedLists: [OptionContext] = [], switchedOffThings: [String] = [],
        updatedAt: Date
    ) {
        self.id = Self.singletonID
        self.fields = fields
        self.ownedLists = ownedLists
        self.switchedOffThings = switchedOffThings
        self.updatedAt = updatedAt
    }

    private enum CodingKeys: String, CodingKey {
        case id, fields, ownedLists, switchedOffThings, updatedAt
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        fields = try container.decode([RecordFieldSetting].self, forKey: .fields)
        ownedLists = try container.decodeIfPresent([OptionContext].self, forKey: .ownedLists) ?? []
        switchedOffThings = try container.decodeIfPresent([String].self, forKey: .switchedOffThings) ?? []
        updatedAt = try container.decode(Date.self, forKey: .updatedAt)
    }

    /// Whether the record asks one of the app's own things (D336): on until she switches it off.
    func asksThing(_ key: String) -> Bool {
        !switchedOffThings.contains(key)
    }

    /// The visit fields of one profession, in the catalog's order: what the treatment record asks. Client fields
    /// (D130) are never part of it; `clientFields(for:)` reads those.
    func fields(for profession: ProfessionID) -> [RecordFieldSetting] {
        visitFields(for: profession)
    }

    /// The fields asked on every visit of a profession, the catalog's and hers, in the form's order.
    func visitFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        fields.filter { $0.profession == profession && $0.place == .visit }
    }

    /// The fields she keeps on each client's record for a profession ("Campos da ficha"), in her order (D130).
    func clientFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        fields.filter { $0.profession == profession && $0.place == .client }
    }

    /// Her client fields, over the professions she has, that she wants in "Importante saber", in her order.
    func importantClientFields(for professions: [ProfessionID]) -> [RecordFieldSetting] {
        fields.filter { professions.contains($0.profession) && $0.place == .client && $0.isOn && $0.showsInImportant }
    }

    /// Keys switched on for a profession: what the record form shows.
    func enabledKeys(for profession: ProfessionID) -> [String] {
        fields(for: profession).filter(\.isOn).map(\.key)
    }

    /// Whether she made one of the app's own lists hers (`ownedLists`).
    func owns(_ list: OptionContext) -> Bool {
        ownedLists.contains(list)
    }

    /// Fields switched on and fields in total over `professions` ("7 of 8 on"). Fields of a profession she no longer
    /// has are not counted.
    func fieldCounts(for professions: [ProfessionID]) -> (on: Int, total: Int) {
        let counted = fields.filter { professions.contains($0.profession) && $0.place == .visit }
        return (counted.filter(\.isOn).count, counted.count)
    }
}
