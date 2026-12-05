//
//  HomeToSortSection.swift
//  BelloHub
//

import SwiftUI

/// "To sort out" on Home (D162): one line by category, three at most. See all opens Alerts, or the whole list while it
/// has a line Alerts does not.
struct HomeToSortSection: View {
    let toSort: HomeToSort
    let clientNames: [UUID: String]
    let formatters: Formatters
    let now: Date
    let actions: HomeToSortRow.Actions
    let onSeeAlerts: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(
                "home.toSort.title", trailing: toSort.showsSeeAll ? .control(AnyView(seeAll)) : .none,
                placement: .inline
            )
            .padding(.bottom, Spacing.row)
            ListCard(dividerInset: 72) {
                ForEach(toSort.first) { line in row(line).motionRow() }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.toSort")
    }

    private func row(_ line: HomeToSort.Line) -> HomeToSortRow {
        HomeToSortRow(
            line: line, isAlone: toSort.lines.count == 1, clientNames: clientNames, formatters: formatters, now: now,
            actions: actions
        )
    }

    @ViewBuilder
    private var seeAll: some View {
        if toSort.seeAllIsAlerts {
            Button(action: onSeeAlerts) { Text("home.seeAll") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("home.today.seeAll")
        } else {
            NavigationLink { HomeToSortListView(lines: toSort.lines, row: row) } label: { Text("home.seeAll") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("home.today.seeAll")
        }
    }
}
