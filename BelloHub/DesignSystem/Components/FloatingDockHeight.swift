//
//  FloatingDockHeight.swift
//  BelloHub
//

import SwiftUI

/// How tall the `FloatingDock` on screen is (0 when there is none), so a toast can float above the dock instead of
/// covering its button and the line above it ("6 chosen"). With more than one, the tallest counts.
struct FloatingDockHeight: PreferenceKey {
    static let defaultValue: CGFloat = 0

    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}
