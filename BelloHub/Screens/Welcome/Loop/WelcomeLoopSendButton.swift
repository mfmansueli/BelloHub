//
//  WelcomeLoopSendButton.swift
//  BelloHub
//

import SwiftUI

/// The round send button of the follow-up row and of the conversation, in the messages area's teal. A picture: the
/// welcome loop's stage is not interactive.
struct WelcomeLoopSendButton: View {
    let scale: WelcomeLoopScale

    var body: some View {
        Image(icon: .send)
            .font(WelcomeLoopTypography.sans(scale(16), weight: .semibold))
            .foregroundStyle(IconTile.Area.messages.badge)
            .scaleEffect(x: scale.isRightToLeft ? -1 : 1)
            .frame(width: scale(40), height: scale(40))
            .background(IconTile.Area.messages.icon, in: Circle())
    }
}
