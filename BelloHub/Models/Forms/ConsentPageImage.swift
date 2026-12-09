//
//  ConsentPageImage.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The bytes of one page of her consent document (D227): a JPEG with no metadata, named by its SHA-256, kept once in
/// her vault however many versions or consents show it, and sent to the server once (`putConsentPages`, D229).
struct ConsentPageImage: Identifiable, Hashable, Codable, Sendable {
    let sha256: String
    let data: Data

    /// From the hash, so the same page is one record on every iPhone.
    var id: UUID { Self.id(of: sha256) }

    init(data: Data) {
        self.data = data
        sha256 = Self.hash(of: data)
    }

    /// SHA-256 of the bytes, lowercase hex: the page's name on the server and in the signature.
    static func hash(of data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// The first 16 bytes of the hash as a UUID (any 32 hex digits make one); a malformed hash gives the zero id,
    /// which no page has.
    static func id(of sha256: String) -> UUID {
        let hex = Array(sha256.prefix(32))
        let zero = UUID(uuidString: "00000000-0000-0000-0000-000000000000") ?? UUID()
        guard hex.count == 32 else { return zero }
        let text = [hex[0..<8], hex[8..<12], hex[12..<16], hex[16..<20], hex[20..<32]].map { String($0) }
            .joined(separator: "-")
        return UUID(uuidString: text) ?? zero
    }
}
