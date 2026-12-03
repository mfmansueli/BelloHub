//
//  LatestPostRequestTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Create post" beside Compare (D143q): which two photos it takes, and the service it names.
@Suite("PhotoPostRequestRules, latest before and after")
struct LatestPostRequestTests {
    private let client = UUID()

    private func photo(_ kind: PhotoKind, daysAgo: Int, id: UUID = UUID()) -> Photo {
        makePhoto(id: id, clientID: client, takenAt: TestClock.days(-daysAgo), kind: kind)
    }

    private func makeVisit(_ service: String, _ photos: [Photo]) -> VisitSummary {
        let record = makeRecord(clientID: client, serviceName: service)
        let linked = photos.map { photo in
            var linked = photo
            linked.recordID = record.id
            return linked
        }
        return VisitSummary(
            record: record, visitDate: RecordVisitDate(date: TestClock.days(-1), source: .recorded), photos: linked,
            incidents: [], state: .locked, summary: nil
        )
    }

    private func makeTimeline(_ visits: [VisitSummary], unlinked: [Photo] = []) -> ClientTimeline {
        ClientTimeline(entries: visits.map { .visit($0) }, lastVisit: visits.first, unlinkedPhotos: unlinked)
    }

    @Test("The newest after with the newest before taken earlier, from different visits, before first")
    func newestPair() throws {
        let old = makeVisit("Glow", [photo(.before, daysAgo: 60), photo(.after, daysAgo: 60)])
        let middle = makeVisit("Glow", [photo(.before, daysAgo: 30)])
        let newest = makeVisit("Glow", [photo(.progress, daysAgo: 2), photo(.after, daysAgo: 1)])
        let request = try #require(PhotoPostRequestRules.latest(in: makeTimeline([newest, middle, old])))
        #expect(request.photos == [middle.photos[0], newest.photos[1]])
        #expect(request.clientID == client && request.sessionNumbers.isEmpty)
    }

    @Test("A before taken later than the after belongs to the next result: the one before it is taken")
    func beforeNewerThanAfter() throws {
        let done = makeVisit("Glow", [photo(.before, daysAgo: 20), photo(.after, daysAgo: 10)])
        let open = makeVisit("Glow", [photo(.before, daysAgo: 1)])
        let request = try #require(PhotoPostRequestRules.latest(in: makeTimeline([open, done])))
        #expect(request.photos == done.photos)
    }

    @Test("Without a before and an after that go together there is no button")
    func noPair() {
        #expect(PhotoPostRequestRules.latest(in: .empty) == nil)
        for photos in [
            [photo(.after, daysAgo: 1)], [photo(.before, daysAgo: 1)],
            [photo(.progress, daysAgo: 2), photo(.after, daysAgo: 1)]
        ] {
            #expect(PhotoPostRequestRules.latest(in: makeTimeline([makeVisit("Glow", photos)])) == nil)
        }
        let (after, before) = (photo(.after, daysAgo: 9), photo(.before, daysAgo: 1))
        let apart = makeTimeline([makeVisit("Glow", [before]), makeVisit("Glow", [after])])
        #expect(PhotoPostRequestRules.latest(in: apart) == nil)
        #expect(PhotoPostRequestRules.latest(in: makeTimeline([], unlinked: [after, before])) == nil)
    }

    @Test("In one visit the kind she chose decides, as on its own card, even when the after came first")
    func importedInTheWrongOrder() throws {
        let visit = makeVisit("Glow", [photo(.after, daysAgo: 2), photo(.before, daysAgo: 1)])
        let request = try #require(PhotoPostRequestRules.latest(in: makeTimeline([visit])))
        #expect(request.photos == [visit.photos[1], visit.photos[0]])
        #expect(request.photos == PhotoPostRequestRules.request(visitPhotos: visit.photos, procedure: "Glow")?.photos)
    }

    @Test("Taken at the same moment, they are a pair")
    func sameMoment() throws {
        let visit = makeVisit("Glow", [photo(.after, daysAgo: 1), photo(.before, daysAgo: 1)])
        let request = try #require(PhotoPostRequestRules.latest(in: makeTimeline([visit])))
        #expect(request.photos == [visit.photos[1], visit.photos[0]])
    }

    @Test("Two of a kind at the same moment: always the same one, whatever their order")
    func stableTies() throws {
        let afters = (0..<3).map { _ in photo(.after, daysAgo: 1) }
        let before = photo(.before, daysAgo: 5)
        let visit = { (photos: [Photo]) in makeTimeline([], unlinked: photos) }
        let first = try #require(PhotoPostRequestRules.latest(in: visit(afters + [before])))
        let second = try #require(PhotoPostRequestRules.latest(in: visit([before] + afters.reversed())))
        #expect(first.photos == second.photos)
    }

    @Test("Photos without a visit count, and then the post names no service")
    func unlinked() throws {
        let before = photo(.before, daysAgo: 5)
        let visit = makeVisit("Glow", [photo(.after, daysAgo: 1)])
        let mixed = try #require(PhotoPostRequestRules.latest(in: makeTimeline([visit], unlinked: [before])))
        #expect(mixed.photos == [before, visit.photos[0]] && mixed.procedure.isEmpty)

        let after = photo(.after, daysAgo: 1)
        let alone = try #require(PhotoPostRequestRules.latest(in: makeTimeline([], unlinked: [before, after])))
        #expect(alone.photos == [before, after] && alone.procedure.isEmpty)
    }

    @Test("The title is the service of both visits, or nothing when they are not the same")
    func service() throws {
        func procedure(_ first: String, _ second: String) throws -> String {
            try #require(PhotoPostRequestRules.latest(in: makeTimeline([
                makeVisit(second, [photo(.after, daysAgo: 1)]), makeVisit(first, [photo(.before, daysAgo: 30)])
            ]))).procedure
        }
        #expect(try procedure("Peeling", "Peeling") == "Peeling")
        #expect(try procedure("peeling quimico ", "Peeling químico") == "Peeling químico", "the newer spelling")
        #expect(try procedure("Brow design", "Peeling").isEmpty)
        #expect(try procedure("", "").isEmpty)

        let visit = makeVisit("Glow", [photo(.before, daysAgo: 1), photo(.after, daysAgo: 0)])
        #expect(try #require(PhotoPostRequestRules.latest(in: makeTimeline([visit]))).procedure == "Glow")
    }

    @Test("The post shows exactly that pair in every template")
    func shownPair() throws {
        let visit = makeVisit("Glow", [photo(.before, daysAgo: 3), photo(.after, daysAgo: 1)])
        let request = try #require(PhotoPostRequestRules.latest(in: makeTimeline([visit])))
        for template in PostTemplate.available(photoCount: request.photos.count) {
            let choices = PostPhotoRules.choices(from: request.photos, template: template)
            #expect(choices.map(\.photo) == visit.photos)
            #expect(choices.map(\.label) == [.kind(.before), .kind(.after)])
        }
    }
}
