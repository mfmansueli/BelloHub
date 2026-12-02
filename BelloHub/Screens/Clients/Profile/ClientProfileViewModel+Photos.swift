//
//  ClientProfileViewModel+Photos.swift
//  BelloHub
//

import Foundation

/// Changing a saved photo's kind from the record's Photos (D143d).
extension ClientProfileViewModel {
    func setPhotoKind(_ kind: PhotoKind, of photo: Photo, toasts: ToastService?) {
        Task { await setPhotoKindAsync(kind, of: photo, toasts: toasts) }
    }

    func setPhotoKindAsync(_ kind: PhotoKind, of photo: Photo, toasts: ToastService?) async {
        let saved = await PhotoKindChange.perform(kind, of: photo, repository: vault.repository, toasts: toasts)
        if saved != nil { await refreshAsync() }
    }
}
