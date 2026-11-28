//
//  ChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// The form row of a choice made on its own screen (D108, DESIGN.md "Choice pattern"): the title, the current choice
/// (or "Choose" in the secondary ink when there is none) and the forward chevron, like a row of Settings or Calendar's
/// event form. `leading` adds the client's avatar. The value sits beside the title only while each fits on one line;
/// otherwise (long words in pt-BR, de, tr, hi or ar, or the accessibility text sizes) it moves under the title, so the
/// row grows instead of cutting or squeezing either one. The rule is `LabelValueLayout`'s (ROW-1, D110), the one every
/// label + value row shares; this row only adds the avatar and the chevron.
/// The label of `ChoiceLink`, which carries its spoken name.
struct ChoiceRow<Leading: View>: View {
    let title: LocalizedStringResource
    /// The chosen value as the row shows it; nil shows `placeholder`.
    let value: String?
    var placeholder = LocalizedStringResource("choice.choose", defaultValue: "Choose")
    /// Inside a native `Form` or `List`: the system draws the chevron and the row insets, so the row does not.
    var isListRow = false
    /// Off inside a card that already pads its content (the visit form's details card).
    var padsEdges = true
    @ViewBuilder var leading: Leading

    @Environment(\.locale) private var locale

    var body: some View {
        HStack(spacing: Spacing.row) {
            leading
            LabelValueLayout {
                titleText.fixedSize(horizontal: false, vertical: true)
                valueText.fixedSize(horizontal: false, vertical: true)
            }
            // A link's label centers a wrapped line by default; the second line starts under the first.
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if !isListRow {
                // `chevron.forward` already points the reading way; flipping it again pointed it back in Arabic.
                Image(icon: .forward)
                    .iconFont(14, weight: .semibold)
                    .foregroundStyle(Palette.ink3)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, isListRow || !padsEdges ? 0 : Spacing.md)
        .padding(.vertical, Spacing.xs)
        .frame(maxWidth: .infinity, minHeight: isListRow ? Spacing.touchTarget : 56)
        .contentShape(Rectangle())
    }

    // MARK: - Parts

    private var titleText: some View {
        Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
    }

    private var valueText: some View {
        Text(spoken: value ?? placeholder.resolved(in: locale), locale: locale)
            .font(Typography.body)
            .foregroundStyle(value == nil ? Palette.ink2 : Palette.roseText)
    }
}

extension ChoiceRow where Leading == EmptyView {
    init(
        title: LocalizedStringResource, value: String?, placeholder: LocalizedStringResource? = nil,
        isListRow: Bool = false
    ) {
        self.init(title: title, value: value, isListRow: isListRow) { EmptyView() }
        if let placeholder { self.placeholder = placeholder }
    }
}
