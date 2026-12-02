//
//  PhotoPostRequestRules.swift
//  BelloHub
//

import Foundation

/// What "Create post" opens the post editor with (D143j), from every place that offers it: a visit's before and after
/// (the client's photos, the visit's details, the saved visit) and a treatment's sessions. One owner, so no screen
/// picks the photos by hand. Nothing here asks about the image permission: it never blocks and the editor owns it
/// (D143l). Pure.
enum PhotoPostRequestRules {
    /// The post of one visit, or nil while it has no pair: the latest "before" and the latest "after", as Compare.
    static func request(visitPhotos: [Photo], procedure: String) -> PhotoPostRequest? {
        PhotoComparisonRules.pairs(visitPhotos).first.map { request(for: $0, procedure: procedure) }
    }

    static func request(for pair: BeforeAfterPair, procedure: String) -> PhotoPostRequest {
        PhotoPostRequest(clientID: pair.after.clientID, procedure: procedure, photos: [pair.before, pair.after])
    }

    static func request(for series: PhotoSessionSeries) -> PhotoPostRequest {
        PhotoPostRequest(
            clientID: series.clientID, procedure: series.procedure, photos: series.photos,
            sessionNumbers: series.sessionNumbers
        )
    }
}
