//
//  ClientProfileView+Photos.swift
//  BelloHub
//

import SwiftUI

/// The record's Photos: what its photos open and change (D143d, D143j).
extension ClientProfileView {
    var photosActions: ClientPhotosActions {
        ClientPhotosActions(
            openVisit: openVisit, compare: { comparing = ComparedPhotos(first: $0, second: $1) },
            openPhoto: { photo, shown in
                viewingPhotos = PhotoViewerRequest(clientID: viewModel.clientID, photos: shown, start: photo)
            },
            createPost: { postRequest = $0 },
            changeKind: { kind, photo in viewModel.setPhotoKind(kind, of: photo, toasts: toasts) },
            organize: { onRecordSheet(.organizePhotos(clientID: viewModel.clientID)) }
        )
    }
}
