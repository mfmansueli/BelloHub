//
//  ConsentAttachmentPage.swift
//  BelloHub
//

import Foundation

/// One page of her consent document as the app drew it (D227): a JPEG kept in her vault (`ConsentPageImage`), known
/// everywhere else by the SHA-256 of its bytes, which is what the published consent, the server and the client's
/// signature quote. The pixels say how tall the page shows before its picture arrives.
struct ConsentAttachmentPage: Hashable, Codable, Sendable {
    /// SHA-256 of the JPEG's bytes, 64 lowercase hex digits (`ConsentTextHash.hash(of:)` for data).
    let sha256: String
    let width: Int
    let height: Int
    let byteCount: Int
}
