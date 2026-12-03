//
//  TreatmentFlowViewModel+Photos.swift
//  BelloHub
//

import Foundation

/// Photos of the visit, taken or imported at any moment: before the form is filled, in the middle, or after it is
/// finalized. Every photo is processed by `PhotoProcessing` (size, no metadata, thumbnail) and saved at once through
/// the vault, tied to this client and this record by its id; nothing goes to the photo library. The draft is stored
/// first when it does not exist yet, so a photo never points to a record that is not there.
extension TreatmentFlowViewModel {
    /// The latest before and after, for the side-by-side preview.
    var pair: (before: FlowPhoto?, after: FlowPhoto?) {
        let found = PhotoConsentRules.pair(photos.map(\.photo))
        return (photos.first { $0.id == found.before?.id }, photos.first { $0.id == found.after?.id })
    }

    /// The kind the camera or the library proposes next (`PhotoKindRules`).
    var nextPhotoKind: PhotoKind {
        PhotoKindRules.suggested(
            existing: photos.map(\.photo.kind), hasSessionPlan: PhotoKindRules.hasSessionPlan(planChoices.map(\.plan))
        )
    }

    /// The light and zoom a new photo of `kind` copies; nil when it is taken with automatic light.
    func matchingSettings(for kind: PhotoKind) -> CaptureSettings? {
        CaptureMatchRules.settings(for: kind, thisVisit: photos.map(\.photo))
    }

    /// Prepares and saves one photo. Returns whether it worked; on failure `failure` is `.photo` (or `.save` when the
    /// draft could not be stored) and no photo was saved. An imported one keeps the day it was taken (D143r).
    @discardableResult
    func addPhoto(
        _ source: Data, kind: PhotoKind, visibility: PhotoVisibility = .professionalOnly,
        captureSettings: CaptureSettings? = nil, isImported: Bool = false
    ) async -> Bool {
        guard let repository else { return false }
        isProcessingPhoto = true
        failure = nil
        defer { isProcessingPhoto = false }
        do {
            let data = try await photoProcessing.process(source)
            guard await ensureStored() else { return false }
            let takenAt = isImported
                ? ImportedPhotoDateRules.takenAt(
                    written: photoProcessing.takenDate(of: source), visit: performedAt, earlier: photos.count,
                    now: now(), calendar: .current
                )
                : now()
            let photo = Photo(
                id: makeID(), clientID: clientID, recordID: recordID, takenAt: takenAt, kind: kind,
                visibility: visibility, captureSettings: captureSettings
            )
            try await repository.save(photo, data: data)
            photos.append(FlowPhoto(photo: photo, data: data))
            if case .idle = autosave { autosave = .saved(now()) }
            return true
        } catch {
            failure = .photo
            await removeIfEmpty()
            return false
        }
    }

    func setVisibility(_ visibility: PhotoVisibility, for id: UUID) async {
        guard let repository, let index = photos.firstIndex(where: { $0.id == id }) else { return }
        var changed = photos[index]
        changed.photo.visibility = visibility
        do {
            try await repository.save(changed.photo, data: changed.data)
            photos[index] = changed
            // W44: nothing on the tile shows who can see it, so the pill says it changed.
            toasts.show(RecordToast.photoUpdated)
        } catch {
            toasts.show(RecordToast.photoChangeFailed, kind: .problem)
        }
    }

    func setKind(_ kind: PhotoKind, for id: UUID) async {
        guard let repository, let index = photos.firstIndex(where: { $0.id == id }) else { return }
        var changed = photos[index]
        changed.photo.kind = kind
        do {
            try await repository.save(changed.photo, data: changed.data)
            photos[index] = changed
        } catch {
            toasts.show(RecordToast.photoChangeFailed, kind: .problem)
        }
    }

    /// Removes a photo of a visit still open. A locked record keeps its photos: what it showed stays as it was.
    /// W45: it went with one tap and no question, so the pill offers Undo, which saves the same photo again.
    func deletePhoto(_ id: UUID) async {
        guard let repository, !isLocked, let removed = photos.first(where: { $0.id == id }) else { return }
        do {
            try await repository.deletePhoto(id: id)
            photos.removeAll { $0.id == id }
            await removeIfEmpty()
            toasts.show(TreatmentToast.photoDeleted, action: ToastAction(.undo) { [weak self] in
                guard let self else { return }
                Task { await self.restorePhoto(removed) }
            })
        } catch {
            toasts.show(RecordToast.photoChangeFailed, kind: .problem)
        }
    }

    /// The toast's Undo of `deletePhoto`. Why a second save and not a delayed delete: the processed photo (no
    /// metadata) is still in memory, so saving it again is exact, and the vault never holds a photo she was told was
    /// deleted if the app stops before the toast leaves.
    func restorePhoto(_ removed: FlowPhoto) async {
        guard let repository, !isLocked, !photos.contains(where: { $0.id == removed.id }) else { return }
        do {
            guard await ensureStored() else { throw VaultRepositoryError.unavailable }
            try await repository.save(removed.photo, data: removed.data)
            photos.append(removed)
            photos.sort { $0.photo.takenAt < $1.photo.takenAt }
            toasts.show(TreatmentToast.photoBack, feedback: .undone)
        } catch {
            toasts.show(TreatmentToast.photoChangeFailed, kind: .problem)
        }
    }

    /// A draft stored only to hold a photo leaves no trace once that photo is gone (it failed to save, or she removed
    /// it) and nothing else was written.
    private func removeIfEmpty() async {
        guard let repository, !hasContent, savedRecord?.isDraft == true else { return }
        guard (try? await repository.deleteDraft(id: recordID)) != nil else { return }
        savedRecord = nil
        autosave = .idle
    }
}
