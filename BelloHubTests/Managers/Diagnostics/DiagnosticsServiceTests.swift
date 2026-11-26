//
//  DiagnosticsServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("DiagnosticsService")
struct DiagnosticsServiceTests {
    private let now = Date(timeIntervalSince1970: 1_790_000_000)

    private func makePayload(_ hang: String) -> Data {
        Data(#"{"hangDiagnostics":[{"hangDuration":"\#(hang)","diagnosticMetaData":{"regionFormat":"BR"}}]}"#.utf8)
    }

    @Test("Start loads what was kept and takes the payloads MetricKit kept since the last launch")
    func startLoadsAndListens() throws {
        let kept = try #require(DiagnosticReport(
            rawPayload: makePayload("1 sec"), receivedAt: now.addingTimeInterval(-86_400)
        ))
        let store = FakeDiagnosticsStore(stored: [kept])
        let source = FakeDiagnosticsSource(past: [makePayload("2 sec")])
        let service = DiagnosticsService(store: store, source: source, now: { now })

        service.start()
        service.start()

        #expect(source.starts == 1, "listening starts once")
        #expect(service.reports.count == 2)
        #expect(store.saved.last?.count == 2, "the new report is saved")
        #expect(service.exportData != nil)
    }

    @Test("A delivery is sanitized, deduplicated and saved; a repeat changes nothing")
    func delivery() {
        let store = FakeDiagnosticsStore()
        let source = FakeDiagnosticsSource()
        let service = DiagnosticsService(store: store, source: source, now: { now })
        service.start()
        #expect(service.reports.isEmpty)
        #expect(service.exportData == nil, "no row without reports")

        service.receive([makePayload("3 sec"), Data("not json".utf8)])
        service.receive([makePayload("3 sec")])

        #expect(service.reports.count == 1)
        #expect(store.saved.count == 1)
        let text = String(bytes: service.reports.first?.payload ?? Data(), encoding: .utf8) ?? ""
        #expect(!text.contains("regionFormat"))
    }

    @Test("A report is kept for this session even when the file cannot be written")
    func saveFailure() {
        let store = FakeDiagnosticsStore()
        store.failsToSave = true
        let service = DiagnosticsService(store: store, source: nil, now: { now })
        service.start()
        service.receive([makePayload("4 sec")])
        #expect(service.reports.count == 1)
    }

    @Test("Reports past 30 days are not loaded")
    func expiredOnLoad() throws {
        let old = try #require(DiagnosticReport(
            rawPayload: makePayload("5 sec"), receivedAt: now.addingTimeInterval(-31 * 86_400)
        ))
        let service = DiagnosticsService(store: FakeDiagnosticsStore(stored: [old]), source: nil, now: { now })
        service.start()
        #expect(service.reports.isEmpty)
    }
}
