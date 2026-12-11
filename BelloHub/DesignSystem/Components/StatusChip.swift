//
//  StatusChip.swift
//  BelloHub
//

import SwiftUI

/// A 26 pt capsule with a word. Always a word, never color alone; with Differentiate Without Color the status' symbol
/// leads it, so two chips side by side differ in shape too. A style that is not a status (`leadsWithSymbol`, the place
/// of a visit, the amber "No price") always shows its symbol, at the same size and in the same capsule. One chip per
/// row (D273): every chip of the app is this one, in one of `StatusPalette`'s styles.
struct StatusChip: View {
    let label: Text
    let style: StatusStyle
    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor

    init(label: LocalizedStringKey, style: StatusStyle) {
        self.label = Text(label)
        self.style = style
    }

    /// For words built from a number ("Version 2"), whose key is not the text itself.
    init(text: Text, style: StatusStyle) {
        self.label = text
        self.style = style
    }

    var body: some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            if differentiatesWithoutColor || style.leadsWithSymbol {
                Image(icon: style.symbol)
                    .font(Typography.caption)
                    .foregroundStyle(style.foreground)
                    .accessibilityHidden(true)
            }
            label
                .font(Typography.caption)
                .foregroundStyle(style.foreground)
        }
        .padding(.horizontal, Spacing.row)
        .frame(minHeight: 26)
        .background(style.background, in: Capsule())
        .overlay { if let edge = style.edge { Capsule().strokeBorder(edge, lineWidth: 1) } }
        .accessibilityElement(children: .combine)
    }
}

extension StatusChip {
    /// The amber "No price" chip (D256) of a service, an option or a readiness row that waits for its value. One chip
    /// everywhere the same thing appears (Services, the editor, Booking page's "Before going online").
    static var valueMissing: StatusChip {
        StatusChip(label: "valueMissing.chip", style: StatusPalette.valueMissing)
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        StatusChip.valueMissing
        StatusChip.valueMissing.environment(\.colorScheme, .dark)
        StatusChip(label: "checklist.required", style: StatusPalette.attention)
    }
    .padding()
    .background(Palette.surface)
}
#endif
