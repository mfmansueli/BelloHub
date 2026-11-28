//
//  HomePageOfflineCard.swift
//  BelloHub
//

import SwiftUI

/// The first-day card of Home (HOME-01): her booking page is not online yet, and its one next step opens the booking
/// page settings, where Go online and what is still missing are. Secondary: "New appointment" above it is Home's one
/// primary action (BTN-1).
struct HomePageOfflineCard: View {
    let onPutOnline: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.row) {
                IconTile(icon: .globe, tint: .rose)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("home.pageOffline.title")
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text("home.pageOffline.message")
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Button(action: onPutOnline) { Text("home.pageOffline.action") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("home.pageOffline.button")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.pageOffline")
    }
}

#Preview {
    HomePageOfflineCard(onPutOnline: {})
        .padding()
        .background(Palette.bg)
}
