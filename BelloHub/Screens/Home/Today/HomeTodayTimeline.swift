//
//  HomeTodayTimeline.swift
//  BelloHub
//

import SwiftUI

/// The rest of today on Home (D162): a line with three visits at most, then See all. The count and See all open the day
/// in Calendar (D108).
struct HomeTodayTimeline: View {
    let visits: [AgendaDigest.Visit]
    let formatters: Formatters
    let onOpenDay: () -> Void
    @Environment(\.locale) private var locale

    private var shown: [AgendaDigest.Visit] { HomeBlockIDs.shown(visits, limit: HomeBlockIDs.restShown) }

    /// How many of the other visits of today still wait (the next one is on the hero card).
    private var left: Int { visits.filter { $0.appointment.status.holdsTime }.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                "home.rest.title",
                trailing: .action(Text(LocalizedStringResource(
                    "home.rest.left", defaultValue: "\(left) left"
                ).localized(in: locale)), identifier: "home.rest.left", perform: onOpenDay),
                placement: .inline
            )
            // The count rolls to its new value; the title never changes, so only the count moves.
            .motionNumber(left)
            .padding(.bottom, Spacing.row)
            ForEach(shown) { visit in
                HomeTodayRow(visit: visit, formatters: formatters, isLast: visit.id == shown.last?.id).motionRow()
            }
            if HomeBlockIDs.showsSeeAll(count: visits.count, limit: HomeBlockIDs.restShown) {
                Button(action: onOpenDay) { Text("home.seeAll") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("home.rest.seeAll")
            }
        }
    }
}
