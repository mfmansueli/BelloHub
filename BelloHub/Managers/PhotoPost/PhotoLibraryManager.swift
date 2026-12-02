//
//  PhotoLibraryManager.swift
//  BelloHub
//

import Foundation
import Photos

/// The real Photos, with add-only access. The only file of the app that may name the photo library
/// (`scripts/check-privacy.sh`, rule 4b).
struct PhotoLibraryManager: PhotoLibrarySaving {
    func save(_ pictures: [Data]) async throws {
        guard await isAllowed() else { throw PhotoLibrarySaveError.refused }
        do {
            // One change for all of them: a carousel is never half saved.
            try await PHPhotoLibrary.shared().performChanges {
                for picture in pictures {
                    PHAssetCreationRequest.forAsset().addResource(with: .photo, data: picture, options: nil)
                }
            }
        } catch {
            throw PhotoLibrarySaveError.failed
        }
    }

    private func isAllowed() async -> Bool {
        var status = PHPhotoLibrary.authorizationStatus(for: .addOnly)
        if status == .notDetermined { status = await PHPhotoLibrary.requestAuthorization(for: .addOnly) }
        return status == .authorized || status == .limited
    }
}
