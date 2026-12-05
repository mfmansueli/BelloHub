//
//  LabelOverValueRow.swift
//  BelloHub
//

import SwiftUI

/// What a record says, one answer per row of a `ListCard` (the prototype's `.qa`): the question small on top and the
/// answer under it in bold. For answers, which may be long; a short fact beside its label is `LabeledValueRow`.
struct LabelOverValueRow<Value: View, Detail: View>: View {
    let label: Text
    /// A private answer says so beside its label.
    var lockLabel: Text?
    @ViewBuilder var value: Value
    @ViewBuilder var detail: Detail

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            HStack(spacing: Spacing.xs) {
                label
                if let lockLabel {
                    Image(icon: .lock).accessibilityLabel(lockLabel)
                }
            }
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            value
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
            detail
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

extension LabelOverValueRow where Detail == EmptyView {
    init(label: Text, @ViewBuilder value: () -> Value) {
        self.init(label: label, value: value, detail: { EmptyView() })
    }
}

#Preview {
    ListCard(dividerInset: Spacing.md) {
        LabelOverValueRow(label: Text(verbatim: "Procedimento")) {
            Text(verbatim: "Limpeza de pele profunda, Extração")
        }
        LabelOverValueRow(
            label: Text(verbatim: "Observação"), lockLabel: Text(verbatim: "Só você vê"),
            value: { Text(verbatim: "Pele sensível hoje") }, detail: { Text(verbatim: "Corrigido há 2 dias") }
        )
    }
    .padding()
    .background(Palette.bg)
}
