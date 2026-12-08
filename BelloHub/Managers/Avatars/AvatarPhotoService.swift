//
//  AvatarPhotoService.swift
//  BelloHub
//

import Foundation
import ImageIO
import Observation
import SwiftUI
import UIKit

/// The photos in the avatar circles (PHOTO-1): hers and her clients'. It knows who has a photo from one observation of
/// the vault's clear part, decrypts a small image only when a circle on screen asks for it, keeps a bounded number of
/// them in memory, and forgets everything when the app locks or she signs out (`stopListening`), like
/// `AgendaDigestService`.
///
/// Setting a photo runs it through `PhotoProcessing` first (`ImageIOPhotoProcessing.avatar`: 1024 px, a 160 px
/// thumbnail, re-encoded from bare pixels so no EXIF or location survives), then the vault seals it. The whole photo
/// the square was framed from goes through the same kind of pipeline (`ImageIOPhotoProcessing.avatarOriginal`, at most
/// 2048 px, no metadata) and is sealed beside it, only so Adjust framing can zoom out past the square (PHOTO-2, D112).
/// Nothing here talks to a server: the photos stay on the iPhone and in her private iCloud (D2, D102).
///
/// Read with `@Environment(AvatarPhotoService.self)`, optional in screens and previews that run without it.
@MainActor
@Observable
final class AvatarPhotoService {
    /// Owners with a photo, and the id of that photo: a new photo is a new id, so a circle reloads when it changes.
    private(set) var versions: [UUID: UUID] = [:]
    /// Owners whose photo is being prepared and saved right now.
    private(set) var saving: Set<UUID> = []
    private var thumbnails: [UUID: Thumbnail] = [:]

    @ObservationIgnored private var recency: [UUID] = []
    @ObservationIgnored private var loading: Set<UUID> = []
    private let vault: VaultService
    private let processing: any PhotoProcessing
    private let originalProcessing: any PhotoProcessing
    private let thumbnailLimit: Int
    private let listeners = TaskBag()
    private var isListening = false

    /// `thumbnailLimit` bounds the decoded thumbnails kept at once (about 100 KB each), the least recently shown going
    /// first.
    init(
        vault: VaultService, processing: any PhotoProcessing = ImageIOPhotoProcessing.avatar,
        originalProcessing: any PhotoProcessing = ImageIOPhotoProcessing.avatarOriginal, thumbnailLimit: Int = 150
    ) {
        self.vault = vault
        self.processing = processing
        self.originalProcessing = originalProcessing
        self.thumbnailLimit = thumbnailLimit
    }

    // MARK: - Listening

    /// Starts watching who has a photo. Safe to call again.
    func startListening() {
        guard !isListening, let repository = vault.repository else { return }
        isListening = true
        let stream = repository.avatarPhotos()
        listeners.add([
            Task { [weak self] in
                for await list in stream {
                    guard let self, !Task.isCancelled else { return }
                    apply(list)
                }
            }
        ])
    }

    /// Stops watching and drops every decrypted image from memory.
    func stopListening() {
        listeners.cancelAll()
        isListening = false
        versions = [:]
        saving = []
        thumbnails = [:]
        recency = []
        loading = []
    }

    // MARK: - Reading

    func hasPhoto(_ ownerID: UUID) -> Bool {
        versions[ownerID] != nil
    }

    /// The id of the owner's current photo, nil when there is none.
    func version(of ownerID: UUID) -> UUID? {
        versions[ownerID]
    }

    func isSaving(_ ownerID: UUID) -> Bool {
        saving.contains(ownerID)
    }

    /// The small image, once `loadThumbnail(for:)` has read it; nil while it loads and when there is no photo.
    func thumbnail(for ownerID: UUID) -> Image? {
        guard let version = versions[ownerID], let cached = thumbnails[ownerID], cached.version == version else {
            return nil
        }
        return cached.image
    }

    /// Decrypts the owner's small image into memory, once per photo.
    func loadThumbnail(for ownerID: UUID) async {
        guard let version = versions[ownerID], thumbnails[ownerID]?.version != version, !loading.contains(ownerID),
              let repository = vault.repository else { return }
        loading.insert(ownerID)
        defer { loading.remove(ownerID) }
        guard let data = try? await repository.avatarThumbnail(ownerID: ownerID), let image = UIImage(data: data),
              versions[ownerID] == version else { return }
        cache(Image(uiImage: image), version: version, for: ownerID)
    }

    /// The full photo, scaled down to `maxPixelSide` on its longest side when given (a large circle), or as stored
    /// (the full-screen view). Not kept: the caller holds it while it is on screen.
    func image(for ownerID: UUID, maxPixelSide: CGFloat? = nil) async -> Image? {
        guard let data = await photoData(for: ownerID) else { return nil }
        let decoded = await Self.decode(data, maxPixelSide: maxPixelSide)
        return decoded.map { Image(uiImage: $0) }
    }

    /// The stored square's bytes, decrypted into memory: what the Move and scale step reframes when no original was
    /// kept (a photo saved before PHOTO-2 kept them). Not kept: the step holds them while it is open.
    func photoData(for ownerID: UUID) async -> Data? {
        guard versions[ownerID] != nil, let repository = vault.repository else { return nil }
        return try? await repository.avatarPhotoData(ownerID: ownerID)?.image
    }

    /// The whole photo the owner's square was framed from, and where the square sits in it, decrypted into memory for
    /// Adjust framing (PHOTO-2); nil when there is no photo or no original was kept. Not kept here either.
    func original(for ownerID: UUID) async -> AvatarPhotoOriginal? {
        guard versions[ownerID] != nil, let repository = vault.repository else { return nil }
        return try? await repository.avatarPhotoOriginal(ownerID: ownerID)
    }

    // MARK: - Changing

    /// Prepares the framed photo and saves it as the owner's, in place of any earlier one, with the whole photo it was
    /// framed from (`original`; a `.replace` is prepared here too, so its bytes may be the full-size source). The
    /// circle shows it at once. `photoID`: the id a photo a client sent takes from its mailbox item (D206). Throws
    /// `AvatarPhotoFailure`.
    func setPhoto(
        _ source: Data, for ownerID: UUID, original: AvatarOriginalChange? = nil, photoID: UUID? = nil
    ) async throws(AvatarPhotoFailure) {
        guard let repository = vault.repository else { throw .notSaved }
        saving.insert(ownerID)
        defer { saving.remove(ownerID) }
        let prepared: PhotoData
        var change = original
        do {
            prepared = try await processing.process(source)
            if case .replace(let whole) = original {
                let kept = try await originalProcessing.process(whole.image).image
                change = .replace(AvatarPhotoOriginal(image: kept, crop: whole.crop))
            }
        } catch {
            throw .unusable
        }
        let photo: AvatarPhoto
        do {
            if let change {
                photo = try await repository.saveAvatarPhoto(ownerID: ownerID, data: prepared, original: change)
            } else if let photoID {
                photo = try await repository.saveAvatarPhoto(ownerID: ownerID, data: prepared, photoID: photoID)
            } else {
                photo = try await repository.saveAvatarPhoto(ownerID: ownerID, data: prepared)
            }
        } catch {
            throw .notSaved
        }
        versions[ownerID] = photo.id
        if let image = UIImage(data: prepared.thumbnail) {
            cache(Image(uiImage: image), version: photo.id, for: ownerID)
        }
    }

    /// Removes the owner's photo and the original kept with it; the circle goes back to the initials.
    func removePhoto(for ownerID: UUID) async throws(AvatarPhotoFailure) {
        guard let repository = vault.repository else { throw .notRemoved }
        do {
            try await repository.deleteAvatarPhoto(ownerID: ownerID)
        } catch {
            throw .notRemoved
        }
        versions[ownerID] = nil
        thumbnails[ownerID] = nil
        recency.removeAll { $0 == ownerID }
    }

    // MARK: - Private

    private struct Thumbnail {
        let version: UUID
        let image: Image
    }

    private func apply(_ photos: [AvatarPhoto]) {
        versions = Dictionary(photos.map { ($0.ownerID, $0.id) }, uniquingKeysWith: { first, _ in first })
        thumbnails = thumbnails.filter { versions[$0.key] == $0.value.version }
        recency.removeAll { thumbnails[$0] == nil }
    }

    private func cache(_ image: Image, version: UUID, for ownerID: UUID) {
        thumbnails[ownerID] = Thumbnail(version: version, image: image)
        recency.removeAll { $0 == ownerID }
        recency.append(ownerID)
        while recency.count > thumbnailLimit {
            thumbnails[recency.removeFirst()] = nil
        }
    }

    /// Decodes off the main actor; ImageIO scales a large circle's image down without decoding it at full size.
    private nonisolated static func decode(_ data: Data, maxPixelSide: CGFloat?) async -> UIImage? {
        await Task.detached(priority: .userInitiated) { () -> UIImage? in
            guard let maxPixelSide else { return UIImage(data: data) }
            guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceShouldCacheImmediately: true,
                kCGImageSourceThumbnailMaxPixelSize: max(1, Int(maxPixelSide.rounded(.up)))
            ]
            return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary).map { UIImage(cgImage: $0) }
        }.value
    }
}
