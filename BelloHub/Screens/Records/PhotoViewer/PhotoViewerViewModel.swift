//
//  PhotoViewerViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the photo viewer (CLI-09, WORK-11): the client's photos the viewer was opened with, read from
/// the vault, who can see each one and, for a shared photo with a consent in force, a protected temporary file for the
/// share sheet that is deleted as soon as the sheet closes (docs/06 section 4.4). Nothing is written to the camera
/// roll.
@MainActor
@Observable
final class PhotoViewerViewModel {
    enum Phase: Equatable {
        case loading
        case empty
        case failed
        case loaded
    }

    let request: PhotoViewerRequest
    private(set) var phase: Phase = .loading
    private(set) var photos: [Photo] = []
    private(set) var hasPhotoConsent = false
    private(set) var isWorking = false
    private(set) var errorMessage: String?
    /// The photo on screen.
    var currentID: UUID
    /// The file the share sheet is showing; removed when it closes.
    private(set) var sharing: ProtectedTemporaryFile?

    private let vault: VaultService
    private let toasts: ToastService
    private var imageCache = PhotoMemoryCache()

    init(request: PhotoViewerRequest, vault: VaultService, toasts: ToastService = ToastService()) {
        self.request = request
        self.vault = vault
        self.toasts = toasts
        currentID = request.startID
    }

    // MARK: - Derived

    var current: Photo? { photos.first { $0.id == currentID } ?? photos.first }

    var position: (index: Int, count: Int)? {
        guard let current, let index = photos.firstIndex(of: current) else { return nil }
        return (index + 1, photos.count)
    }

    func visibilityOptions(for photo: Photo) -> [PhotoVisibility] {
        PhotoComparisonRules.visibilityOptions(for: photo, hasConsent: hasPhotoConsent)
    }

    func canShare(_ photo: Photo) -> Bool {
        PhotoViewerRules.canShare(photo, hasConsent: hasPhotoConsent)
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            phase = .failed
            return
        }
        do {
            let all = try await repository.photos(for: request.clientID)
            photos = PhotoViewerRules.ordered(request.photoIDs, from: all)
            hasPhotoConsent = PhotoConsentRules.latestPhotoConsent(
                try await repository.consents(for: request.clientID)
            ) != nil
            phase = photos.isEmpty ? .empty : .loaded
        } catch {
            phase = .failed
        }
    }

    /// The decrypted photo; only the last few opened stay in memory (`PhotoMemoryCache`).
    func imageData(for photo: Photo) async -> PhotoData? {
        if let cached = imageCache.photo(photo.id) { return cached }
        guard let repository = vault.repository, let data = try? await repository.photoData(id: photo.id) else {
            return nil
        }
        imageCache.store(data, for: photo.id)
        return data
    }

    // MARK: - Visibility

    func setVisibility(_ visibility: PhotoVisibility, of photo: Photo) {
        Task { await setVisibilityAsync(visibility, of: photo) }
    }

    func setVisibilityAsync(_ visibility: PhotoVisibility, of photo: Photo) async {
        guard !isWorking, visibility != photo.visibility,
              PhotoConsentRules.visibility(requested: visibility, hasConsent: hasPhotoConsent) == visibility
        else { return }
        guard let repository = vault.repository else {
            // W55: the vault is closed; this used to do nothing.
            toasts.show(RecordToast.photoChangeFailed, kind: .problem)
            return
        }
        isWorking = true
        defer { isWorking = false }
        guard let data = await imageData(for: photo) else {
            errorMessage = String(interface: LocalizedStringResource("recordHistory.error.save"))
            return
        }
        var changed = photo
        changed.visibility = visibility
        do {
            try await repository.save(changed, data: data)
            if let index = photos.firstIndex(where: { $0.id == photo.id }) { photos[index] = changed }
            errorMessage = nil
            // W55: the picker shows the new value; VoiceOver hears it.
            toasts.announce(RecordToast.photoUpdated, haptic: true)
        } catch {
            errorMessage = String(interface: LocalizedStringResource("recordHistory.error.save"))
        }
    }

    // MARK: - Kind

    func setKind(_ kind: PhotoKind, of photo: Photo) {
        Task { await setKindAsync(kind, of: photo) }
    }

    /// What the photo shows (D143d), changed after the visit's lock too. The viewer stays on the photo.
    func setKindAsync(_ kind: PhotoKind, of photo: Photo) async {
        guard !isWorking else { return }
        isWorking = true
        defer { isWorking = false }
        guard let saved = await PhotoKindChange.perform(
            kind, of: photo, repository: vault.repository, toasts: toasts
        ) else { return }
        if let index = photos.firstIndex(where: { $0.id == saved.id }) { photos[index] = saved }
    }

    // MARK: - Sharing

    func share(_ photo: Photo) {
        Task { await shareAsync(photo) }
    }

    func shareAsync(_ photo: Photo) async {
        guard canShare(photo), sharing == nil else { return }
        guard let data = await imageData(for: photo) else {
            // W56: the photo could not be read; the Share button used to do nothing.
            toasts.show(RecordToast.photoUnreadable, kind: .problem)
            return
        }
        do {
            sharing = try ProtectedTemporaryFile.write(data.image, named: PhotoViewerRules.shareFileName(photo))
            errorMessage = nil
        } catch {
            errorMessage = String(interface: LocalizedStringResource("photoViewer.error.share"))
        }
    }

    /// The share sheet closed, shared or not: the file is gone.
    func shareFinished() {
        sharing?.remove()
        sharing = nil
    }

    func dismissError() {
        errorMessage = nil
    }
}
