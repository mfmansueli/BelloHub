//
//  AddRowLabel.swift
//  BelloHub
//

import SwiftUI

/// The label of the "+ New …" row that ends a list inside a form, a sheet or a day: a plus, a rose title, a full-height
/// tap area. The caller wraps it in a `Button` and gives that the identifier. A screen that manages a list has Add in
/// the list's header instead (`SectionHeader`, D167).
struct AddRowLabel: View {
    let title: LocalizedStringKey
    /// One line under the title, when the title alone does not say why.
    var detail: LocalizedStringKey?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        arranged
            .foregroundStyle(Palette.roseText)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    /// At the accessibility sizes the plus sits above the words, which then have the row's whole width: beside it
    /// "Adicionar consentimento" broke inside its last word at AX3 (owner 2026-11-30, D139m).
    @ViewBuilder
    private var arranged: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                plus
                words
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, Spacing.xs)
        } else {
            HStack(spacing: Spacing.row) {
                plus
                words
                Spacer(minLength: 0)
            }
        }
    }

    /// The plus takes the title's font, so it grows with the words at every size.
    private var plus: some View {
        Image(icon: .plus)
            .font(Typography.bodyStrong)
            .accessibilityHidden(true)
    }

    /// Wraps between words instead of truncating (ROW-1).
    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(title).font(Typography.bodyStrong)
            if let detail { Text(detail).font(Typography.meta).foregroundStyle(Palette.ink2) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
