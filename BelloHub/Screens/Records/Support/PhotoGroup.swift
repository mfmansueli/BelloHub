//
//  PhotoGroup.swift
//  BelloHub
//

import Foundation

/// The photos of one visit (or the ones that belong to no visit), for the record's "Photos" section.
struct PhotoGroup: Identifiable, Equatable, Sendable {
    /// Nil for the photos that belong to no visit.
    let visit: VisitSummary?
    let photos: [Photo]

    var id: String { visit.map { $0.id.uuidString } ?? "unlinked" }

    /// The visit's before and after, drawn large. Photos with no visit make no pair: nothing says they go together.
    var pair: BeforeAfterPair? {
        visit == nil ? nil : PhotoComparisonRules.pairs(photos).first
    }

    /// The photos the pair does not show, so each photo is on screen once.
    var others: [Photo] {
        guard let pair else { return photos }
        return photos.filter { $0.id != pair.before.id && $0.id != pair.after.id }
    }

    /// In the order they are drawn, which is the order the viewer pages through.
    var displayed: [Photo] {
        guard let pair else { return photos }
        return [pair.before, pair.after] + others
    }

    /// Groups the timeline's photos by visit, newest visit first, keeping only `kind` when one is chosen. The photos
    /// with no visit come last. A group left empty by the filter is dropped.
    static func groups(from timeline: ClientTimeline, kind: PhotoKind?) -> [PhotoGroup] {
        func matching(_ photos: [Photo]) -> [Photo] {
            kind.map { wanted in photos.filter { $0.kind == wanted } } ?? photos
        }
        var groups = timeline.visits.map { PhotoGroup(visit: $0, photos: matching($0.photos)) }
        groups.append(PhotoGroup(visit: nil, photos: matching(timeline.unlinkedPhotos.reversed())))
        return groups.filter { !$0.photos.isEmpty }
    }
}
