//
//  OptionActionRow.swift
//  BelloHub
//

import SwiftUI

/// A row under a list of options that does something with the list ("New option", "All options"): its words in the
/// accent, as tall as the options.
struct OptionActionRow: View {
    let title: Text
    let icon: Icon
    let identifier: String
    let action: () -> Void

    @Environment(\.controlSize) private var controlSize
    @Environment(\.isOnMist) private var isOnMist

    var body: some View {
        Button(action: action) {
            Label { title } icon: { Image(icon: icon).iconFont(16, weight: .semibold) }
                .font(Typography.bodyStrong)
                .foregroundStyle(isOnMist ? Palette.roseDeepText : Palette.accent)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: OptionCheckRow.minHeight(controlSize), alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier(identifier)
    }
}
