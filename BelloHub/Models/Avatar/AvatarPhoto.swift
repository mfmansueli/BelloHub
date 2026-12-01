//
//  AvatarPhoto.swift
//  BelloHub
//

import Foundation

/// The photo in an avatar circle: hers (owned by her profile's id) or one client's (owned by the client's id). One per
/// owner. Only who and when are here, in the clear; the picture itself (`PhotoData`: a full image and a small one for
/// lists) is sealed by the vault like a treatment photo (D26) and never leaves the iPhone and her private iCloud
/// (D2, D102): not a push, not a toast. The one exception is HER OWN photo, which she may show on her booking page
/// (D109, `PagePhoto`): a small copy made for the page, never a client's photo.
///
/// A new photo is a new id, so a screen holding the old picture knows it changed. Two iPhones that both set a photo
/// while apart can leave two for one owner; the newest wins (`AvatarPhotoRules.newestPerOwner`).
struct AvatarPhoto: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    /// The client's id, or her profile's id for her own photo.
    var ownerID: UUID
    var updatedAt: Date
}
