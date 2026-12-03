//
//  ImportSourceRow.swift
//  BelloHub
//

import SwiftUI

/// One way to bring clients in: an icon tile, a title and a line under it, the whole row one button. Only sources
/// that work have a row (D83: "Other booking apps, Coming soon" was removed before App Review).
struct ImportSourceRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { content }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier(identifier)
    }

    private var content: some View {
        // The shared row (ROW-1).
        ListRowContent(title: Text(title), accessories: [.chevron]) {
            IconTile(icon: icon, area: area)
        } details: {
            Text(subtitle)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
