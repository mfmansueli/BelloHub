//
//  EnvironmentValues+TabVisits.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// How many times she came to the tab this view is in by choosing it (`MainView`). The hero's sheen crosses once
    /// per visit, as in the prototype, and not when she only comes back from a screen of the same tab.
    @Entry var tabVisits = 0
}
