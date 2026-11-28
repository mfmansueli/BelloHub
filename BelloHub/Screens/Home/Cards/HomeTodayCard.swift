//
//  HomeTodayCard.swift
//  BelloHub
//

import SwiftUI

/// "Today" on Home (routine-a item 4): what needs her today, each row one tap from its action
/// (`HomePendingRow`). Three lines at most (`HomeBlockIDs.pendingShown`), then "See all (N)", which pushes the full
/// list, as the records and reach-out cards do (D110).
struct HomeTodayCard: View {
    let pending: HomePending
    let formatters: Formatters
    let onBookingRequests: () -> Void
    let onTurnOnNotifications: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("home.today.title")
                .font(Typography.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, Spacing.row)
            ListCard(dividerInset: 72) {
                ForEach(HomeBlockIDs.shown(pending.items, limit: HomeBlockIDs.pendingShown)) { item in
                    row(item).motionRow()
                }
                if HomeBlockIDs.showsSeeAll(count: pending.items.count, limit: HomeBlockIDs.pendingShown) {
                    NavigationLink { HomePendingListView(pending: pending, row: row) } label: {
                        HomeCountRow(
                            icon: .bell, tone: .sage, title: Text("home.seeAll"),
                            count: formatters.number(pending.items.count)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("home.today.seeAll")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.today")
    }

    private func row(_ item: HomePending.Item) -> HomePendingRow {
        HomePendingRow(
            item: item, formatters: formatters, onBookingRequests: onBookingRequests,
            onTurnOnNotifications: onTurnOnNotifications
        )
    }
}
