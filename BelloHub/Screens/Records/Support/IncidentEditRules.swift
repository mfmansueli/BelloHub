//
//  IncidentEditRules.swift
//  BelloHub
//

import Foundation

/// D70: a saved reaction note can be changed for 24 hours after saving, like a visit record, and then stays as written.
/// The note is edited as the words it was saved with (what happened, where, what she did) and its severity; the visit
/// it belongs to and the follow-up switch are not part of the edit. Pure.
enum IncidentEditRules {
    /// What the edit form holds.
    struct Draft: Equatable, Sendable {
        var what: String
        var area: String
        var did: String
        var severity: IncidentSeverity
    }

    /// Open until `lockedAt` (`RecordLockPolicy`); the vault refuses a save after it too.
    static func canEdit(_ incident: Incident, now: Date) -> Bool {
        !RecordLockPolicy.isLocked(lockedAt: incident.lockedAt, now: now)
    }

    static func draft(from incident: Incident) -> Draft {
        Draft(
            what: incident.symptoms ?? "", area: incident.area ?? "", did: incident.actionTaken ?? "",
            severity: incident.severity
        )
    }

    /// "What happened" cannot be emptied: a note with nothing in it is not a note (`IncidentRules.canSave`).
    static func canSave(_ draft: Draft) -> Bool {
        RecordEditRules.normalized(draft.what) != nil
    }

    /// The incident with the edit applied, trimmed, empty fields as none; its lock and follow-up stay as they were.
    static func edited(_ incident: Incident, with draft: Draft) -> Incident? {
        guard let what = RecordEditRules.normalized(draft.what) else { return nil }
        var changed = incident
        changed.symptoms = what
        changed.area = RecordEditRules.normalized(draft.area)
        changed.actionTaken = RecordEditRules.normalized(draft.did)
        changed.severity = draft.severity
        return changed
    }
}
