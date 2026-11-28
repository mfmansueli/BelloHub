//
//  AvatarOriginalItem.swift
//  BelloHub
//

import Foundation

/// The clear part of a kept original (`AvatarPhotoOriginal`, PHOTO-2): who it belongs to, which square it was framed
/// for, and where that square sits. The picture is sealed in the item's `blob` like an avatar photo's. Vault kind
/// `avatarOriginal`: a new `kindRaw` and no new CloudKit field, so no Production schema deploy.
///
/// It belongs to one square (`photoID`): an original whose square was replaced on another iPhone while they were
/// apart is not offered for that newer square, so Adjust framing never brings back a photo she replaced.
struct AvatarOriginalItem: VaultStorable, Hashable {
    static var kind: VaultKind { .avatarOriginal }

    let id: UUID
    /// The client's id, or her profile's id, like the square's.
    var ownerID: UUID
    /// The `AvatarPhoto.id` of the square framed from it.
    var photoID: UUID
    /// Where that square sits, as fractions of the original (an `AvatarFraming.cropRect`). Not sensitive: four numbers.
    var crop: CGRect
    var updatedAt: Date

    var index: VaultIndex {
        VaultIndex(ownerID: ownerID, secondaryID: photoID, dateA: updatedAt)
    }
}
