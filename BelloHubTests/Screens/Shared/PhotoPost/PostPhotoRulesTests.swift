//
//  PostPhotoRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PostPhotoRules")
struct PostPhotoRulesTests {
    @Test("A pair: before, then after")
    func pair() {
        let before = PostFixtures.photo(kind: .before, day: 0)
        let after = PostFixtures.photo(kind: .after, day: 1)
        let choices = PostPhotoRules.choices(from: [before, after], template: .split)
        #expect(choices == [
            .init(photo: before, label: .kind(.before)), .init(photo: after, label: .kind(.after))
        ])
    }

    @Test("The kinds she chose win over the order: a progress photo taken first is not the before")
    func kindsWin() {
        let progress = PostFixtures.photo(kind: .progress, day: 0)
        let before = PostFixtures.photo(kind: .before, day: 1)
        let after = PostFixtures.photo(kind: .after, day: 2)
        let later = PostFixtures.photo(kind: .progress, day: 3)
        let choices = PostPhotoRules.choices(from: [progress, before, after, later], template: .sideBySide)
        #expect(choices.map(\.photo) == [before, after])
    }

    @Test("An after older than its before is still the after, and the last of each kind is taken")
    func datesNeverDecide() {
        let after = PostFixtures.photo(kind: .after, day: 0)
        let firstBefore = PostFixtures.photo(kind: .before, day: 1)
        let lastBefore = PostFixtures.photo(kind: .before, day: 2)
        let choices = PostPhotoRules.choices(from: [after, firstBefore, lastBefore], template: .sideBySide)
        #expect(choices == [
            .init(photo: lastBefore, label: .kind(.before)), .init(photo: after, label: .kind(.after))
        ])
    }

    @Test("With one kind missing: the first and the last, each with its own word", arguments: [
        [PhotoKind.after, .progress], [.before, .before], [.progress, .after], [.before, .progress]
    ])
    func oneKindMissing(kinds: [PhotoKind]) {
        let photos = kinds.enumerated().map { PostFixtures.photo(kind: $1, day: $0) }
        let choices = PostPhotoRules.choices(from: photos, template: .split)
        #expect(choices.map(\.photo) == photos)
        #expect(choices.map(\.label) == kinds.map { .kind($0) })
    }

    @Test("Without both kinds the first and the last are shown, and neither is called before or after")
    func noKinds() {
        let photos = (0..<3).map { PostFixtures.photo(kind: .progress, day: $0) }
        let choices = PostPhotoRules.choices(from: photos, template: .story)
        #expect(choices.map(\.photo) == [photos[0], photos[2]])
        #expect(choices.map(\.label) == [.kind(.progress), .kind(.progress)])
    }

    @Test("Two progress photos carry their sessions; with one number missing both keep their word")
    func progressPair() {
        let photos = (0..<3).map { PostFixtures.photo(kind: .progress, day: $0, recordID: UUID()) }
        let both = PostPhotoRules.choices(
            from: photos, template: .sideBySide, sessionNumbers: [photos[0].id: 2, photos[2].id: 5]
        )
        #expect(both.map(\.label) == [.session(2), .session(5)])
        let one = PostPhotoRules.choices(from: photos, template: .sideBySide, sessionNumbers: [photos[2].id: 5])
        #expect(one.map(\.label) == [.kind(.progress), .kind(.progress)])
    }

    @Test("A treatment of 30 photos opens only what a template can show")
    func shown() {
        let photos = (0..<30).map { index in
            PostFixtures.photo(
                kind: index == 3 ? .before : index == 20 ? .after : .progress, day: index, recordID: UUID()
            )
        }
        let shown = PostPhotoRules.shown(from: photos)
        #expect(shown.count == 6)
        for template in PostTemplate.allCases {
            let ids = PostPhotoRules.choices(from: photos, template: template).map(\.photo.id)
            #expect(Set(ids).isSubset(of: shown.map(\.id)))
        }
        #expect(PostPhotoRules.shown(from: []).isEmpty)
    }

    @Test("One photo says what it is, and none gives nothing")
    func oneOrNone() {
        let photo = PostFixtures.photo(kind: .after, day: 0)
        #expect(PostPhotoRules.choices(from: [photo], template: .sideBySide).map(\.label) == [.kind(.after)])
        #expect(PostPhotoRules.choices(from: [], template: .sideBySide).isEmpty)
    }

    @Test("Six sessions: the first, the last and two between, with their own numbers")
    func sixSessions() {
        let photos = (0..<6).map { PostFixtures.photo(kind: .progress, day: $0, recordID: UUID()) }
        let choices = PostPhotoRules.choices(from: photos, template: .progress)
        #expect(choices.map(\.label) == [.session(1), .session(3), .session(4), .session(6)])
    }

    @Test("Four photos of six sessions carry their real numbers, whatever their place")
    func realNumbers() {
        let photos = (0..<4).map { PostFixtures.photo(kind: .progress, day: $0, recordID: UUID()) }
        let numbers = Dictionary(uniqueKeysWithValues: zip(photos.map(\.id), [1, 3, 4, 6]))
        let choices = PostPhotoRules.choices(from: photos, template: .progress, sessionNumbers: numbers)
        #expect(choices.map(\.label) == [.session(1), .session(3), .session(4), .session(6)])
        // One that could not be opened does not renumber the others.
        let opened = PostPhotoRules.choices(
            from: [photos[0], photos[2], photos[3]], template: .progress, sessionNumbers: numbers
        )
        #expect(opened.map(\.label) == [.session(1), .session(4), .session(6)])
        let two = PostPhotoRules.choices(
            from: [photos[1], photos[3]], template: .progress, sessionNumbers: numbers
        )
        #expect(two.map(\.label) == [.session(3), .session(6)], "even with fewer than three visits")
    }

    @Test("A photo without a number beside numbered ones keeps its kind, never a count that repeats one")
    func partialNumbers() {
        let photos = (0..<3).map { PostFixtures.photo(kind: .progress, day: $0, recordID: UUID()) }
        let choices = PostPhotoRules.choices(
            from: photos, template: .progress, sessionNumbers: [photos[0].id: 2, photos[2].id: 5]
        )
        #expect(choices.map(\.label) == [.session(2), .kind(.progress), .session(5)])
    }

    @Test("Several photos of one visit are one session: the first as it began, the others as they ended")
    func visits() {
        let records = (0..<3).map { _ in UUID() }
        let photos = records.enumerated().flatMap { day, record in
            [
                PostFixtures.photo(kind: .before, day: day * 2, recordID: record),
                PostFixtures.photo(kind: .after, day: day * 2 + 1, recordID: record)
            ]
        }
        let choices = PostPhotoRules.choices(from: photos, template: .progress)
        #expect(choices.map(\.photo) == [photos[0], photos[3], photos[5]])
        #expect(choices.map(\.label) == [.session(1), .session(2), .session(3)])
    }

    @Test("Three photos of one visit are not three sessions: each keeps its own kind")
    func oneVisit() {
        let record = UUID()
        let kinds: [PhotoKind] = [.before, .progress, .after]
        let photos = kinds.enumerated().map { PostFixtures.photo(kind: $1, day: $0, recordID: record) }
        let choices = PostPhotoRules.choices(from: photos, template: .progress)
        #expect(choices.map(\.label) == kinds.map { .kind($0) })
    }
}
