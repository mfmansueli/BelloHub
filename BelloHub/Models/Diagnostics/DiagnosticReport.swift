//
//  DiagnosticReport.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// One MetricKit diagnostic payload (crashes, hangs, CPU and disk-write exceptions of one period), as kept on this
/// iPhone (LP-04). The payload is the system's JSON after `DiagnosticPayloadSanitizer`: call stacks, counts, the app
/// and OS versions and the device model, never anything she typed. It leaves the iPhone only when she shares it herself
/// (Help > Send problem reports).
struct DiagnosticReport: Codable, Identifiable, Hashable, Sendable {
    /// The SHA-256 of the sanitized payload: the same payload delivered twice (on delivery and again in
    /// `pastDiagnosticPayloads`) is one report.
    let id: String
    let receivedAt: Date
    /// Sanitized JSON, an object.
    let payload: Data

    init(id: String, receivedAt: Date, payload: Data) {
        self.id = id
        self.receivedAt = receivedAt
        self.payload = payload
    }

    /// A report from MetricKit's `jsonRepresentation()`; nil when it is not a JSON object.
    init?(rawPayload: Data, receivedAt: Date) {
        guard let payload = DiagnosticPayloadSanitizer.sanitized(rawPayload) else { return nil }
        self.init(
            id: SHA256.hash(data: payload).map { String(format: "%02x", $0) }.joined(),
            receivedAt: receivedAt, payload: payload
        )
    }
}
