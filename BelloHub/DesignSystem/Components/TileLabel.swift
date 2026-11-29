//
//  TileLabel.swift
//  BelloHub
//

import SwiftUI

/// The label of a tile button (`.belloPrimaryTile`, `.belloSecondaryTile`, `.belloOnHeroTile`): the icon over the
/// words, centered. The words wrap between whole words only and the tile asks for the width of its longest word
/// (`WordFitLayout`), so a `FittingRow` keeps two tiles side by side while every word fits half the row and stacks
/// them otherwise: "Enregistrer une visite" takes two lines in a half-width tile, and no word is ever broken (ROW-1,
/// HOME-2). The font and color are the button style's.
struct TileLabel: View {
    let title: LocalizedStringResource
    let icon: Icon
    @Environment(\.locale) private var locale

    init(_ title: LocalizedStringResource, icon: Icon) {
        self.title = title
        self.icon = icon
    }

    private var words: [String] { WordFitLayout.words(of: title.resolved(in: locale)) }

    var body: some View {
        VStack(spacing: Spacing.xs) {
            Image(icon: icon)
                .iconFont(20, weight: .semibold)
                .accessibilityHidden(true)
            WordFitLayout {
                Text(title.localized(in: locale))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
                // One hidden copy with a word per line: its width is the widest word. One copy, not one per word, so
                // the snapshot harness can tell it is not drawn (copies stacked at one origin hid each other there).
                // Zero height, drawn above its origin: never on the label's own words, even when they wrap one per line.
                Text(verbatim: words.joined(separator: "\n")).fixedSize()
                    .frame(height: 0, alignment: .bottom)
                    .hidden()
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    FittingRow(fillsWidth: true) {
        Button {} label: { TileLabel("home.quick.newAppointment", icon: .plus) }
            .buttonStyle(.belloPrimaryTile)
        Button {} label: { TileLabel("home.quick.registerVisit", icon: .compose) }
            .buttonStyle(.belloSecondaryTile)
    }
    .padding()
    .background(Palette.bg)
}
