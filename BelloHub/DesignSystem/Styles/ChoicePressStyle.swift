//
//  ChoicePressStyle.swift
//  BelloHub
//

import SwiftUI

/// The press feedback every choice card shares (`ChoiceCard`, Plan's period tiles): a slight shrink while held (none
/// with Reduce Motion).
struct ChoicePressStyle: ButtonStyle {
    @Environment(\.motionPolicy) private var policy

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed && policy.allowsMovement ? Motion.pressScaleRow : 1)
            .animation(policy.allowsMovement ? Motion.ease(Motion.Duration.press) : nil, value: configuration.isPressed)
    }
}
