//
//  ScreenSeal.swift
//  BelloHub
//

import SwiftUI

/// The icon of a whole screen in its round wash (devices and keys: K10's refusal, K17's device): bigger than a row's
/// `IconTile` and, like it, colored by its area (D158) or by the coral of a refusal, never by a color a screen picks.
struct ScreenSeal: View {
    enum Tone {
        case area(IconTile.Area)
        /// A refusal or a stop: the coral of the destructive tile.
        case alert
    }

    let icon: Icon
    let tone: Tone
    var side: CGFloat = 72

    var body: some View {
        Image(icon: icon)
            .font(Typography.title)
            .foregroundStyle(foreground)
            .frame(width: side, height: side)
            .background(wash, in: Circle())
            .accessibilityHidden(true)
    }

    private var foreground: Color {
        switch tone {
        case .area(let area): area.icon
        case .alert: Palette.coralText
        }
    }

    private var wash: Color {
        switch tone {
        case .area(let area): area.wash
        case .alert: Palette.coralBg
        }
    }
}

#Preview {
    HStack(spacing: Spacing.lg) {
        ScreenSeal(icon: .iPhone, tone: .area(.agenda))
        ScreenSeal(icon: .shield, tone: .alert, side: 64)
    }
    .padding()
}
