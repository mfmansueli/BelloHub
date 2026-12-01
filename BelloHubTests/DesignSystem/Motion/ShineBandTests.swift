//
//  ShineBandTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@MainActor
@Suite("ShineBand")
struct ShineBandTests {
    @Test("Between crossings the band is out of sight; during one it enters and leaves beyond the edges")
    func center() throws {
        let width: CGFloat = 300
        #expect(ShineBand.center(progress: 0, width: width) == nil)
        #expect(ShineBand.center(progress: 3, width: width) == nil, "a whole number: a crossing has ended")
        let start = try #require(ShineBand.center(progress: 0.001, width: width))
        #expect(start < -ShineBand.width / 2, "it enters unseen")
        #expect(ShineBand.center(progress: 2.5, width: width) == width / 2, "halfway is the middle, in any crossing")
        let end = try #require(ShineBand.center(progress: 0.999, width: width))
        #expect(end > width + ShineBand.width / 2, "it leaves unseen")
    }

    @Test("The first crossing waits 1.2 s, then one every 3.6 s, and none from the ambient limit on")
    func schedule() throws {
        let starts = ShineBand.crossingStarts()
        #expect(abs(try #require(starts.first) - 1.2) < 0.000_1)
        for (earlier, later) in zip(starts, starts.dropFirst()) {
            #expect(abs(later - earlier - 3.6) < 0.000_1)
        }
        #expect(try #require(starts.last) < Motion.ambientLimit)
        #expect(starts.count == 17, "1.2, 4.8, ... 58.8 s")
        #expect(Motion.Duration.shineSweep < Motion.shineInterval, "a crossing ends before the next one starts")
    }

    @Test("A zero interval schedules nothing instead of looping")
    func zeroInterval() {
        #expect(ShineBand.crossingStarts(interval: 0).isEmpty)
    }
}
