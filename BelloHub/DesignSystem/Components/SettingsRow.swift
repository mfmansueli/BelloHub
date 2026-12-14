//
//  SettingsRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a settings list (More and every Mais › Clientes screen, D126 "settings-list pattern"): an icon tile in
/// its area's color, a title, an optional line under it and, for a row that opens a screen, a chevron. It is the label
/// of a `NavigationLink` or a `Button`; the caller puts the identifier on that. Promoted from Screens/More (it was
/// `SettingsRow`). The list's last row is "+ Add …" (`AddRowLabel`), its intro `ScreenIntro`, its sections
/// `SettingsSection` or a native `Section`, its empty state `EmptyState`, and Edit to reorder the system's
/// `EditButton`.
struct SettingsRow: View {
    let icon: Icon
    /// The area the row's subject belongs to (D158): the color of its tile on every screen.
    let area: IconTile.Area
    let title: Text
    var subtitle: Text?
    /// Its state in plain words under the subtitle (More canvas R11, D273: "On, the day before at 18:00"), in grey.
    var status: Text?
    /// A short status under the subtitle ("2 to see"), in the chip that asks for attention. One chip per row.
    var badge: Text?
    /// A plain count or figure at the row's end, before the chevron ("3" devices): it says how many, it asks nothing.
    var figure: String?
    var showsChevron = false
    /// A row that deletes: a coral tile, a state and not an area.
    var isDestructive = false
    /// Lit by a check that found it missing (D261, D276): an accent outline; the caller decides how long.
    var isLit = false

    /// The shared row (ROW-1). The title and the subtitle grow to every line they need: a long subtitle (the form key)
    /// must never be cut.
    var body: some View {
        ListRowContent(
            title: title, accessories: (figure.map { [.figure($0)] } ?? []) + (showsChevron ? [.chevron] : [])
        ) {
            IconTile(icon: icon, area: area, isDestructive: isDestructive)
        } details: {
            if let subtitle { subtitle }
            if let status { status.foregroundStyle(Palette.ink2) }
        } badges: {
            if let badge { StatusChip(text: badge, style: StatusPalette.pending) }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .litOutline(isLit)
        .accessibilityElement(children: .combine)
    }

}
