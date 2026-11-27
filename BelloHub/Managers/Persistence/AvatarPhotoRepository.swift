//
//  AvatarPhotoRepository.swift
//  BelloHub
//

import Foundation

/// The photos in the avatar circles (PHOTO-1): hers and her clients'. Stored as their own vault kind
/// (`VaultKind.avatarPhoto`), with the picture sealed in the same columns as a treatment photo, so the CloudKit
/// schema is unchanged. A client's photo goes with the client (`deleteClient`), moves with a merge, and every photo
/// goes with the account (`wipeEverything`).
protocol AvatarPhotoRepository: Sendable {
    /// Who has a photo, now and again after every change: the clear part only, nothing is decrypted.
    func avatarPhotos() -> AsyncStream<[AvatarPhoto]>
    /// One photo per owner (`AvatarPhotoRules.newestPerOwner`).
    func allAvatarPhotos() async throws -> [AvatarPhoto]
    /// The full image and the small one, decrypted; nil when the owner has no photo.
    func avatarPhotoData(ownerID: UUID) async throws -> PhotoData?
    /// Only the small image, for lists; nil when the owner has no photo.
    func avatarThumbnail(ownerID: UUID) async throws -> Data?
    /// Replaces the owner's photo (any older one goes) and returns the new one. The bytes are sealed before they
    /// reach the store.
    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) async throws -> AvatarPhoto
    /// Removes the owner's photo. An owner with none changes nothing.
    func deleteAvatarPhoto(ownerID: UUID) async throws
}
