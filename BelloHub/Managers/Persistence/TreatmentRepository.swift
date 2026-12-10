//
//  TreatmentRepository.swift
//  BelloHub
//

import Foundation

/// Treatment records with their 24-hour lock, corrections, incidents and photos.
protocol TreatmentRepository: Sendable {
    func records(for clientID: UUID) async throws -> [TreatmentRecord]
    func record(id: UUID) async throws -> TreatmentRecord?
    /// Every record of every client, reduced to what lists of pending work need (`RecordMark`): no notes, no
    /// technique, no products leave the repository through this.
    func recordMarks() async throws -> [RecordMark]
    /// Inserts a record, or edits an existing one **while it is not locked**. A locked record throws
    /// `VaultRepositoryError.recordLocked`: use `addCorrection` (D9, `RecordLockPolicy`).
    func save(_ record: TreatmentRecord) async throws
    /// Deletes a draft she does not want, with the photos tied to it. A finalized record is never deleted this way
    /// (`recordLocked`): it changes only by corrections, and goes only with the client's data.
    func deleteDraft(id: UUID) async throws
    /// Adds a logged correction to a locked record. Corrections are never edited or deleted. Adding the same
    /// correction id twice is a no-op.
    func addCorrection(_ correction: RecordCorrection) async throws
    func corrections(for recordID: UUID) async throws -> [RecordCorrection]
    /// Versions of this record that a save on another device replaced (D209), oldest first; empty almost always.
    func recordConflicts(for recordID: UUID) async throws -> [RecordConflict]
    /// She kept one of the two versions: the other one goes.
    func deleteRecordConflict(id: UUID) async throws

    func incidents(for clientID: UUID) async throws -> [Incident]
    /// Same lock as a record: an incident past `lockedAt` throws `recordLocked`.
    func save(_ incident: Incident) async throws
    /// Switches "Follow up with the client" of a saved incident (WORK-03), also after its lock: the flag is her to-do,
    /// not part of the note, so the note itself never changes. Throws `notFound` for an unknown id.
    func setFollowUp(incidentID: UUID, needsFollowUp: Bool) async throws
    /// Every note of every client that still asks for a follow-up, from the clear part only (JOURNEY-14: the queue's
    /// "To reach out" lists them).
    func openFollowUps() async throws -> [IncidentFollowUpMark]

    func photos(for clientID: UUID) async throws -> [Photo]
    /// The photo's bytes are encrypted before they reach the store.
    func save(_ photo: Photo, data: PhotoData) async throws
    func photoData(id: UUID) async throws -> PhotoData
    /// Only the thumbnail, decrypted on its own, for strips and timelines that never need the full image.
    func photoThumbnail(id: UUID) async throws -> Data
    func deletePhoto(id: UUID) async throws
}

extension TreatmentRepository {
    func photoThumbnail(id: UUID) async throws -> Data {
        try await photoData(id: id).thumbnail
    }
}
