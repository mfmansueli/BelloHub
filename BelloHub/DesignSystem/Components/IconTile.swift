//
//  IconTile.swift
//  BelloHub
//

import SwiftUI

/// The tinted square behind a symbol that leads a row or a card (More rows, the readiness checklist, choice cards,
/// Home's cards), rounded like a control. One component, so every tile in the app has the same size, radius and symbol
/// weight (D115). Its color says the area of the app (`IconTile.Area`, D158); the exceptions are a row that deletes
/// something (coral, a state) and a choice card's tile (orange while chosen). Decorative: the row's words say what it
/// is.
struct IconTile: View {
    /// The tile of a list row.
    static let side = Spacing.touchTarget
    /// The tile of a card in a grid of choices (professions), where five rows of cards must fit one iPhone screen at
    /// the default text size: same radius ratio, wash and weight, a smaller square.
    static let compactSide: CGFloat = 28

    private let icon: Icon
    private let side: CGFloat
    private let foreground: Color
    private let wash: Color

    init(icon: Icon, area: Area, isDestructive: Bool = false, side: CGFloat = IconTile.side) {
        self.icon = icon
        self.side = side
        foreground = isDestructive ? Palette.coralText : area.icon
        wash = isDestructive ? Palette.coralBg : area.wash
    }

    /// The tile of a choice card: the choice is what she can tap, so it is orange while chosen and neutral otherwise.
    init(icon: Icon, isChosen: Bool, side: CGFloat = IconTile.side) {
        self.icon = icon
        self.side = side
        foreground = isChosen ? Palette.roseDeepText : Palette.neutralText
        wash = isChosen ? Palette.roseWash : Palette.neutralWash
    }

    var body: some View {
        Image(icon: icon)
            .iconFont(side >= Self.side ? 17 : 15)
            .foregroundStyle(foreground)
            .frame(width: side, height: side)
            .background(wash, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
            .accessibilityHidden(true)
    }

    /// The control radius at the row size, the same proportion at the compact size.
    private var radius: CGFloat {
        Radius.control * side / Self.side
    }
}

#Preview {
    HStack {
        ForEach(IconTile.Area.allCases, id: \.self) { IconTile(icon: .document, area: $0) }
        IconTile(icon: .trash, area: .clients, isDestructive: true)
        IconTile(icon: .lash, isChosen: true, side: IconTile.compactSide)
    }
    .padding()
    .background(Palette.bg)
}
