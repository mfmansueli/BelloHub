//
//  MoreRow.swift
//  BelloHub
//

import SwiftUI

/// One row of a More section: a tinted icon tile, a title, an optional line under it and, for a row that opens a
/// screen, a chevron. It is the label of a `NavigationLink` or a `Button`; the caller puts the identifier on that.
struct MoreRow: View {
    let icon: Icon
    var tint = IconTile.Tint.rose
    let title: Text
    var subtitle: Text?
    var showsChevron = false

    /// The shared row (ROW-1). The title and the subtitle grow to every line they need: a long subtitle (the form key)
    /// must never be cut.
    var body: some View {
        ListRowContent(title: title, accessories: showsChevron ? [.chevron] : []) {
            IconTile(icon: icon, tint: tint)
        } details: {
            if let subtitle { subtitle }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
