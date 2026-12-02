//
//  InMemoryClientRecordRepository+Photos.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The photo part of `TreatmentRepository`, in memory.
extension InMemoryClientRecordRepository {
    func photos(for clientID: UUID) -> [Photo] {
        photosByID.values.filter { $0.clientID == clientID }.sorted { $0.takenAt < $1.takenAt }
    }

    func setFailsPhotoWrites(_ fails: Bool) {
        failsPhotoWrites = fails
    }

    func save(_ photo: Photo, data: PhotoData) throws {
        if failsPhotoWrites { throw VaultRepositoryError.unavailable }
        photosByID[photo.id] = photo
        photoDataByID[photo.id] = data
        changes.notify()
    }

    func photoData(id: UUID) throws -> PhotoData {
        guard let data = photoDataByID[id] else { throw VaultRepositoryError.notFound }
        return data
    }

    func deletePhoto(id: UUID) throws {
        if failsPhotoWrites { throw VaultRepositoryError.unavailable }
        photosByID[id] = nil
        photoDataByID[id] = nil
        changes.notify()
    }
}
#endif
