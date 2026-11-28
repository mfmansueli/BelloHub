//
//  BelloButtonStyle+Text.swift
//  BelloHub
//

import SwiftUI

extension BelloButtonStyle {
    /// The tertiary level: text only, no fill and no border, like the system's borderless buttons. Pressing dims the
    /// words as the system does; Show Borders underlines them, since nothing else says they are a button.
    struct TextStyle: ButtonStyle {
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.showsButtonShapes) private var showsButtonShapes
        @Environment(\.motionPolicy) private var policy

        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .underline(showsButtonShapes)
                .padding(.horizontal, Spacing.row)
                .contentShape(Rectangle())
                .opacity(configuration.isPressed ? 0.5 : 1)
                .animation(policy.allowsFade ? Motion.ease(Motion.Duration.press) : nil, value: configuration.isPressed)
                .opacity(isEnabled ? 1 : 0.4)
        }
    }
}
