//
//  ShineSweep.swift
//  BelloHub
//

import SwiftUI

/// A band of light that crosses a primary button every few seconds, ported from Cue Studio at the owner's request
/// (2026-11-29, Plan's purchase button): 70 pt wide, tilted 15 degrees, at most 35 % white, 0.8 s per crossing, every
/// 3.6 s, the first 1.2 s after the button appears (`ShineBand`, `Motion`). At most one element of a screen shines.
///
/// The band is composited with the overlay blend, not drawn plainly on top as in Cue Studio: on Bello Hub's orange the
/// near-black label turned grey under a plain 35 % white band (2.9:1 at its brightest point). The overlay blend lights
/// the orange and leaves a dark label dark; `ShineContrastTests` measures the label at the band's brightest point in
/// every appearance.
///
/// Not drawn with Reduce Motion, Prefer Cross-Fade Transitions or Low Power Mode, in UI tests, while the scene is not
/// active, or while `isActive` is false (a busy or disabled button), and it stops after `Motion.ambientLimit`, like
/// the hero's drift. It never takes a touch and VoiceOver never meets it.
struct ShineSweep<S: Shape>: ViewModifier {
    let shape: S
    let isActive: Bool

    @Environment(\.motionPolicy) private var policy
    @Environment(\.scenePhase) private var scenePhase
    @State private var crossings = 0.0

    func body(content: Content) -> some View {
        content.overlay {
            if runs {
                ShineBand(progress: crossings)
                    // In Arabic the light crosses in the reading direction too.
                    .flipsForRightToLeftLayoutDirection(true)
                    .blendMode(.overlay)
                    .clipShape(shape)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .task { await sweep() }
            }
        }
    }

    private var runs: Bool {
        isActive && policy.allowsTravel && policy.allowsAmbient && scenePhase == .active
    }

    /// One crossing at each start; leaving the screen (or `runs` turning false) removes the band and ends this.
    private func sweep() async {
        var elapsed: TimeInterval = 0
        for start in ShineBand.crossingStarts() {
            try? await Task.sleep(for: .seconds(start - elapsed))
            guard !Task.isCancelled else { return }
            elapsed = start
            withAnimation(.linear(duration: Motion.Duration.shineSweep)) { crossings += 1 }
        }
    }
}

extension View {
    /// A band of light that crosses this primary button every few seconds while `isActive` (`ShineSweep`). One per
    /// screen.
    func shineSweep(in shape: some Shape = Capsule(), isActive: Bool = true) -> some View {
        modifier(ShineSweep(shape: shape, isActive: isActive))
    }
}
