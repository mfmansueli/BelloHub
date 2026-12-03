//
//  SettingsRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a settings list (More and every Mais › Clientes screen, D126 "settings-list pattern"): a tinted icon
/// tile, a title, an optional line under it and, for a row that opens a screen, a chevron. It is the label of a
/// `NavigationLink` or a `Button`; the caller puts the identifier on that. Promoted from Screens/More (it was
/// `SettingsRow`). The list's last row is "+ Add …" (`AddRowLabel`), its intro `ScreenIntro`, its sections
/// `SettingsSection` or a native `Section`, its empty state `EmptyState`, and Edit to reorder the system's
/// `EditButton`.
struct SettingsRow: View {
    let icon: Icon
    var tint = IconTile.Tint.rose
    let title: Text
    var subtitle: Text?
    /// A short status under the subtitle ("2 to see"), in the chip that asks for attention.
    var badge: Text?
    var showsChevron = false

    /// The shared row (ROW-1). The title and the subtitle grow to every line they need: a long subtitle (the form key)
    /// must never be cut.
    var body: some View {
        ListRowContent(title: title, accessories: showsChevron ? [.chevron] : []) {
            IconTile(icon: icon, tint: tint)
        } details: {
            if let subtitle { subtitle }
        } badges: {
            if let badge { StatusChip(text: badge, style: StatusPalette.pending) }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
