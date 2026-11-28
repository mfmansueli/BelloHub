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
            // The plus takes the title's font, so it grows with the words at every size, like the plus of Services'
            // row did before every list used this label.
            Image(icon: .plus)
                .font(Typography.bodyStrong)
                .accessibilityHidden(true)
            // Wraps between words instead of truncating (ROW-1).
            Text(title).font(Typography.bodyStrong)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(Palette.roseText)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }
}
