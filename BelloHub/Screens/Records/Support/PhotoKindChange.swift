//
//  PhotoKindChange.swift
//  BelloHub
//

import Foundation

/// "Type" of a saved photo, changed from a long press or from the viewer (D143d): the one path the client's photos,
/// the visit's details and the photo viewer share, with the words each outcome raises.
@MainActor
enum PhotoKindChange {
    /// The photo as saved, or nil when nothing changed. A closed vault, a photo that went or a failed save says so in
    /// a toast; a change that worked shows in place and is only announced to VoiceOver (as who can see it, W55).
    static func perform(
        _ kind: PhotoKind, of photo: Photo, repository: (any ClientRecordRepository)?, toasts: ToastService?
    ) async -> Photo? {
        guard kind != photo.kind else { return nil }
        do {
            guard let repository else { throw VaultRepositoryError.unavailable }
            let saved = try await repository.setKind(kind, of: photo)
            toasts?.announce(RecordToast.photoUpdated, haptic: true)
            return saved
        } catch {
            toasts?.show(RecordToast.photoChangeFailed, kind: .problem)
            return nil
        }
    }
}
