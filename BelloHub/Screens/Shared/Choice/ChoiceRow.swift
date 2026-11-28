//
//  ChoiceRow.swift
//  BelloHub
//

import SwiftUI

/// The form row of a choice made on its own screen (D108, DESIGN.md "Choice pattern"): the title, the current choice
/// (or "Choose" in the secondary ink when there is none) and the forward chevron, like a row of Settings or Calendar's
/// event form. `leading` adds the client's avatar. The value sits beside the title only while each fits on one line;
/// otherwise (long words in pt-BR, de, tr, hi or ar, or the accessibility text sizes) it moves under the title, so the
/// row grows instead of cutting or squeezing either one.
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

    var body: some View {
        HStack(spacing: Spacing.row) {
            leading
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    stacked
                } else {
                    // The first layout whose one-line width fits wins: side by side, else stacked.
                    ViewThatFits(in: .horizontal) {
                        sideBySide
                        stacked
                    }
                }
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

    // MARK: - Parts

    /// Title and value each on one line, the value at the trailing end: only offered when both fit whole.
    private var sideBySide: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
            titleText.lineLimit(1).fixedSize()
            Spacer(minLength: Spacing.row)
            valueText.lineLimit(1).fixedSize()
        }
    }

    /// The value under the title, both wrapping as long as they need.
    private var stacked: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            titleText.fixedSize(horizontal: false, vertical: true)
            valueText.multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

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
