//
//  InMemoryClientRecordRepository+AvatarPhotos.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    nonisolated func avatarPhotos() -> AsyncStream<[AvatarPhoto]> {
        changes.stream { [self] in await allAvatarPhotos() }
    }

    func allAvatarPhotos() -> [AvatarPhoto] {
        AvatarPhotoRules.newestPerOwner(Array(avatarPhotosByOwner.values))
    }

    func avatarPhotoData(ownerID: UUID) -> PhotoData? {
        avatarDataByOwner[ownerID]
    }

    func avatarThumbnail(ownerID: UUID) -> Data? {
        avatarDataByOwner[ownerID]?.thumbnail
    }

    func avatarPhotoOriginal(ownerID: UUID) -> AvatarPhotoOriginal? {
        guard let photo = avatarPhotosByOwner[ownerID], let kept = avatarOriginalsByOwner[ownerID],
              kept.entry.photoID == photo.id else { return nil }
        return AvatarPhotoOriginal(image: kept.image, crop: kept.entry.crop)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) -> AvatarPhoto {
        storeAvatarPhoto(ownerID: ownerID, data: data, original: nil)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, photoID: UUID) -> AvatarPhoto {
        storeAvatarPhoto(ownerID: ownerID, data: data, original: nil, photoID: photoID)
    }

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, original: AvatarOriginalChange) -> AvatarPhoto {
        storeAvatarPhoto(ownerID: ownerID, data: data, original: original)
    }

    func deleteAvatarPhoto(ownerID: UUID) {
        let hadOriginal = avatarOriginalsByOwner.removeValue(forKey: ownerID) != nil
        guard avatarPhotosByOwner.removeValue(forKey: ownerID) != nil || hadOriginal else { return }
        avatarDataByOwner[ownerID] = nil
        changes.notify()
    }

    /// The same rule as the SwiftData vault: the kept client's own photo wins, otherwise the merged one moves, with
    /// its original.
    func mergeAvatarPhotos(keeping keptID: UUID, merging mergedID: UUID) {
        let mergedData = avatarDataByOwner.removeValue(forKey: mergedID)
        let mergedOriginal = avatarOriginalsByOwner.removeValue(forKey: mergedID)
        guard var photo = avatarPhotosByOwner.removeValue(forKey: mergedID),
              let mergedData, avatarPhotosByOwner[keptID] == nil else { return }
        photo.ownerID = keptID
        avatarPhotosByOwner[keptID] = photo
        avatarDataByOwner[keptID] = mergedData
        if var original = mergedOriginal {
            original.entry.ownerID = keptID
            avatarOriginalsByOwner[keptID] = original
        }
    }

    // MARK: - Private

    private func storeAvatarPhoto(
        ownerID: UUID, data: PhotoData, original change: AvatarOriginalChange?, photoID: UUID? = nil
    ) -> AvatarPhoto {
        let previousID = avatarPhotosByOwner[ownerID]?.id
        let photo = AvatarPhoto(id: photoID ?? UUID(), ownerID: ownerID, updatedAt: clock())
        switch change {
        case .replace(let whole):
            let entry = AvatarOriginalItem(
                id: UUID(), ownerID: ownerID, photoID: photo.id, crop: whole.crop, updatedAt: clock()
            )
            avatarOriginalsByOwner[ownerID] = (entry, whole.image)
        case .keep(let crop):
            if var kept = avatarOriginalsByOwner[ownerID], kept.entry.photoID == previousID {
                kept.entry.photoID = photo.id
                kept.entry.crop = crop
                kept.entry.updatedAt = clock()
                avatarOriginalsByOwner[ownerID] = kept
            } else {
                avatarOriginalsByOwner[ownerID] = nil
            }
        case nil:
            avatarOriginalsByOwner[ownerID] = nil
        }
        avatarPhotosByOwner[ownerID] = photo
        avatarDataByOwner[ownerID] = data
        changes.notify()
        return photo
    }
}
#endif
