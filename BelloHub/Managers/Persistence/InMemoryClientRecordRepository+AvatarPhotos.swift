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

    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) -> AvatarPhoto {
        let photo = AvatarPhoto(id: UUID(), ownerID: ownerID, updatedAt: clock())
        avatarPhotosByOwner[ownerID] = photo
        avatarDataByOwner[ownerID] = data
        changes.notify()
        return photo
    }

    func deleteAvatarPhoto(ownerID: UUID) {
        guard avatarPhotosByOwner.removeValue(forKey: ownerID) != nil else { return }
        avatarDataByOwner[ownerID] = nil
        changes.notify()
    }

    /// The same rule as the SwiftData vault: the kept client's own photo wins, otherwise the merged one moves.
    func mergeAvatarPhotos(keeping keptID: UUID, merging mergedID: UUID) {
        let mergedData = avatarDataByOwner.removeValue(forKey: mergedID)
        guard var photo = avatarPhotosByOwner.removeValue(forKey: mergedID),
              let mergedData, avatarPhotosByOwner[keptID] == nil else { return }
        photo.ownerID = keptID
        avatarPhotosByOwner[keptID] = photo
        avatarDataByOwner[keptID] = mergedData
    }
}
#endif
