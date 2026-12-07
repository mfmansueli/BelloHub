//
//  RecordConflictRules.swift
//  BelloHub
//

import Foundation

/// When a save of a treatment record replaces another device's version, and what the two disagree on (D209, risk L2
/// of docs/plans/multi-device-2026-12.md). One owner for both repositories and the visit screen. Pure.
enum RecordConflictRules {
    /// One field the two versions say differently, with what the other version says (nil: empty there).
    struct Difference: Hashable, Sendable {
        let field: RecordEditableField
        let other: String?
    }

    /// Saving `record` replaces a version another device stored after this one was loaded, and the two say different
    /// things. A record with no stamp (new, or loaded from an older build) replaces nothing; neither does a save over
    /// this device's own version (a draft saved as she goes).
    static func replacesAnotherDevice(
        _ record: TreatmentRecord, over existing: TreatmentRecord, device: String
    ) -> Bool {
        guard let loaded = record.saveStamp.revision, let stored = existing.saveStamp.revision, loaded != stored,
              let savedBy = existing.saveStamp.device, savedBy != device else { return false }
        return !differences(mine: record, other: existing).isEmpty
    }

    /// Every field where `other` says something else than `mine`, in the order the visit screen lists them.
    static func differences(mine: TreatmentRecord, other: TreatmentRecord) -> [Difference] {
        var fields = RecordEditableField.all(for: mine)
        let listed = Set(fields.map(\.fieldKey))
        fields += RecordEditableField.all(for: other).filter { !listed.contains($0.fieldKey) }
        return fields.compactMap { field in
            let theirs = field.originalValue(in: other)
            return field.originalValue(in: mine) == theirs ? nil : Difference(field: field, other: theirs)
        }
    }

    /// `mine` saying what `other` says in every field where they differ: "Use the other version".
    static func takingOther(_ other: TreatmentRecord, in mine: TreatmentRecord) -> TreatmentRecord {
        differences(mine: mine, other: other).reduce(mine) { record, difference in
            difference.field.setting(difference.other, in: record)
        }
    }
}
