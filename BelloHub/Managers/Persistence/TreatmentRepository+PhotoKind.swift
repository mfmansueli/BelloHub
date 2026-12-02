//
//  TreatmentRepository+PhotoKind.swift
//  BelloHub
//

import Foundation

extension TreatmentRepository {
    /// Changes what a saved photo shows (before, after, progress; D143d), through the same save as its visibility. The
    /// kind is the photo's metadata, not the visit's record, so it changes after the 24-hour lock too, as who can see
    /// it already does, and like that it is no correction in the record's history. The photo is read again first, so a
    /// visibility changed elsewhere meanwhile stays. Throws `notFound` when the photo is gone.
    func setKind(_ kind: PhotoKind, of photo: Photo) async throws -> Photo {
        guard var stored = try await photos(for: photo.clientID).first(where: { $0.id == photo.id }) else {
            throw VaultRepositoryError.notFound
        }
        guard stored.kind != kind else { return stored }
        stored.kind = kind
        try await save(stored, data: try await photoData(id: photo.id))
        return stored
    }
}
