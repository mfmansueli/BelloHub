//
//  PopIn.swift
//  BelloHub
//

import SwiftUI

/// A picture that pops in when it appears: it grows from small with one soft overshoot (`Motion.soft`, D178: the
/// icon of the welcome to Pro). With Reduce Motion it only fades in; in UI tests it is simply there.
struct PopIn: ViewModifier {
    @Environment(\.motionPolicy) private var policy
    @State private var isShown = false

    private static var startScale: CGFloat { 0.3 }

    func body(content: Content) -> some View {
        content
            .scaleEffect(isShown || !policy.allowsMovement ? 1 : Self.startScale)
            .opacity(isShown || !policy.allowsFade ? 1 : 0)
            .onAppear {
                withAnimation(
                    policy.allowsMovement ? Motion.soft(Motion.Effect.pop) : Motion.ease(Motion.Duration.reducedFade)
                ) {
                    isShown = true
                }
            }
    }
}

extension View {
    /// Pops this picture in when it appears (`PopIn`).
    func popIn() -> some View {
        modifier(PopIn())
    }
}
