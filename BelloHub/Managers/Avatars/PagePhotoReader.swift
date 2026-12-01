//
//  PagePhotoReader.swift
//  BelloHub
//

import Foundation

/// Reads HER OWN avatar photo for the booking page (WEB-1): only the photo owned by her profile's id, never a client's,
/// and makes it the page photo once per photo (the publisher asks on every vault change, and decrypting and re-encoding
/// a photo each time would be waste). A new photo is a new `AvatarPhoto.id`, so a change or a removal is seen at the
/// next publish. Holds one small JPEG; `forget()` drops it.
@MainActor
final class PagePhotoReader {
    private let encoding: any PagePhotoEncoding
    private var cached: (photoID: UUID, jpeg: Data?)?

    init(encoding: any PagePhotoEncoding = ImageIOPagePhotoEncoding()) {
        self.encoding = encoding
    }

    // MARK: - Reading

    /// The page photo of `profileID` (her profile's id), or nil when she has none or it cannot be made. Throws when
    /// the vault cannot say who has a photo, like the other reads of a publish.
    func photo(profileID: UUID, in repository: any AvatarPhotoRepository) async throws -> Data? {
        let photos = try await repository.allAvatarPhotos()
        guard let mine = photos.first(where: { $0.ownerID == profileID }) else {
            cached = nil
            return nil
        }
        if let cached, cached.photoID == mine.id { return cached.jpeg }
        guard let stored = try? await repository.avatarPhotoData(ownerID: profileID)?.image else { return nil }
        let jpeg = await encoding.pagePhoto(from: stored)
        cached = (mine.id, jpeg)
        return jpeg
    }

    /// Drops the cached photo (the source was told to forget the session).
    func forget() {
        cached = nil
    }
}
