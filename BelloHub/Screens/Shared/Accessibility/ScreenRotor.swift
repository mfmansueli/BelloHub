//
//  ScreenRotor.swift
//  BelloHub
//

import Foundation

/// One custom VoiceOver rotor of a screen (`View.rotors(_:in:locale:)`): its name and its stops, in the order the
/// rotor visits them.
struct ScreenRotor: Identifiable {
    let title: LocalizedStringResource
    let entries: [RotorEntry]

    var id: String { title.key }
}
