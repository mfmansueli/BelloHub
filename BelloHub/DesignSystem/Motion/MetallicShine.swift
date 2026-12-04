//
//  MetallicShine.swift
//  BelloHub
//

import SwiftUI

/// Words drawn in metal, with a light that slides across them over and over (D178: "PRO" in "Bello Hub PRO"). The
/// light is a gradient of the words' own color and a lighter one; both are measured on what is behind them, so the
/// words read at every moment. Only the fill changes, never the layout. At rest (Reduce Motion, Low Power Mode, UI
/// tests, pictures) the words are the plain metal color (`AmbientTimeline`).
struct MetallicShine: ViewModifier {
    let base: Color
    let shine: Color

    func body(content: Content) -> some View {
        AmbientTimeline { elapsed in
            let center = Self.center(elapsed)
            content.foregroundStyle(
                LinearGradient(
                    colors: [base, shine, base],
                    startPoint: UnitPoint(x: center - 0.5, y: 0.5), endPoint: UnitPoint(x: center + 0.5, y: 0.5)
                )
            )
        }
    }

    /// Where the light's middle is, in the words' widths: from half a width before them to half a width past them, so
    /// it enters and leaves unseen.
    static func center(_ elapsed: TimeInterval) -> CGFloat {
        -0.5 + 2 * CGFloat(Motion.Effect.cycle(elapsed, period: Motion.Effect.metal))
    }
}

extension View {
    /// Draws these words in metal with a moving light (`MetallicShine`).
    func metallicShine(base: Color = ProPalette.metal, shine: Color = ProPalette.metalShine) -> some View {
        modifier(MetallicShine(base: base, shine: shine))
    }
}
