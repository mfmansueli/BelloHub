//
//  PhotoPostRequest.swift
//  BelloHub
//

import Foundation

/// What "Create post" opens the post editor with (D143j): photos of one client in the order the post tells them (a
/// before and its after, or up to four sessions, oldest first), and the procedure they show. Only ids and metadata: the
/// editor decrypts the bytes in memory, and the finished picture leaves the iPhone only through the share sheet she
/// opens.
struct PhotoPostRequest: Identifiable, Hashable, Sendable {
    let id: UUID
    let clientID: UUID
    /// The service name as the visit recorded it; empty when the photos belong to no visit.
    let procedure: String
    /// In the order the post tells them. Never sorted again by date: a photo whose kind she corrected may be older than
    /// its "before", and the kind she chose wins.
    let photos: [Photo]
    /// Which session of the treatment each photo is, by photo id: with six sessions and four photos they are 1, 3, 4
    /// and 6, and a post must not call them 1 to 4. Empty for a visit's pair.
    let sessionNumbers: [UUID: Int]

    init(
        id: UUID = UUID(), clientID: UUID, procedure: String, photos: [Photo], sessionNumbers: [UUID: Int] = [:]
    ) {
        self.id = id
        self.clientID = clientID
        self.procedure = procedure
        self.photos = photos
        self.sessionNumbers = sessionNumbers
    }
}
