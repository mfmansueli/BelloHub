//
//  View+LitOutline.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Lit by a check that found the row missing (D261's Go online, D276): an accent outline around the row, extracted
    /// from `ChecklistRow`. The caller decides how long. With Reduce Motion the outline comes and stays without an
    /// animation.
    func litOutline(_ isLit: Bool) -> some View {
        modifier(LitOutline(isLit: isLit))
    }
}

private struct LitOutline: ViewModifier {
    let isLit: Bool
    @Environment(\.motionPolicy) private var policy

    func body(content: Content) -> some View {
        content
            .overlay {
                if isLit {
                    RoundedRectangle(cornerRadius: Radius.control)
                        .strokeBorder(Palette.accent, lineWidth: 2)
                        .padding(Spacing.xxs)
                        .accessibilityHidden(true)
                }
            }
            .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.fade) : nil, value: isLit)
    }
}
