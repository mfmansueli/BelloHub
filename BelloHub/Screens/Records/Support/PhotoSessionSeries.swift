//
//  PhotoSessionSeries.swift
//  BelloHub
//

import Foundation

/// One treatment in sessions, as the sessions row of the client's photos shows it (D143j): one photo per session, up
/// to four, oldest first.
struct PhotoSessionSeries: Identifiable, Equatable, Sendable {
    let clientID: UUID
    /// The plan's name, or the service's when the visits belong to no plan.
    let title: String
    /// The service as the newest visit recorded it: what a post may show. Never the plan's name, which is her own note.
    let procedure: String
    /// How many visits of the treatment she recorded, with or without a photo.
    let sessionCount: Int
    /// The row sits after this visit's photos. A visit belongs to one series only, so it names the series too.
    let newestVisitID: UUID
    /// Oldest first, at least two.
    let photos: [Photo]
    /// Which session each photo is, counting every recorded one, by photo id (see `PhotoPostRequest`).
    var sessionNumbers: [UUID: Int] = [:]

    var id: UUID { newestVisitID }
}
