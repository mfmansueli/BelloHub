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

    @Test("Without both kinds the oldest and the newest stand for before and after")
    func noKinds() {
        let photos = (0..<3).map { PostFixtures.photo(kind: .progress, day: $0) }
        let choices = PostPhotoRules.choices(from: photos, template: .story)
        #expect(choices.map(\.photo) == [photos[0], photos[2]])
        #expect(choices.map(\.label) == [.kind(.before), .kind(.after)])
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
