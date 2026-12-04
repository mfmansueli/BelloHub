//
//  ScoreRingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("ScoreRing")
struct ScoreRingTests {
    @Test("With no answer before, only the points are drawn")
    func noPrevious() {
        let arcs = ScoreRing.Arcs(points: 6, previous: nil, most: 10)
        #expect(arcs.whole == 0 && arcs.sharedEnd == 0 && arcs.scoreEnd == 0.6)
    }

    @Test("More points than before: the part of before is gray, and only what was added is in color")
    func more() {
        let arcs = ScoreRing.Arcs(points: 6, previous: 3, most: 10)
        #expect(arcs.whole == 0.3 && arcs.sharedEnd == 0.3 && arcs.scoreEnd == 0.6)
    }

    @Test("Fewer points than before: all the points of now are in color and the gray goes on after them")
    func fewer() {
        let arcs = ScoreRing.Arcs(points: 2, previous: 5, most: 10)
        #expect(arcs.sharedEnd == 0 && arcs.scoreEnd == 0.2 && arcs.whole == 0.5)
    }

    @Test("Nothing to add, or more points than the most, stays inside the ring")
    func limits() {
        #expect(ScoreRing.Arcs(points: 0, previous: 0, most: 0).scoreEnd == 0)
        let full = ScoreRing.Arcs(points: 10, previous: 10, most: 10)
        #expect(ScoreRing.Arcs(points: 12, previous: 20, most: 10) == full)
    }
}
