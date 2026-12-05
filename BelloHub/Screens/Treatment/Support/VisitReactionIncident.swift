//
//  VisitReactionIncident.swift
//  BelloHub
//

import Foundation

/// The incident a visit's reaction becomes (D163, R8): the same note Report a reaction makes, from the words already on
/// the form. Nothing is assumed: with no severity there is none. Pure.
enum VisitReactionIncident {
    /// The note's id and the moment it is written.
    struct Stamp: Sendable {
        let id: UUID
        let now: Date
    }

    /// The reaction's own words on the draft say what happened; with none, `fallback` ("Reaction") says what the result
    /// already says.
    static func make(
        extras: VisitFormExtras, draft: TreatmentDraft, fallback: String, record: TreatmentRecord, stamp: Stamp
    ) -> Incident? {
        guard draft.result == .reaction, let severity = extras.severity else { return nil }
        let what = draft.value(for: TreatmentFormField.reactionKey).trimmingCharacters(in: .whitespacesAndNewlines)
        return Incident(
            id: stamp.id, clientID: record.clientID, recordID: record.id, occurredAt: record.performedAt ?? stamp.now,
            severity: severity, lockedAt: RecordLockPolicy.lockedAt(createdAt: stamp.now),
            needsFollowUp: extras.followsUp,
            symptoms: what.isEmpty ? fallback : what
        )
    }
}
