//
//  HomeOfferCard.swift
//  BelloHub
//

import SwiftUI

/// The one shape of an offer on Home (D162): an icon in its area's color, a title, a line, and quiet links under them.
struct HomeOfferCard<Links: View>: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    let message: Text
    /// Something failed: the tile says so in coral.
    var isAlert = false
    /// On the whole card; the title and the message take `.title` and `.message`.
    let identifier: String
    @ViewBuilder let links: Links

    var body: some View {
        IconBesideText {
            IconTile(icon: icon, area: area, isDestructive: isAlert)
        } words: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("\(identifier).title")
                message
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("\(identifier).message")
                FlowLayout(spacing: Spacing.lg, lineSpacing: 0, wrapsLongChildren: true) { links }
                    // The links' 44 pt targets reach into the card's inset, so the card is even above and below.
                    .padding(.bottom, -Spacing.sm)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    HomeOfferCard(
        icon: .bell, area: .messages, title: Text(verbatim: "Know when something needs you"),
        message: Text(verbatim: "The lock screen never shows a name."), identifier: "preview"
    ) {
        Button {} label: { Text(verbatim: "Allow") }.buttonStyle(.belloLink)
        Button {} label: { Text(verbatim: "Not now") }.buttonStyle(.belloLink)
    }
    .padding()
    .background { MistBackdrop() }
}
#endif
