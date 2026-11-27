//
//  AddRowLabel.swift
//  BelloHub
//

import SwiftUI

/// The label of the "+ New …" row that ends a list: a plus, a rose title, a full-height tap area. The caller wraps
/// it in a `Button` and gives that the identifier. Every list's add row uses it (Services, Add-ons, Products, Tags,
/// Credentials, Record fields, Quick replies, Availability, the calendar), so they look and grow alike.
struct AddRowLabel: View {
    let title: LocalizedStringKey

    var body: some View {
        HStack(spacing: Spacing.row) {
            // The plus takes the title's font, so it grows with the words at every size: an icon that stops at AX3
            // (`iconFont`) makes the audit read the row as "partially" following Dynamic Type (F2-11).
            Image(icon: .plus)
                .font(Typography.bodyStrong)
                .accessibilityHidden(true)
            Text(title).font(Typography.bodyStrong)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.roseText)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}
