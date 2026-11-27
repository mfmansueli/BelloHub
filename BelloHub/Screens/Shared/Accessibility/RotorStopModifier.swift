//
//  RotorStopModifier.swift
//  BelloHub
//

import SwiftUI

/// Marks an element as a stop of the screen's custom rotors (`View.rotorStop(_:)`), in the namespace the screen put in
/// the environment.
struct RotorStopModifier: ViewModifier {
    let id: String
    @Environment(\.rotorNamespace) private var namespace

    func body(content: Content) -> some View {
        if let namespace {
            content.accessibilityRotorEntry(id: id, in: namespace)
        } else {
            content
        }
    }
}
