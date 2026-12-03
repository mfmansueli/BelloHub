//
//  RememberAlwaysCard.swift
//  BelloHub
//

import SwiftUI

/// After a visit is saved: "Always remember about Marina?" (10Q). Optional, with nothing chosen; Done is always there.
struct RememberAlwaysCard: View {
    @Bindable var viewModel: RememberAlwaysViewModel
    let firstName: String
    let onSee: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Label {
                Text(spoken: LocalizedStringResource(
                    "rememberAlways.title", defaultValue: "Always remember about \(firstName)?"
                ), locale: locale)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            } icon: {
                Image(icon: .user).iconFont(17, weight: .semibold).foregroundStyle(Palette.peachText)
            }
            .accessibilityAddTraits(.isHeader)
            if !viewModel.loadFailed {
                Text(viewModel.candidates.isEmpty ? "rememberAlways.hint.empty" : "rememberAlways.hint")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            RememberAlwaysChips(viewModel: viewModel, firstName: firstName, onSee: onSee)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("rememberAlways.card")
    }
}
