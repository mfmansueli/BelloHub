//
//  HomeWeekRow.swift
//  BelloHub
//

import SwiftUI

/// The week in one row, last on Home: its open slots, and the way into Week at a glance. No card: a line above it, on
/// the mist.
struct HomeWeekRow: View {
    let openSlots: Int
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationLink(value: AgendaRoute.weekGlance) {
            // `ink3`, the chevron's own color, is under 3:1 on the mist.
            ListRowContent(
                title: Text("weekGlance.title"), accessories: [.icon(.forward, Palette.ink2)], leadingIsGlyph: true
            ) {
                Image(icon: .calendar)
                    .iconFont(17)
                    .foregroundStyle(IconTile.Area.agenda.icon)
                    .accessibilityHidden(true)
            } details: {
                Text(LocalizedStringResource(
                    "home.week.openSlots", defaultValue: "\(openSlots) open slots"
                ).localized(in: locale))
            }
            .padding(.vertical, Spacing.row)
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("home.quick.weekGlance")
        .overlay(alignment: .top) { Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true) }
    }
}
