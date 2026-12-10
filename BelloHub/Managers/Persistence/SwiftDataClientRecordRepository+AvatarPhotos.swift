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

    func avatarPhotoOriginal(ownerID: UUID) throws -> AvatarPhotoOriginal? {
        guard let photo = try newestAvatarItem(ownerID: ownerID),
              let found = try original(ownerID: ownerID, photoID: photo.id) else { return nil }
        guard let blob = found.item.blob else { throw VaultRepositoryError.notFound }
        let image = try opening {
            try codec.openData(blob, model: Self.originalModel, id: found.item.id, field: "image")
        }
        return AvatarPhotoOriginal(image: image, crop: found.entry.crop)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) throws -> AvatarPhoto {
        try storeAvatarPhoto(ownerID: ownerID, data: data, original: nil)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, photoID: UUID) throws -> AvatarPhoto {
        try storeAvatarPhoto(ownerID: ownerID, data: data, original: nil, photoID: photoID)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, original: AvatarOriginalChange) throws -> AvatarPhoto {
        try storeAvatarPhoto(ownerID: ownerID, data: data, original: original)
    }

    func deleteAvatarPhoto(ownerID: UUID) throws {
        let found = try items(kind: .avatarPhoto, ownerID: ownerID) + items(kind: .avatarOriginal, ownerID: ownerID)
        guard !found.isEmpty else { return }
        delete(found)
        try commit()
    }

    // MARK: - Merge

    /// The merged client's photo, with its original, moves to the kept client only when she has none
    /// (`AvatarPhotoRules.kept`); otherwise both go. Called inside `mergeClient`, before its one commit.
    func mergeAvatarPhotos(keeping keptID: UUID, merging mergedID: UUID) throws {
        let merged = try items(kind: .avatarPhoto, ownerID: mergedID)
        let mergedOriginals = try items(kind: .avatarOriginal, ownerID: mergedID)
        guard !merged.isEmpty || !mergedOriginals.isEmpty else { return }
        guard !merged.isEmpty, try items(kind: .avatarPhoto, ownerID: keptID).isEmpty else {
            delete(merged + mergedOriginals)
            return
        }
        // Only the owner changes: the sealed bytes are bound to each item's id, which stays.
        for var photo in try values(AvatarPhoto.self, from: merged) {
            photo.ownerID = keptID
            try upsert(photo)
        }
        for var original in try values(AvatarOriginalItem.self, from: mergedOriginals) {
            original.ownerID = keptID
            try upsert(original)
        }
    }

    // MARK: - Private

    private static var avatarModel: String { VaultKind.avatarPhoto.rawValue }
    private static var originalModel: String { VaultKind.avatarOriginal.rawValue }

    private func storeAvatarPhoto(
        ownerID: UUID, data: PhotoData, original change: AvatarOriginalChange?, photoID: UUID? = nil
    ) throws -> AvatarPhoto {
        let previous = try items(kind: .avatarPhoto, ownerID: ownerID)
        let previousPhotoID = try newestAvatarItem(ownerID: ownerID)?.id
        let previousOriginals = try items(kind: .avatarOriginal, ownerID: ownerID)
        let photo = AvatarPhoto(id: photoID ?? UUID(), ownerID: ownerID, updatedAt: clock())
        try upsert(photo)
        guard let stored = try item(kind: .avatarPhoto, id: photo.id) else { throw VaultRepositoryError.notFound }
        stored.blob = try codec.sealData(data.image, model: Self.avatarModel, id: photo.id, field: "image")
        stored.thumbnail = try codec.sealData(data.thumbnail, model: Self.avatarModel, id: photo.id, field: "thumbnail")
        var kept: VaultItem?
        switch change {
        case .replace(let whole):
            let entry = AvatarOriginalItem(
                id: UUID(), ownerID: ownerID, photoID: photo.id, crop: whole.crop, updatedAt: clock()
            )
            try upsert(entry)
            guard let sealed = try item(kind: .avatarOriginal, id: entry.id) else {
                throw VaultRepositoryError.notFound
            }
            sealed.blob = try codec.sealData(whole.image, model: Self.originalModel, id: entry.id, field: "image")
            kept = sealed
        case .keep(let crop):
            if let previousPhotoID, let found = try original(ownerID: ownerID, photoID: previousPhotoID) {
                var moved = found.entry
                moved.photoID = photo.id
                moved.crop = crop
                moved.updatedAt = clock()
                try upsert(moved)
                kept = found.item
            }
        case nil:
            break
        }
        // The same id again (her other iPhone filed the same item first, D206) is this photo, not an older one.
        delete(previous.filter { $0.id != photo.id })
        delete(previousOriginals.filter { $0.id != kept?.id })
        try commit()
        return photo
    }

    private func newestAvatarItem(ownerID: UUID) throws -> VaultItem? {
        let found = try items(kind: .avatarPhoto, ownerID: ownerID)
        guard let newest = AvatarPhotoRules.newestPerOwner(try values(AvatarPhoto.self, from: found)).first else {
            return nil
        }
        return found.first { $0.id == newest.id }
    }

    /// The original kept for the square `photoID`, if any.
    private func original(ownerID: UUID, photoID: UUID) throws -> (entry: AvatarOriginalItem, item: VaultItem)? {
        let found = try items(kind: .avatarOriginal, ownerID: ownerID)
        guard let entry = try values(AvatarOriginalItem.self, from: found).first(where: { $0.photoID == photoID }),
              let stored = found.first(where: { $0.id == entry.id }) else { return nil }
        return (entry, stored)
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
