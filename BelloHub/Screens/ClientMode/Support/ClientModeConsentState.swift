//
//  ClientModeConsentState.swift
//  BelloHub
//

import Foundation

/// What the client did on a consent in client mode (F9e): the tick, her image-use answer, the full name, the drawing,
/// the selfie and the pages she initialled. In memory only until "Sign" files it in her vault; locking for idleness
/// keeps it (the draft, F9h), "Start over" and handing back before the end forget it.
struct ClientModeConsentState: Equatable, Sendable {
    /// "I have read and agree".
    var agrees = false
    /// Her own image-use tick (D227); the client may leave it off and still sign.
    var allowsImageUse = false
    var name = ""
    /// The drawn signature (or her typed name drawn), a PNG.
    var drawing: Data?
    /// The front-camera photo, already shrunk to what a consent keeps (`ConsentSignature.maxSelfieSide`).
    var selfie: Data?
    /// The pages of her document initialled, counted from 0, and when (D227).
    var initialled: [Int: Date] = [:]
}
