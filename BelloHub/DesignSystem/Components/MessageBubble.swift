//
//  MessageBubble.swift
//  BelloHub
//

import SwiftUI

/// A message as the client will get it, in the messages area's teal (D163, F4): the words she sends, and under them
/// what the caller adds (the link, a button).
struct MessageBubble<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) { content }
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Spacing.md)
            .background(AreaPalette.messagesWash, in: shape)
            // Its links take the deeper accent, as on a mist: the plain one only just reaches 4.5:1 on the light teal.
            .environment(\.isOnMist, true)
    }

    /// The small corner points to who sends it, as chat bubbles do.
    private var shape: UnevenRoundedRectangle {
        UnevenRoundedRectangle(
            topLeadingRadius: Radius.card, bottomLeadingRadius: Radius.bubbleTail, bottomTrailingRadius: Radius.card,
            topTrailingRadius: Radius.card, style: .continuous
        )
    }
}

#if DEBUG
#Preview {
    MessageBubble {
        Text(verbatim: "Hi Marina! This is Maria, with a form for you to answer.").font(Typography.callout)
    }
    .padding()
    .background(MistBackdrop())
}
#endif
