//
//  EnvironmentValues+Mist.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// What is drawn sits on the drifting mist (`MistBackdrop`): the accent of its links turns `roseDeepText`, which
    /// reads on the mist in light where `roseText` does not.
    @Entry var isOnMist = false
}
