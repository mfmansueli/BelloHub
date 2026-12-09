//
//  ClientModeSignature.swift
//  BelloHub
//

import Foundation

/// A form's signature step answered in client mode: the name the client typed and her drawing, a PNG. Kept as a
/// `FormSignatureAnswer` with the hash of the words signed, like one by link.
struct ClientModeSignature: Equatable, Sendable {
    var name = ""
    var drawing: Data?
}
