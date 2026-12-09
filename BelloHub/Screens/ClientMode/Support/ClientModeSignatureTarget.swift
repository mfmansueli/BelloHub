//
//  ClientModeSignatureTarget.swift
//  BelloHub
//

import Foundation

/// What the signature screen (F9e-assinar) signs: the consent, or a signature step of a form (W5's in person twin).
enum ClientModeSignatureTarget: Hashable, Sendable {
    case consent
    case question(UUID)
}
