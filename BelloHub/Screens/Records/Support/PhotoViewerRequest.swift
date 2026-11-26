//
//  PhotoViewerRequest.swift
//  BelloHub
//

import Foundation

/// The photos the viewer pages through, in the order she saw them, and the one she tapped.
struct PhotoViewerRequest: Identifiable, Hashable, Sendable {
    let clientID: UUID
    let photoIDs: [UUID]
    let startID: UUID

    var id: UUID { startID }

    init(clientID: UUID, photos: [Photo], start: Photo) {
        self.clientID = clientID
        photoIDs = photos.map(\.id)
        startID = start.id
    }
}
