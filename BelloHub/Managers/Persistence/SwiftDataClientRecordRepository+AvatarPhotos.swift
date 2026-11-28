//
//  SwiftDataClientRecordRepository+AvatarPhotos.swift
//  BelloHub
//

import Foundation

extension SwiftDataClientRecordRepository {
    nonisolated func avatarPhotos() -> AsyncStream<[AvatarPhoto]> {
        changes.stream { [self] in (try? await allAvatarPhotos()) ?? [] }
    }

    func allAvatarPhotos() throws -> [AvatarPhoto] {
        AvatarPhotoRules.newestPerOwner(try values(AvatarPhoto.self, from: items(kind: .avatarPhoto)))
    }

    func avatarPhotoData(ownerID: UUID) throws -> PhotoData? {
        guard let stored = try newestAvatarItem(ownerID: ownerID) else { return nil }
        guard let blob = stored.blob, let thumbnail = stored.thumbnail else { throw VaultRepositoryError.notFound }
        return try opening {
            PhotoData(
                image: try codec.openData(blob, model: Self.avatarModel, id: stored.id, field: "image"),
                thumbnail: try codec.openData(thumbnail, model: Self.avatarModel, id: stored.id, field: "thumbnail")
            )
        }
    }

    func avatarThumbnail(ownerID: UUID) throws -> Data? {
        guard let stored = try newestAvatarItem(ownerID: ownerID) else { return nil }
        guard let thumbnail = stored.thumbnail else { throw VaultRepositoryError.notFound }
        return try opening {
            try codec.openData(thumbnail, model: Self.avatarModel, id: stored.id, field: "thumbnail")
        }
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) throws -> AvatarPhoto {
        let previous = try items(kind: .avatarPhoto, ownerID: ownerID)
        let photo = AvatarPhoto(id: UUID(), ownerID: ownerID, updatedAt: clock())
        try upsert(photo)
        guard let stored = try item(kind: .avatarPhoto, id: photo.id) else { throw VaultRepositoryError.notFound }
        stored.blob = try codec.sealData(data.image, model: Self.avatarModel, id: photo.id, field: "image")
        stored.thumbnail = try codec.sealData(data.thumbnail, model: Self.avatarModel, id: photo.id, field: "thumbnail")
        delete(previous)
        try commit()
        return photo
    }

    func deleteAvatarPhoto(ownerID: UUID) throws {
        let found = try items(kind: .avatarPhoto, ownerID: ownerID)
        guard !found.isEmpty else { return }
        delete(found)
        try commit()
    }

    // MARK: - Merge

    /// The merged client's photo moves to the kept client only when she has none (`AvatarPhotoRules.kept`); otherwise
    /// it goes. Called inside `mergeClient`, before its one commit.
    func mergeAvatarPhotos(keeping keptID: UUID, merging mergedID: UUID) throws {
        let merged = try items(kind: .avatarPhoto, ownerID: mergedID)
        guard !merged.isEmpty else { return }
        guard try items(kind: .avatarPhoto, ownerID: keptID).isEmpty else {
            delete(merged)
            return
        }
        // Only the owner changes: the sealed bytes are bound to the photo's id, which stays.
        for var photo in try values(AvatarPhoto.self, from: merged) {
            photo.ownerID = keptID
            try upsert(photo)
        }
    }

    // MARK: - Private

    private static var avatarModel: String { VaultKind.avatarPhoto.rawValue }

    private func newestAvatarItem(ownerID: UUID) throws -> VaultItem? {
        let found = try items(kind: .avatarPhoto, ownerID: ownerID)
        guard let newest = AvatarPhotoRules.newestPerOwner(try values(AvatarPhoto.self, from: found)).first else {
            return nil
        }
        return found.first { $0.id == newest.id }
    }

    private func opening<Value>(_ body: () throws -> Value) throws -> Value {
        do {
            return try body()
        } catch let error as VaultError {
            throw error
        } catch {
            throw VaultRepositoryError.unreadable
        }
    }
}
