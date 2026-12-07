//
//  WelcomeLoopBubble.swift
//  BelloHub
//

import SwiftUI

/// A chat bubble with its small corner on the sender's side.
struct WelcomeLoopBubble: ViewModifier {
    let isMine: Bool
    let scale: WelcomeLoopScale

    func body(content: Content) -> some View {
        let big = scale(16), small = scale(6)
        content
            .font(WelcomeLoopTypography.sans(scale(14)))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, scale(11))
            .padding(.vertical, scale(8))
            .background(
                isMine ? IconTile.Area.messages.wash : Palette.surface,
                in: UnevenRoundedRectangle(
                    topLeadingRadius: big, bottomLeadingRadius: isMine ? big : small,
                    bottomTrailingRadius: isMine ? small : big, topTrailingRadius: big, style: .continuous
                )
            )
    }
}
