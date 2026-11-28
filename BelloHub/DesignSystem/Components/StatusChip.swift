//
//  StatusChip.swift
//  BelloHub
//

import SwiftUI

/// A 26 pt capsule with a 6 pt dot and a word. Always a word, never color alone; with Differentiate Without Color the
/// dot becomes the status' symbol, so two chips side by side differ in shape too. A style that is not a status
/// (`leadsWithSymbol`, the place of a visit) always shows its symbol, at the same size and in the same capsule.
struct StatusChip: View {
    let label: LocalizedStringKey
    let style: StatusStyle
    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor

    var body: some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            if differentiatesWithoutColor || style.leadsWithSymbol {
                Image(icon: style.symbol)
                    .font(Typography.caption)
                    .foregroundStyle(style.foreground)
                    .accessibilityHidden(true)
            } else {
                Circle().fill(style.dot).frame(width: 6, height: 6).accessibilityHidden(true)
            }
            Text(label)
                .font(Typography.caption)
                .foregroundStyle(style.foreground)
        }
        .padding(.horizontal, Spacing.row)
        .frame(minHeight: 26)
        .background(style.background, in: Capsule())
        .accessibilityElement(children: .combine)
    }
}
