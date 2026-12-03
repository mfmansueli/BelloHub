//
//  RowPressStyle.swift
//  BelloHub
//

import SwiftUI

/// The press feedback of a row or a card that opens something (docs/09-MOTION.md section 3.2): it shrinks to 0.985 and
/// dims a little while held, with the one curve. With Reduce Motion nothing shrinks and it dims more, so a press is
/// always seen. The look is the caller's. Why not `.plain`: the system only dims it, and the prototype's rows shrink.
struct RowPressStyle: ButtonStyle {
    @Environment(\.motionPolicy) private var policy
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && policy.allowsMovement ? Motion.pressScaleRow : 1)
            .opacity(opacity(isPressed: configuration.isPressed))
            .animation(policy.allowsFade ? Motion.ease(Motion.Duration.press) : nil, value: configuration.isPressed)
    }

    private func opacity(isPressed: Bool) -> Double {
        guard isEnabled else { return Motion.disabledOpacity }
        return isPressed ? Self.pressedOpacity(policy: policy) : 1
    }

    static func pressedOpacity(policy: MotionPolicy) -> Double {
        policy.allowsMovement ? Motion.pressOpacity : Motion.pressOpacityStill
    }
}

extension ButtonStyle where Self == RowPressStyle {
    /// A row or a card that opens something.
    static var belloRow: RowPressStyle { RowPressStyle() }
}
