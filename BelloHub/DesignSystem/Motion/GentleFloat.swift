//
//  GentleFloat.swift
//  BelloHub
//

import SwiftUI

/// A view that floats up and down a few points, slowly (D178: the icon on Plan's hero). Only its drawing moves (an
/// offset), never the layout. Still with Reduce Motion, in Low Power Mode, in UI tests and in pictures
/// (`AmbientTimeline`).
struct GentleFloat: ViewModifier {
    func body(content: Content) -> some View {
        AmbientTimeline { elapsed in
            content.offset(
                y: -Motion.Effect.floatDistance * Motion.Effect.swing(elapsed, period: Motion.Effect.float)
            )
        }
    }
}

extension View {
    /// Floats this view gently up and down (`GentleFloat`).
    func gentleFloat() -> some View {
        modifier(GentleFloat())
    }
}
