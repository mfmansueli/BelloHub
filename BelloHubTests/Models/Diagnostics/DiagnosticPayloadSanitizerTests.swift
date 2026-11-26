//
//  DiagnosticPayloadSanitizerTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DiagnosticPayloadSanitizer")
struct DiagnosticPayloadSanitizerTests {
    /// The shape of a MetricKit crash diagnostic with an Objective-C exception
    /// (MXCrashDiagnosticObjectiveCExceptionReason).
    private func makeCrashPayload(message: String = "Ana Souza, +5511999990000") -> Data {
        Data("""
        {"timeStampBegin":"2026-11-25 00:00:00","crashDiagnostics":[{"diagnosticMetaData":{"appVersion":"1.0",
        "appBuildVersion":"7","osVersion":"iPhone OS 26.1","regionFormat":"BR","exceptionType":1,
        "objectiveCexceptionReason":{"composedMessage":"\(message)","formatString":"*** %@ is not valid",
        "arguments":["\(message)"],"exceptionName":"NSInvalidArgumentException","className":"NSException"}},
        "callStackTree":{"callStacks":[{"threadAttributed":true,"callStackRootFrames":[{"address":4096}]}]}}]}
        """.utf8)
    }

    private func object(_ data: Data?) throws -> [String: Any] {
        let data = try #require(data)
        return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    @Test("An exception's text and the region setting are removed at any depth; the rest stays")
    func stripsMessages() throws {
        let clean = DiagnosticPayloadSanitizer.sanitized(makeCrashPayload())
        let cleanData = try #require(clean)
        let text = try #require(String(bytes: cleanData, encoding: .utf8))
        #expect(!text.contains("Ana Souza"))
        #expect(!text.contains("5511"))
        #expect(!text.contains("composedMessage"))
        #expect(!text.contains("regionFormat"))
        #expect(text.contains("NSInvalidArgumentException"))
        #expect(text.contains("*** %@ is not valid"))
        #expect(text.contains("callStackRootFrames"))
        let crash = try #require((try object(clean)["crashDiagnostics"] as? [[String: Any]])?.first)
        let meta = try #require(crash["diagnosticMetaData"] as? [String: Any])
        #expect(meta["appVersion"] as? String == "1.0")
    }

    @Test("The same payload gives the same bytes, whatever the key order")
    func stable() {
        let first = DiagnosticPayloadSanitizer.sanitized(Data(#"{"b":1,"a":{"d":2,"c":3}}"#.utf8))
        let second = DiagnosticPayloadSanitizer.sanitized(Data(#"{"a":{"c":3,"d":2},"b":1}"#.utf8))
        #expect(first != nil)
        #expect(first == second)
    }

    @Test("Anything that is not a JSON object is refused", arguments: ["", "[1,2]", "\"text\"", "not json"])
    func refuses(text: String) {
        #expect(DiagnosticPayloadSanitizer.sanitized(Data(text.utf8)) == nil)
    }

    @Test("A report's id is the hash of the sanitized payload, so two messages of one crash are one report")
    func reportID() throws {
        let now = Date(timeIntervalSince1970: 1_790_000_000)
        let first = try #require(DiagnosticReport(rawPayload: makeCrashPayload(message: "one"), receivedAt: now))
        let second = try #require(DiagnosticReport(rawPayload: makeCrashPayload(message: "two"), receivedAt: now))
        #expect(first.id == second.id)
        #expect(first.id.count == 64)
    }
}
