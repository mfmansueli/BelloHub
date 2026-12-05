//
//  MotionSwapModifier.swift
//  BelloHub
//

import SwiftUI

/// Content that a segmented choice swaps in place (the record's parts): the old one fades out while the new one fades
/// in, in the same spot (docs/09-MOTION.md section 3.4). Both lie on each other while it lasts, or the new one would
/// start under the old one and jump up.
private struct MotionSwapModifier<ID: Hashable>: ViewModifier {
    let id: ID
    @Environment(\.motionPolicy) private var policy

    func body(content: Content) -> some View {
        ZStack(alignment: .topLeading) {
            content
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .id(id)
                .transition(.opacity)
        }
        .animation(MotionChange.animation(.fade, policy: policy), value: id)
    }
}

extension View {
    /// Crossfades this content when `id`, the chosen option, changes.
    func motionSwap<ID: Hashable>(_ id: ID) -> some View {
        modifier(MotionSwapModifier(id: id))
    }
}
