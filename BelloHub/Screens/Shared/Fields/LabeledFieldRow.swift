//
//  LabeledFieldRow.swift
//  BelloHub
//

import SwiftUI

/// A row of a form card: the label in a 96 pt column and the field after it ("Name  Name it your way"), while the
/// label fits that column on one line; otherwise the field goes under the label (`LabelValueLayout`, ROW-1). A fixed
/// "stack at accessibility sizes" rule broke "Kategorie" or "Categoria" letter by letter in the column at the larger
/// default sizes. The label is plain text for the eye; the field carries the accessibility label itself.
struct LabeledFieldRow<Field: View>: View {
    let label: LocalizedStringKey
    @ViewBuilder var field: Field

    var body: some View {
        LabelValueLayout(spacing: Spacing.md, lineSpacing: Spacing.xs, labelColumn: 96) {
            labelText
            fieldView
        }
        .padding(.vertical, Spacing.xs)
        .padding(.horizontal, Spacing.md)
        .frame(minHeight: 56)
    }

    private var labelText: some View {
        Text(label).font(Typography.body).foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityHidden(true)
    }

    private var fieldView: some View {
        field.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
