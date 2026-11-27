//
//  EnvironmentValues+Rotor.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// The namespace of the screen's custom rotors (`rotors(_:in:)`). The elements a rotor stops on are drawn by many
    /// small views (a visit block, a home row, every alert card), so the screen hands its namespace down here instead
    /// of through every initializer. Nil outside a screen with rotors: `rotorStop(_:)` then does nothing.
    @Entry var rotorNamespace: Namespace.ID?
}
