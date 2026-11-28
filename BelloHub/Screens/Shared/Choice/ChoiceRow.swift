//
//  ChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// The form row of a choice made on its own screen (D108, DESIGN.md "Choice pattern"): the title, the current choice
/// (or "Choose" in the secondary ink when there is none) and the forward chevron, like a row of Settings or Calendar's
/// event form. `leading` adds the client's avatar. At the accessibility text sizes the value moves under the title.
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

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    private var isStacked: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        HStack(spacing: Spacing.row) {
            leading
            let layout = isStacked
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xxs))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: Spacing.row))
            layout {
                Text(spoken: title, locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(spoken: value ?? placeholder.resolved(in: locale), locale: locale)
                    .font(Typography.body)
                    .foregroundStyle(value == nil ? Palette.ink2 : Palette.roseText)
                    .multilineTextAlignment(isStacked ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: isStacked ? .leading : .trailing)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if !isListRow {
                Image(icon: .forward)
                    .iconFont(14, weight: .semibold)
                    .foregroundStyle(Palette.ink3)
                    .flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, isListRow || !padsEdges ? 0 : Spacing.md)
        .padding(.vertical, Spacing.xs)
        .frame(maxWidth: .infinity, minHeight: isListRow ? Spacing.touchTarget : 56)
        .contentShape(Rectangle())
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
