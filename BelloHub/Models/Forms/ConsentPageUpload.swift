//
//  ConsentPageUpload.swift
//  BelloHub
//

import Foundation

/// One page in a `putConsentPages` call (D229): its SHA-256, and its JPEG when the server said it lacks it. Without
/// `data` it only asks whether the server has the page.
struct ConsentPageUpload: Hashable, Sendable {
    let sha256: String
    var data: Data?
}
