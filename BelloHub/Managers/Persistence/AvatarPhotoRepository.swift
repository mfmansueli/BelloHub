//
//  AvatarPhotoRepository.swift
//  BelloHub
//

import Foundation

/// The photos in the avatar circles (PHOTO-1): hers and her clients'. Stored as their own vault kind
/// (`VaultKind.avatarPhoto`), with the picture sealed in the same columns as a treatment photo, so the CloudKit
/// schema is unchanged. A client's photo goes with the client (`deleteClient`), moves with a merge, and every photo
/// goes with the account (`wipeEverything`). Beside each square the vault can keep the whole photo it was framed from
/// (PHOTO-2, `AvatarPhotoOriginal`, kind `avatarOriginal`), which follows the square everywhere: replaced, removed,
/// deleted, wiped and merged with it.
protocol AvatarPhotoRepository: Sendable {
    /// Who has a photo, now and again after every change: the clear part only, nothing is decrypted.
    func avatarPhotos() -> AsyncStream<[AvatarPhoto]>
    /// One photo per owner (`AvatarPhotoRules.newestPerOwner`).
    func allAvatarPhotos() async throws -> [AvatarPhoto]
    /// The full image and the small one, decrypted; nil when the owner has no photo.
    func avatarPhotoData(ownerID: UUID) async throws -> PhotoData?
    /// Only the small image, for lists; nil when the owner has no photo.
    func avatarThumbnail(ownerID: UUID) async throws -> Data?
    /// The whole photo the owner's square was framed from, decrypted, and where the square sits in it; nil when the
    /// owner has no photo, or only one saved without an original.
    func avatarPhotoOriginal(ownerID: UUID) async throws -> AvatarPhotoOriginal?
    /// Replaces the owner's photo (any older one goes, its original too) and returns the new one. The bytes are sealed
    /// before they reach the store.
    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData) async throws -> AvatarPhoto
    /// Like `saveAvatarPhoto(ownerID:data:)`, with the photo's id given: a photo a client sent takes its id from the
    /// mailbox item (D206), so two iPhones that file it make one record.
    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, photoID: UUID) async throws -> AvatarPhoto
    /// Replaces the owner's photo like `saveAvatarPhoto(ownerID:data:)`, and stores, or keeps, the whole photo it was
    /// framed from (`original`). Keeping an original the owner does not have keeps none.
    @discardableResult
    func saveAvatarPhoto(ownerID: UUID, data: PhotoData, original: AvatarOriginalChange) async throws -> AvatarPhoto
    /// Removes the owner's photo and its original. An owner with none changes nothing.
    func deleteAvatarPhoto(ownerID: UUID) async throws
}

extension AvatarPhotoRepository {
    /// Whether the owner has a photo now, from the clear part only (nothing is decrypted). False when it cannot be
    /// read: the callers only use it to skip a question (D177), never to delete anything.
    func hasAvatarPhoto(ownerID: UUID) async -> Bool {
        (try? await allAvatarPhotos())?.contains { $0.ownerID == ownerID } ?? false
    }
}
