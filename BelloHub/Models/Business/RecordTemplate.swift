//
//  RecordTemplate.swift
//  BelloHub
//

import Foundation

/// "What do you want to remember about each client?": the fields of the treatment record and the intake items she
/// switched on, per profession. One per vault. Stored in the clear (the field *names* are not clinical; what she
/// writes in them is, and that lives sealed in `TreatmentRecord`).
struct RecordTemplate: Identifiable, Hashable, Codable, Sendable {
    static let singletonID = UUID(uuidString: "B3110000-0000-4000-8000-000000000002") ?? UUID()

    let id: UUID
    var fields: [RecordFieldSetting]
    var intake: [IntakeSetting]
    var updatedAt: Date

    init(fields: [RecordFieldSetting], intake: [IntakeSetting], updatedAt: Date) {
        self.id = Self.singletonID
        self.fields = fields
        self.intake = intake
        self.updatedAt = updatedAt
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

    func isIntakeOn(_ item: IntakeItem, for profession: ProfessionID) -> Bool {
        intake.first { $0.profession == profession && $0.item == item }?.isOn ?? false
    }

    /// Fields switched on and fields in total over `professions` ("7 of 8 on"). Fields of a profession she no longer
    /// has are not counted.
    func fieldCounts(for professions: [ProfessionID]) -> (on: Int, total: Int) {
        let counted = fields.filter { professions.contains($0.profession) && $0.place == .visit }
        return (counted.filter(\.isOn).count, counted.count)
    }
}
