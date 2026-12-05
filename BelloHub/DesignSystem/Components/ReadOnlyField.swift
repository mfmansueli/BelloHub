//
//  ReadOnlyField.swift
//  BelloHub
//

import SwiftUI

/// A field that says its value but cannot be changed here (8G, the kind of an answer once the field exists): the shape
/// of `BelloTextField` with no fill and a quiet outline, so it reads as a field and not as a button.
struct ReadOnlyField: View {
    let title: LocalizedStringKey
    let value: Text
    var identifier: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            value
                .font(Typography.body)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.row)
                .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.input, style: .continuous).strokeBorder(Palette.hairline)
                }
                .accessibilityIdentifier(identifier ?? "")
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ReadOnlyField(title: "fieldEditor.kind", value: Text(verbatim: "Uma opção"))
        .padding()
        .background(Palette.bg)
}
