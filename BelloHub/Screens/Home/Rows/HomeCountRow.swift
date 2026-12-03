//
//  HomeCountRow.swift
//  BelloHub
//

import SwiftUI

/// A line of Home's "To sort out" (D162), and the requests row of "To contact": an icon tile, a title, an optional line
/// under it, a count and a chevron. The label of a `Button` or `NavigationLink`; VoiceOver reads it as one element
/// ("Reminders ready to send, 3"). The count stands apart from the sentence so no plural has to be built.
struct HomeCountRow: View {
    let icon: Icon
    let area: IconTile.Area
    let title: Text
    var subtitle: Text?
    var count: String?

    /// The shared row (ROW-1): the count and the chevron at the end. The chevron no longer sets
    /// `flipsForRightToLeftLayoutDirection`: `chevron.forward` already points the reading way, and flipping it again
    /// pointed it backwards in Arabic.
    var body: some View {
        ListRowContent(title: title, accessories: (count.map { [.count($0)] } ?? []) + [.chevron]) {
            IconTile(icon: icon, area: area)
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

#Preview {
    ListCard(dividerInset: 72) {
        HomeCountRow(icon: .chat, area: .messages, title: Text(verbatim: "Reminders ready to send"), count: "3")
        HomeCountRow(icon: .calendar, area: .agenda, title: Text(verbatim: "Week at a glance"),
                     subtitle: Text(verbatim: "open slots"), count: "12")
    }
    .padding()
}
