//
//  IconTile.swift
//  BelloHub
//

import SwiftUI

/// The tinted square behind a symbol that leads a row or a card (More rows, the readiness checklist, choice cards,
/// Home's cards): a `Palette` wash with its matching deep text color, rounded like a control. One component, so every
/// tile in the app has the same size, radius, wash and symbol weight (D115). Decorative: the row's words say what it
/// is.
struct IconTile: View {
    /// The tile's color pair, always a wash with the text color measured against it (3:1 or more for the symbol,
    /// `PaletteContrastTests`).
    enum Tint: Sendable {
        case rose
        case sage
        case peach
        case neutral

        var foreground: Color {
            switch self {
            case .rose: Palette.roseDeepText
            case .sage: Palette.sageText
            case .peach: Palette.peachText
            case .neutral: Palette.neutralText
            }
        }

        var background: Color {
            switch self {
            case .rose: Palette.roseWash
            case .sage: Palette.sageWash
            case .peach: Palette.peachWash
            case .neutral: Palette.neutralWash
            }
        }
    }

    /// The tile of a list row.
    static let side = Spacing.touchTarget
    /// The tile of a card in a grid of choices (professions), where five rows of cards must fit one iPhone screen at
    /// the default text size: same radius ratio, wash and weight, a smaller square.
    static let compactSide: CGFloat = 32

    let icon: Icon
    var tint = Tint.rose
    var side = IconTile.side

    var body: some View {
        Image(icon: icon)
            .iconFont(side >= Self.side ? 17 : 15)
            .foregroundStyle(tint.foreground)
            .frame(width: side, height: side)
            .background(tint.background, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .accessibilityHidden(true)
    }

    /// The control radius at the row size, the same proportion at the compact size.
    private var radius: CGFloat {
        Radius.control * side / Self.side
    }
}

#Preview {
    HStack {
        IconTile(icon: .link)
        IconTile(icon: .studio, tint: .neutral)
        IconTile(icon: .lash, tint: .rose, side: IconTile.compactSide)
    }
    .padding()
    .background(Palette.bg)
}
