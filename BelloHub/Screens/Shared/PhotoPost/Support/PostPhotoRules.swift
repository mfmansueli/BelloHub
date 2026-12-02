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

    /// `photos`: in the order the post tells them, never sorted again. `sessionNumbers`: the real session of each.
    static func choices(
        from photos: [Photo], template: PostTemplate, sessionNumbers: [UUID: Int] = [:]
    ) -> [Choice] {
        guard let first = photos.first, let last = photos.last else { return [] }
        // One photo is whatever she took it as: "before" needs an "after" beside it.
        guard photos.count > 1 else { return [Choice(photo: first, label: .kind(first.kind))] }
        return template == .progress ? progress(photos, sessionNumbers) : pair(photos, first, last, sessionNumbers)
    }

    /// Every photo some template shows. A long treatment has dozens of photos and an opened one takes about 12 MB, so
    /// the editor opens only these.
    static func shown(from photos: [Photo], sessionNumbers: [UUID: Int] = [:]) -> [Photo] {
        let ids = Set(PostTemplate.available(photoCount: photos.count).flatMap { template in
            choices(from: photos, template: template, sessionNumbers: sessionNumbers).map(\.photo.id)
        })
        return photos.filter { ids.contains($0.id) }
    }

    // MARK: - Private

    /// The kinds she chose, whatever their dates. With one of them missing, the first and the last photo, each with the
    /// word of its own kind: the post never says something she did not choose. Two "progress" words tell nothing apart,
    /// so those two carry their real sessions when both have one.
    private static func pair(
        _ photos: [Photo], _ first: Photo, _ last: Photo, _ numbers: [UUID: Int]
    ) -> [Choice] {
        let chosen: [Photo]
        if let before = photos.last(where: { $0.kind == .before }),
           let after = photos.last(where: { $0.kind == .after }) {
            chosen = [before, after]
        } else {
            chosen = [first, last]
        }
        let sessions = chosen.compactMap { numbers[$0.id] }
        if chosen.allSatisfy({ $0.kind == .progress }), sessions.count == chosen.count {
            return zip(chosen, sessions).map { Choice(photo: $0, label: .session($1)) }
        }
        return chosen.map { Choice(photo: $0, label: .kind($0.kind)) }
    }

    /// One photo per visit when there are enough visits. A photo carries its real session number, never its place in
    /// the post. Without numbers, visits are counted; photos of one or two visits are moments and not sessions, and a
    /// post must not claim sessions that did not happen: they keep their own kind as the word.
    private static func progress(_ photos: [Photo], _ numbers: [UUID: Int]) -> [Choice] {
        var visits: [[Photo]] = []
        for photo in photos {
            if let record = photo.recordID, let index = visits.firstIndex(where: { $0[0].recordID == record }) {
                visits[index].append(photo)
            } else {
                visits.append([photo])
            }
        }
        let areSessions = visits.count > 2
        // The first visit by how it began, the others by how they ended.
        let shown = areSessions
            ? visits.enumerated().compactMap { index, visit in index == 0 ? visit.first : visit.last } : photos
        return spread(shown).map { offset, photo in
            if let number = numbers[photo.id] { return Choice(photo: photo, label: .session(number)) }
            // A count beside real numbers could repeat one of them.
            let isCounted = areSessions && numbers.isEmpty
            return Choice(photo: photo, label: isCounted ? .session(offset + 1) : .kind(photo.kind))
        }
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
