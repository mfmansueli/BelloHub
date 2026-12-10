//
//  SwiftDataClientRecordRepository+Treatment.swift
//  BelloHub
//

import Foundation

extension SwiftDataClientRecordRepository {
    /// Reads the clear part only: Home, Alerts and the notifications ask on every change, and none of them needs (or
    /// may hold) the clinical text. An item whose clear part cannot be read is left out.
    func recordMarks() throws -> [RecordMark] {
        let marks = try items(kind: .treatmentRecord).compactMap {
            try? VaultCoding.plainPart(RecordMark.self, from: $0.plain)
        }
        // Clear parts only: a visit-day correction keeps its new day in the clear (FT-03).
        let corrections = try items(kind: .correction).compactMap {
            try? VaultCoding.plainPart(RecordCorrectionMark.self, from: $0.plain)
        }
        return RecordMark.applying(corrections, to: marks)
    }

    func records(for clientID: UUID) throws -> [TreatmentRecord] {
        try values(TreatmentRecord.self, from: items(kind: .treatmentRecord, ownerID: clientID))
            .sorted { $0.createdAt > $1.createdAt }
    }

    func record(id: UUID) throws -> TreatmentRecord? {
        try item(kind: .treatmentRecord, id: id).map { try value(TreatmentRecord.self, from: $0) }
    }

    func save(_ record: TreatmentRecord) throws {
        let existing = try self.record(id: record.id)
        // The lock and draft rules live in one place for both repositories.
        var stored = try TreatmentRecordSaveRule.stored(record, existing: existing, now: clock())
        // Another device saved this visit after it was opened here: its version is kept for her to choose (D209).
        if let existing, RecordConflictRules.replacesAnotherDevice(record, over: existing, device: device) {
            try upsert(RecordConflict(id: UUID(), recordID: existing.id, other: existing, replacedAt: clock()))
        }
        stored.saveStamp = RecordSaveStamp(revision: UUID(), device: device)
        try upsert(stored)
        try commit()
    }

    func recordConflicts(for recordID: UUID) throws -> [RecordConflict] {
        try values(RecordConflict.self, from: items(kind: .recordConflict, ownerID: recordID))
            .sorted { $0.replacedAt < $1.replacedAt }
    }

    func deleteRecordConflict(id: UUID) throws {
        try deleteEveryCopy(kind: .recordConflict, id: id)
        try commit()
    }

    func deleteDraft(id: UUID) throws {
        guard let found = try item(kind: .treatmentRecord, id: id) else { return }
        let record = try value(TreatmentRecord.self, from: found)
        guard record.isDraft else { throw VaultRepositoryError.recordLocked }
        let photos = try items(kind: .photo, ownerID: record.clientID).filter { $0.secondaryID == id }
        let conflicts = try items(kind: .recordConflict, ownerID: id)
        delete(try copies(kind: .treatmentRecord, id: id) + photos + conflicts)
        try commit()
    }

    func addCorrection(_ correction: RecordCorrection) throws {
        guard let record = try self.record(id: correction.recordID) else { throw VaultRepositoryError.notFound }
        guard RecordLockPolicy.isLocked(lockedAt: record.lockedAt, now: clock()) else {
            throw VaultRepositoryError.recordNotLocked
        }
        // A correction is never edited: the same id again is a no-op.
        guard try item(kind: .correction, id: correction.id) == nil else { return }
        try upsert(correction)
        try commit()
    }

    func corrections(for recordID: UUID) throws -> [RecordCorrection] {
        try values(RecordCorrection.self, from: items(kind: .correction, ownerID: recordID))
            .sorted { $0.createdAt < $1.createdAt }
    }

    func incidents(for clientID: UUID) throws -> [Incident] {
        try values(Incident.self, from: items(kind: .incident, ownerID: clientID))
            .sorted { $0.occurredAt > $1.occurredAt }
    }

    func save(_ incident: Incident) throws {
        var stored = incident
        if let existing = try item(kind: .incident, id: incident.id).map({ try value(Incident.self, from: $0) }) {
            guard !RecordLockPolicy.isLocked(lockedAt: existing.lockedAt, now: clock()) else {
                throw VaultRepositoryError.recordLocked
            }
            stored.lockedAt = existing.lockedAt
        }
        try upsert(stored)
        try commit()
    }

    func setFollowUp(incidentID: UUID, needsFollowUp: Bool) throws {
        guard let found = try item(kind: .incident, id: incidentID) else { throw VaultRepositoryError.notFound }
        var incident = try value(Incident.self, from: found)
        guard incident.needsFollowUp != needsFollowUp else { return }
        incident.needsFollowUp = needsFollowUp
        try upsert(incident)
        try commit()
    }

    /// The clear part only, like `recordMarks()`: the queue asks on every change and never needs the note's text.
    func openFollowUps() throws -> [IncidentFollowUpMark] {
        try items(kind: .incident)
            .compactMap { try? VaultCoding.plainPart(IncidentFollowUpMark.self, from: $0.plain) }
            .filter(\.needsFollowUp)
    }

    func photos(for clientID: UUID) throws -> [Photo] {
        try values(Photo.self, from: items(kind: .photo, ownerID: clientID)).sorted { $0.takenAt < $1.takenAt }
    }

    func save(_ photo: Photo, data: PhotoData) throws {
        try upsert(photo)
        guard let stored = try item(kind: .photo, id: photo.id) else { throw VaultRepositoryError.notFound }
        let model = VaultKind.photo.rawValue
        stored.blob = try codec.sealData(data.image, model: model, id: photo.id, field: "image")
        stored.thumbnail = try codec.sealData(data.thumbnail, model: model, id: photo.id, field: "thumbnail")
        try commit()
    }

    func photoData(id: UUID) throws -> PhotoData {
        guard let stored = try item(kind: .photo, id: id), let blob = stored.blob,
              let thumbnail = stored.thumbnail else {
            throw VaultRepositoryError.notFound
        }
        let model = VaultKind.photo.rawValue
        do {
            return PhotoData(
                image: try codec.openData(blob, model: model, id: id, field: "image"),
                thumbnail: try codec.openData(thumbnail, model: model, id: id, field: "thumbnail")
            )
        } catch let error as VaultError {
            throw error
        } catch {
            throw VaultRepositoryError.unreadable
        }
    }

    /// Decrypts the thumbnail alone: a timeline of 200 photos never opens 200 full images.
    func photoThumbnail(id: UUID) throws -> Data {
        guard let stored = try item(kind: .photo, id: id), let thumbnail = stored.thumbnail else {
            throw VaultRepositoryError.notFound
        }
        do {
            return try codec.openData(thumbnail, model: VaultKind.photo.rawValue, id: id, field: "thumbnail")
        } catch let error as VaultError {
            throw error
        } catch {
            throw VaultRepositoryError.unreadable
        }
    }

    func deletePhoto(id: UUID) throws {
        try deleteEveryCopy(kind: .photo, id: id)
        try commit()
    }
}
