//
//  DiagnosticsRetentionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DiagnosticsRetention")
struct DiagnosticsRetentionTests {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func makeReport(_ id: String, daysAgo: Double) -> DiagnosticReport {
        DiagnosticReport(id: id, receivedAt: now.addingTimeInterval(-daysAgo * 86_400), payload: Data("{}".utf8))
    }

    @Test("Newest first, each payload once, keeping the first day it arrived")
    func deduplicates() {
        let kept = DiagnosticsRetention.kept(
            [makeReport("a", daysAgo: 3), makeReport("b", daysAgo: 1)],
            adding: [makeReport("a", daysAgo: 0), makeReport("c", daysAgo: 2)], now: now
        )
        #expect(kept.map(\.id) == ["b", "c", "a"])
        #expect(kept.last?.receivedAt == makeReport("a", daysAgo: 3).receivedAt)
    }

    @Test("Reports older than 30 days go")
    func dropsOld() {
        let kept = DiagnosticsRetention.kept([makeReport("old", daysAgo: 31), makeReport("new", daysAgo: 29)],
                                             adding: [], now: now)
        #expect(kept.map(\.id) == ["new"])
    }

    @Test("At most 20 are kept, the newest")
    func caps() {
        let reports = (0..<25).map { makeReport("r\($0)", daysAgo: Double($0) / 10) }
        let kept = DiagnosticsRetention.kept([], adding: reports, now: now)
        #expect(kept.count == DiagnosticsRetention.maxReports)
        #expect(kept.first?.id == "r0")
        #expect(kept.last?.id == "r19")
    }
}
