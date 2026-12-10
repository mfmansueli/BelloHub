//
//  ClientModeMissing.swift
//  BelloHub
//

import Foundation

/// What still keeps "Sign" dimmed on a consent in client mode (F9e, D240), in the order the screen asks for it. The
/// one-line hint under the button names them ("Missing: the signature and the selfie").
enum ClientModeMissing: String, CaseIterable, Sendable {
    /// "I have read and agree".
    case agreement
    /// A page of her document not initialled yet (D227).
    case initials
    /// The full name.
    case name
    case signature
    /// The selfie, when the consent asks for one (D191).
    case selfie

    /// The words inside "Missing: …", lowercase where the language allows.
    var words: LocalizedStringResource {
        switch self {
        case .agreement: "clientMode.missing.agreement"
        case .initials: "clientMode.missing.initials"
        case .name: "clientMode.missing.name"
        case .signature: "clientMode.missing.signature"
        case .selfie: "clientMode.missing.selfie"
        }
    }
}
