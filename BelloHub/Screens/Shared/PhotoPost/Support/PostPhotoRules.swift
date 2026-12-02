//
//  PostPhotoRules.swift
//  BelloHub
//

import Foundation

/// Which of the photos a template shows, and the word on each. One owner, so the preview and the shared picture can
/// never disagree. Pure.
enum PostPhotoRules {
    struct Choice: Equatable {
        let photo: Photo
        let label: PostLabel
    }

    static let maximumSessions = 4

    /// `photos`: oldest first.
    static func choices(from photos: [Photo], template: PostTemplate) -> [Choice] {
        guard let first = photos.first, let last = photos.last else { return [] }
        // One photo is whatever she took it as: "before" needs an "after" beside it.
        guard photos.count > 1 else { return [Choice(photo: first, label: .kind(first.kind))] }
        guard template == .progress else {
            return [
                Choice(photo: beforePhoto(photos) ?? first, label: .kind(.before)),
                Choice(photo: afterPhoto(photos) ?? last, label: .kind(.after))
            ]
        }
        return progress(photos)
    }

    // MARK: - Private

    /// The oldest "before", unless every "after" is older than it (photos filed by hand).
    private static func beforePhoto(_ photos: [Photo]) -> Photo? {
        guard let before = photos.firstIndex(where: { $0.kind == .before }),
              let after = photos.lastIndex(where: { $0.kind == .after }), before < after else { return nil }
        return photos[before]
    }

    private static func afterPhoto(_ photos: [Photo]) -> Photo? {
        guard beforePhoto(photos) != nil else { return nil }
        return photos.last { $0.kind == .after }
    }

    /// One photo per visit when there are enough visits, numbered by the visit. Photos of one or two visits are moments
    /// and not sessions, and a post must not claim sessions that did not happen: they keep their own kind as the word.
    private static func progress(_ photos: [Photo]) -> [Choice] {
        var visits: [[Photo]] = []
        for photo in photos {
            if let record = photo.recordID, let index = visits.firstIndex(where: { $0[0].recordID == record }) {
                visits[index].append(photo)
            } else {
                visits.append([photo])
            }
        }
        guard visits.count > 2 else {
            return spread(photos).map { Choice(photo: $0.element, label: .kind($0.element.kind)) }
        }
        // The first visit by how it began, the others by how they ended.
        let sessions = visits.enumerated().compactMap { index, visit in index == 0 ? visit.first : visit.last }
        return spread(sessions).map { Choice(photo: $0.element, label: .session($0.offset + 1)) }
    }

    /// At most four, the first and the last always, the others evenly between.
    private static func spread(_ photos: [Photo]) -> [(offset: Int, element: Photo)] {
        let all = Array(photos.enumerated())
        guard all.count > maximumSessions else { return all.map { ($0.offset, $0.element) } }
        return (0..<maximumSessions).map { step in
            let index = Int((Double(step * (all.count - 1)) / Double(maximumSessions - 1)).rounded())
            return (all[index].offset, all[index].element)
        }
    }
}
