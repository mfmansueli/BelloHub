//
//  SegmentedProgressTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("SegmentedProgress")
struct SegmentedProgressTests {
    @Test("The continuous bar never runs past its ends")
    @MainActor
    func share() {
        #expect(SegmentedProgress.share(15, of: 30) == 0.5)
        #expect(SegmentedProgress.share(40, of: 30) == 1)
        #expect(SegmentedProgress.share(-1, of: 30) == 0)
        #expect(SegmentedProgress.share(0, of: 0) == 0)
    }
}
