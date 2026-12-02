//
//  PhotoGroupTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoGroup")
struct PhotoGroupTests {
    private func makeTimeline(visit kinds: [PhotoKind], unlinked: [PhotoKind] = []) -> ClientTimeline {
        let record = UUID()
        let photos = kinds.enumerated().map { index, kind in
            makePhoto(recordID: record, takenAt: TestClock.days(-9 + index), kind: kind)
        }
        let visit = makeVisitSummary(performedAt: TestClock.days(-9), photos: photos)
        return ClientTimeline(
            entries: [.visit(visit)], lastVisit: visit, unlinkedPhotos: unlinked.map { makePhoto(kind: $0) }
        )
    }

    @Test("A visit's pair is drawn first and every photo once")
    func pairThenTheRest() throws {
        let timeline = makeTimeline(visit: [.before, .progress, .before, .after])
        let group = try #require(PhotoGroup.groups(from: timeline, kind: nil).first)
        #expect(group.pair?.before == group.photos[2] && group.pair?.after == group.photos[3])
        #expect(group.others == [group.photos[0], group.photos[1]])
        #expect(Set(group.displayed.map(\.id)) == Set(group.photos.map(\.id)))
        #expect(group.displayed.count == group.photos.count)
        #expect(group.displayed.prefix(2).map(\.kind) == [.before, .after])
    }

    @Test("A kind filter leaves no pair, and photos without a visit never make one")
    func noPair() throws {
        let filtered = PhotoGroup.groups(from: makeTimeline(visit: [.before, .after]), kind: .before)
        #expect(filtered.first?.pair == nil && filtered.first?.displayed.count == 1)
        let unlinked = try #require(
            PhotoGroup.groups(from: makeTimeline(visit: [], unlinked: [.before, .after]), kind: nil).last
        )
        #expect(unlinked.visit == nil && unlinked.pair == nil && unlinked.displayed.count == 2)
    }
}
