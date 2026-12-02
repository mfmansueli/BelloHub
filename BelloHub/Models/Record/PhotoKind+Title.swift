//
//  PhotoKind+Title.swift
//  BelloHub
//

import Foundation

extension PhotoKind {
    var title: LocalizedStringResource {
        switch self {
        case .before: "treatmentFlow.photos.before"
        case .after: "treatmentFlow.photos.after"
        case .progress: "treatmentFlow.photos.progress"
        }
    }

    /// The kind as the name of the photo ("Before photo"), large on the camera's review. A whole phrase per kind, since
    /// each language builds it its own way.
    var photoTitle: LocalizedStringResource {
        switch self {
        case .before: "treatmentFlow.camera.photo.before"
        case .after: "treatmentFlow.camera.photo.after"
        case .progress: "treatmentFlow.camera.photo.progress"
        }
    }
}
