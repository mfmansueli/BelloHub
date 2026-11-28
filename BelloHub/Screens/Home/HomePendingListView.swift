//
//  HomePendingListView.swift
//  BelloHub
//

import SwiftUI

/// Every line of "Today", pushed from "See all" on Home's card (D110): the same rows, all of them.
struct HomePendingListView: View {
    let pending: HomePending
    let row: (HomePending.Item) -> HomePendingRow

    var body: some View {
        ScrollView {
            ListCard(dividerInset: 72) {
                ForEach(pending.items) { item in row(item) }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .background(Palette.bg)
        .navigationTitle(Text("home.today.title"))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("home.todayList")
    }
}
