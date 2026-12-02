//
//  VisitDetailViewModel+Photos.swift
//  BelloHub
//

import Foundation

/// The visit's photos: what "Create post" opens (D143j) and the kind of a saved photo (D143d), which changes on a
/// locked visit too, as who can see a photo does.
extension VisitDetailViewModel {
    /// Nil while the visit has no before and after.
    var postRequest: PhotoPostRequest? {
        values.flatMap {
            PhotoPostRequestRules.request(visitPhotos: photos, procedure: $0.applied.serviceName)
        }
    }

    func setPhotoKind(_ kind: PhotoKind, of photo: Photo) {
        Task { await setPhotoKindAsync(kind, of: photo) }
    }

    func setPhotoKindAsync(_ kind: PhotoKind, of photo: Photo) async {
        let saved = await PhotoKindChange.perform(kind, of: photo, repository: vault.repository, toasts: toasts)
        if saved != nil { await loadAsync() }
    }
}
