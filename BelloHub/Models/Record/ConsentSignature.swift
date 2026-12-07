//
//  ConsentSignature.swift
//  BelloHub
//

import Foundation

/// What proves who signed a consent by link (D191): the signature drawn with the finger, always, and the selfie
/// taken at that moment, when the consent asked for one. Kept inside the consent record's sealed part, so it is never
/// stored or shown apart from the consent, and it goes when the consent or the client goes. Decrypted only in memory.
struct ConsentSignature: Hashable, Codable, Sendable {
    /// A drawing of a few strokes, as a PNG, is far below this; the page refuses more.
    static let maxDrawingBytes = 64 * 1_024
    /// The selfie as the page makes it: at most `maxSelfieSide` pixels, a JPEG with no location.
    static let maxSelfieBytes = 400 * 1_024
    static let maxSelfieSide = 1_024

    /// The drawing, a PNG.
    var drawing: Data
    /// The front-camera photo, a JPEG; nil when the consent did not ask for one.
    var selfie: Data?
}
