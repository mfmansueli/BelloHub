//
//  IntelligenceButton.swift
//  BelloHub
//

import SwiftUI

/// The full-width door to "her own form" (D189, plan section F6): an icon tile, the title, and on an iPhone with Apple
/// Intelligence the words "Apple Intelligence" in the hero's colors, a light that turns along the border
/// (`rotatingGradientBorder`) and a shine that crosses it now and then, as on the Pro button (`shineSweep`, composited
/// so the words stay readable under it). On an iPhone without Apple Intelligence it is the same button without the name
/// and without the light. Both lights stand still with Reduce Motion, in Low Power Mode and in UI tests. The name shows
/// with the system's own `apple.intelligence` symbol in the same colors (forms plan decision 7, D218), only where the
/// iPhone has Apple Intelligence; never Apple's logo. A tap opens a native menu (forms plan decision 7, F1-ia: where
/// the paper comes from), so the door needs no screen of its own. Generic: the screen gives the words, the icon and the
/// menu's items.
struct IntelligenceButton<Items: View>: View {
    /// The words of the button, already in the screen's language, so their longest word can be measured.
    let title: String
    /// What the door does, one line under the title (F1, #15), already in the screen's language.
    var detail: String?
    let icon: Icon
    let area: IconTile.Area
    /// The iPhone has Apple Intelligence on: the name and the light show.
    let showsIntelligence: Bool
    let identifier: String?
    private let items: Items

    init(
        title: String, detail: String? = nil, icon: Icon = .scan, area: IconTile.Area = .forms,
        showsIntelligence: Bool, identifier: String? = nil, @ViewBuilder menu: () -> Items
    ) {
        self.title = title
        self.detail = detail
        self.icon = icon
        self.area = area
        self.showsIntelligence = showsIntelligence
        self.identifier = identifier
        items = menu()
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
    }

    var body: some View {
        Menu {
            items
        } label: {
            IntelligenceButtonLabel(
                title: title, detail: detail, icon: icon, area: area, showsIntelligence: showsIntelligence
            )
        }
        .menuStyle(.button)
        .buttonStyle(RowPressStyle())
        .rotatingGradientBorder(
            in: shape, colors: IntelligencePalette.colors, glow: IntelligencePalette.glow,
            isActive: showsIntelligence
        )
        .shineSweep(in: shape, isActive: showsIntelligence)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier(identifier ?? "")
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        IntelligenceButton(title: "From your own form", showsIntelligence: true) {
            Button {} label: { Text(verbatim: "Scan") }
        }
        IntelligenceButton(title: "From your own form", showsIntelligence: false) {
            Button {} label: { Text(verbatim: "Scan") }
        }
    }
    .padding()
    .background(Palette.bg)
}
#endif
