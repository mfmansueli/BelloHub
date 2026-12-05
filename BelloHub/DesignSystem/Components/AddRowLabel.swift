//
//  AddRowLabel.swift
//  BelloHub
//

import SwiftUI

/// The label of the "+ New …" row that ends a list inside a form, a sheet or a day: a plus, a rose title, a full-height
/// tap area. The caller wraps it in a `Button` and gives that the identifier. A screen that manages a list has Add in
/// the list's header instead (`SectionHeader`, D167).
struct AddRowLabel: View {
    let title: LocalizedStringResource
    /// One line under the title, when the title alone does not say why.
    var detail: LocalizedStringKey?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        arranged
            .foregroundStyle(Palette.roseText)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    /// At the accessibility sizes the plus sits above the words, which then have the row's whole width: beside it
    /// "Adicionar consentimento" broke inside its last word at AX3 (owner 2026-11-30, D139m).
    /// The same plus and words in both, so the text grows in place (F2-11).
    private var arranged: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.xs))
            : AnyLayout(HStackLayout(spacing: Spacing.row))
        return layout {
            plus
            words
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, isLarge ? Spacing.xs : 0)
    }

    /// The plus takes the title's font, so it grows with the words at every size.
    private var plus: some View {
        Image(icon: .plus)
            .font(Typography.bodyStrong)
            .accessibilityHidden(true)
    }

    /// Wraps between words instead of truncating (ROW-1), and gets smaller before a word of it breaks.
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            WordFitTitle(
                text: title.resolved(in: locale), fonts: [Typography.bodyStrong], color: Palette.roseText,
                isHeader: false
            )
            if let detail { Text(detail).font(Typography.meta).foregroundStyle(Palette.ink2) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
