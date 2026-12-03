//
//  AllOptionsLabel.swift
//  BelloHub
//

import SwiftUI

/// "All options (12)" under a list that shows only the first ones: the words of the link that pushes the whole list.
struct AllOptionsLabel: View {
    let count: Int

    @Environment(\.locale) private var locale
    @Environment(\.controlSize) private var controlSize
    @Environment(\.isOnMist) private var isOnMist

    var body: some View {
        HStack(spacing: Spacing.row) {
            Text(spoken: LocalizedStringResource("options.all", defaultValue: "All options (\(count))"), locale: locale)
                .font(Typography.bodyStrong)
                .foregroundStyle(isOnMist ? Palette.roseDeepText : Palette.accent)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, minHeight: OptionCheckRow.minHeight(controlSize))
        .contentShape(Rectangle())
    }
}
