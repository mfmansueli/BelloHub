//
//  ChoicePressStyle.swift
//  BelloHub
//

import SwiftUI

/// The press feedback the tappable tiles share (Plan's period tiles, the background tiles, the glass icon buttons): a
/// slight shrink while held (none with Reduce Motion).
struct ChoicePressStyle: ButtonStyle {
    @Environment(\.motionPolicy) private var policy

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && policy.allowsMovement ? Motion.pressScaleRow : 1)
            .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.press) : nil, value: configuration.isPressed)
    }
}
