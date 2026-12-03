//
//  PhotoPostRequestRules.swift
//  BelloHub
//

import Foundation

/// What "Create post" opens the post editor with (D143j), from every place that offers it: a visit's before and after
/// (the client's photos, the visit's details, the saved visit), a treatment's sessions, and her latest result (D143q).
/// One owner, so no screen picks the photos by hand. Nothing here asks about the image permission: it never blocks and
/// the editor owns it (D143l). Pure.
enum PhotoPostRequestRules {
    /// The post of one visit, or nil while it has no pair: the latest "before" and the latest "after", as Compare.
    static func request(visitPhotos: [Photo], procedure: String) -> PhotoPostRequest? {
        PhotoComparisonRules.pairs(visitPhotos).first.map { request(for: $0, procedure: procedure) }
    }

    static func request(for pair: BeforeAfterPair, procedure: String) -> PhotoPostRequest {
        PhotoPostRequest(clientID: pair.after.clientID, procedure: procedure, photos: [pair.before, pair.after])
    }

    /// Her latest result (D143q), for "Create post" beside Compare: the newest "after" of the client, with the newest
    /// "before" that goes with it, from any visit or from none. Nil without such a pair. In one visit the kind she
    /// chose decides, as in that visit's own pair. Across visits only the dates can say that the two go together, and
    /// a "before" taken later belongs to a result she does not have yet.
    static func latest(in timeline: ClientTimeline) -> PhotoPostRequest? {
        let newestFirst = PhotoComparisonRules.timeline(timeline.photos)
        guard let after = newestFirst.first(where: { $0.kind == .after }),
              let before = newestFirst.first(where: { $0.kind == .before && goes(with: after, $0) })
        else { return nil }
        let pair = BeforeAfterPair(before: before, after: after)
        return request(for: pair, procedure: sharedService(of: pair, in: timeline.visits))
    }

    static func request(for series: PhotoSessionSeries) -> PhotoPostRequest {
        PhotoPostRequest(
            clientID: series.clientID, procedure: series.procedure, photos: series.photos,
            sessionNumbers: series.sessionNumbers
        )
    }

    // MARK: - Private

    private static func goes(with after: Photo, _ before: Photo) -> Bool {
        before.takenAt <= after.takenAt || (before.recordID != nil && before.recordID == after.recordID)
    }

    /// The service both photos show. Empty when their visits are of different services or a photo has no visit: a post
    /// must not say that one service made what two did.
    private static func sharedService(of pair: BeforeAfterPair, in visits: [VisitSummary]) -> String {
        let records = [pair.before, pair.after].compactMap { photo in
            visits.first { $0.id == photo.recordID }?.record
        }
        guard records.count == 2, PhotoSessionRules.serviceKey(records[0]) == PhotoSessionRules.serviceKey(records[1])
        else { return "" }
        return records[1].serviceName
    }
}
