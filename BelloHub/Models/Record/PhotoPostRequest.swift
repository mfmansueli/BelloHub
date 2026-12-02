//
//  PhotoPostRequest.swift
//  BelloHub
//

import Foundation

/// What "Create post" opens the post editor with (D143j): photos of one client, oldest first (a before and its after,
/// or up to four sessions), and the procedure they show. Only ids and metadata: the editor decrypts the bytes in
/// memory, and the finished picture leaves the iPhone only through the share sheet she opens.
struct PhotoPostRequest: Identifiable, Hashable, Sendable {
    let id: UUID
    let clientID: UUID
    /// The service name as the visit recorded it; empty when the photos belong to no visit.
    let procedure: String
    /// Oldest first.
    let photos: [Photo]

    init(id: UUID = UUID(), clientID: UUID, procedure: String, photos: [Photo]) {
        self.id = id
        self.clientID = clientID
        self.procedure = procedure
        self.photos = photos.sorted { ($0.takenAt, $0.id.uuidString) < ($1.takenAt, $1.id.uuidString) }
    }
}
