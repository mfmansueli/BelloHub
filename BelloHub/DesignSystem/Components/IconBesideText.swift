//
//  IconBesideText.swift
//  BelloHub
//

import SwiftUI

/// A card's icon tile beside its words, and above them at the accessibility text sizes, so the words keep the card's
/// whole width: beside them the 44 pt tile left German "Buchungsseite" and "Registrierungen" a column too narrow on an
/// SE, and they broke inside the word (SNAP-1's snapshots). The same rule as `InlineNotice`, `AlertCard` and
/// `ListRowContent`.
struct IconBesideText<Icon: View, Words: View>: View {
    @ViewBuilder var icon: Icon
    @ViewBuilder var words: Words

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        layout {
            icon
            words.frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.row))
    }
}

#if DEBUG
#Preview {
    IconBesideText {
        IconTile(icon: .globe, area: .agenda)
    } words: {
        Text(verbatim: "Deine Buchungsseite ist noch nicht online").font(Typography.bodyStrong)
    }
    .padding()
    .environment(\.dynamicTypeSize, .accessibility3)
}
#endif
