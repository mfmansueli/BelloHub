//
//  HomeToSortListView.swift
//  BelloHub
//

import SwiftUI

/// Every line of "To sort out", pushed from See all on Home (D108): the same rows, all of them.
struct HomeToSortListView: View {
    let lines: [HomeToSort.Line]
    let row: (HomeToSort.Line) -> HomeToSortRow

    var body: some View {
        ScrollView {
            ListCard(dividerInset: 72) {
                ForEach(lines) { line in row(line) }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .background(Palette.bg)
        .navigationTitle(Text("home.toSort.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("home.todayList")
    }
}
