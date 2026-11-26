//
//  DiagnosticsExportTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DiagnosticsExport")
struct DiagnosticsExportTests {
    @Test("Nothing to send without reports")
    func empty() {
        #expect(DiagnosticsExport.data(for: []) == nil)
    }

    @Test("The file holds the format, each report's day and its payload as JSON, and nothing else")
    func content() throws {
        let report = DiagnosticReport(
            id: "x", receivedAt: Date(timeIntervalSince1970: 1_790_000_000),
            payload: Data(#"{"hangDiagnostics":[{"hangDuration":"3 sec"}]}"#.utf8)
        )
        let data = try #require(DiagnosticsExport.data(for: [report]))
        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(Set(root.keys) == ["format", "reports"])
        #expect(root["format"] as? Int == DiagnosticsExport.format)
        let entry = try #require((root["reports"] as? [[String: Any]])?.first)
        #expect(Set(entry.keys) == ["receivedAt", "payload"])
        #expect((entry["receivedAt"] as? String)?.hasPrefix("2026-") == true)
        let payload = try #require(entry["payload"] as? [String: Any])
        #expect(payload["hangDiagnostics"] != nil)
        #expect(DiagnosticsExport.fileName.hasSuffix(".json"))
    }
}
