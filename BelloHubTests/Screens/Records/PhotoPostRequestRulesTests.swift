//
//  PhotoPostRequestRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoPostRequestRules")
struct PhotoPostRequestRulesTests {
    private let client = UUID()
    private let visit = UUID()

    private func photo(_ kind: PhotoKind, daysAgo: Int) -> Photo {
        makePhoto(clientID: client, recordID: visit, takenAt: TestClock.days(-daysAgo), kind: kind)
    }

    @Test("A visit with a before and an after makes a post of the latest of each, before first")
    func visitPair() throws {
        let old = photo(.before, daysAgo: 9)
        let before = photo(.before, daysAgo: 8)
        let after = photo(.after, daysAgo: 7)
        let request = try #require(PhotoPostRequestRules.request(
            visitPhotos: [after, photo(.progress, daysAgo: 7), old, before], procedure: "Deep cleansing"
        ))
        #expect(request.photos == [before, after])
        #expect(request.clientID == client && request.procedure == "Deep cleansing")
    }

    @Test("The kind she chose wins over the date: a before taken later than its after still comes first")
    func kindWinsOverDate() throws {
        let after = photo(.after, daysAgo: 9)
        let before = photo(.before, daysAgo: 8)
        let request = try #require(PhotoPostRequestRules.request(visitPhotos: [before, after], procedure: "Glow"))
        #expect(request.photos == [before, after])
    }

    @Test("Without both sides there is no post")
    func noPair() {
        #expect(PhotoPostRequestRules.request(visitPhotos: [], procedure: "Glow") == nil)
        #expect(PhotoPostRequestRules.request(
            visitPhotos: [photo(.before, daysAgo: 1), photo(.progress, daysAgo: 0)], procedure: "Glow"
        ) == nil)
        #expect(PhotoPostRequestRules.request(visitPhotos: [photo(.after, daysAgo: 1)], procedure: "Glow") == nil)
    }

    @Test("A photo she never shared still makes a post: the permission is asked in the editor, never here (D143l)")
    func neverBlocks() {
        let photos = [photo(.before, daysAgo: 1), photo(.after, daysAgo: 0)]
        #expect(photos.allSatisfy { $0.visibility == .professionalOnly })
        #expect(PhotoPostRequestRules.request(visitPhotos: photos, procedure: "") != nil)
    }

    @Test("A treatment's post carries its photos, oldest first, and the service, never the plan's own name")
    func sessions() {
        let photos = [photo(.before, daysAgo: 40), photo(.progress, daysAgo: 20), photo(.after, daysAgo: 2)]
        let series = PhotoSessionSeries(
            clientID: client, title: "Legs, spring", procedure: "Laser", sessionCount: 3, newestVisitID: visit,
            photos: photos, sessionNumbers: [photos[0].id: 1, photos[1].id: 3, photos[2].id: 6]
        )
        let request = PhotoPostRequestRules.request(for: series)
        #expect(request.photos == photos)
        #expect(request.sessionNumbers == series.sessionNumbers)
        #expect(request.clientID == client && request.procedure == "Laser")
    }
}
