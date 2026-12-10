//
//  FormSignatureAnswer.swift
//  BelloHub
//

import Foundation

/// A signature step answered on the link (form import fidelity, C5): the name she typed, the drawing as a PNG and the
/// SHA-256 of the exact words she signed (`ConsentTextHash`), sealed inside the form's answer like every other
/// answer. The app checks the hash against the version's words before it shows the signature as valid.
struct FormSignatureAnswer: Hashable, Codable, Sendable {
    let name: String
    /// The drawing, base64 of a PNG of at most `maxPNGBytes`.
    let png: String
    let textHash: String

    /// The drawn signature, decoded; what the page sends at most (`MAX_SIGNATURE_BYTES` on the page, the server's
    /// `signatureBytes`).
    static let maxPNGBytes = 64 * 1024
    static let maxNameCharacters = 120

    var image: Data? {
        Data(base64Encoded: png).flatMap { $0.count <= Self.maxPNGBytes ? $0 : nil }
    }

    /// Whether these are the words of `question`: the drawing is shown as hers only for the exact words it signed.
    func signs(_ text: String) -> Bool {
        ConsentTextHash.hash(of: text) == textHash
    }
}
