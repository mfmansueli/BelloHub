//
//  BlockTimeDoneNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("BlockTimeDoneNotices")
struct BlockTimeDoneNoticesTests {
    private func makeNotices(failed: Int = 0, share: Bool = false, kept: Int = 0) -> [BlockTimeDoneNotice] {
        BlockTimeDoneNotices.ordered(failedCancellations: failed, hasShareFallback: share, keptCount: kept)
    }

    @Test("Nothing failed, nothing to share and nothing kept: no notice")
    func nothingToSay() {
        #expect(makeNotices().isEmpty)
    }

    @Test("All three: the visits not cancelled first, then the share sheet, then the visits she kept")
    func allThreeInOrder() {
        #expect(makeNotices(failed: 2, share: true, kept: 1) == [.failed, .shareFallback, .kept])
    }

    @Test("What she must still do comes before the explanation of the kept visits")
    func actionBeforeExplanation() {
        #expect(makeNotices(share: true, kept: 3) == [.shareFallback, .kept])
        #expect(makeNotices(failed: 1, kept: 3) == [.failed, .kept])
    }

    @Test("Only the kept visits: one quiet line")
    func onlyKept() {
        #expect(makeNotices(kept: 1) == [.kept])
    }
}
