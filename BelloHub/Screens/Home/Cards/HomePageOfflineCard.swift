//
//  HomePageOfflineCard.swift
//  BelloHub
//

import SwiftUI

/// The first-day card of Home (HOME-01, D115): her booking page is not online yet. With her link saved, one tap puts it
/// online here; without one, the card says the link is missing and opens Booking page; after a failed publish it opens
/// Booking page, which says why. Secondary: "New appointment" above it is Home's one primary action (BTN-1).
struct HomePageOfflineCard: View {
    let step: HomePageOffer.Step
    let onGoOnline: () -> Void
    let onOpenBookingPage: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(alignment: .top, spacing: Spacing.row) {
                IconTile(icon: .globe, tint: .rose)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("home.pageOffline.title")
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .font(Typography.meta).foregroundStyle(step == .failed ? Palette.coralText : Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("home.pageOffline.message")
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            button
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.pageOffline")
    }

    private var message: LocalizedStringKey {
        switch step {
        case .goOnline, .working: "home.pageOffline.message"
        case .needsLink: "home.pageOffline.needsLink"
        case .failed: "home.pageOffline.failed"
        }
    }

    @ViewBuilder
    private var button: some View {
        switch step {
        case .goOnline, .working:
            Button(action: onGoOnline) { Text("home.pageOffline.action") }
                .buttonStyle(.belloSecondary)
                .buttonLoading(step == .working)
                .disabled(step == .working)
                .accessibilityIdentifier("home.pageOffline.button")
        case .needsLink, .failed:
            Button(action: onOpenBookingPage) { Text("home.pageOffline.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("home.pageOffline.openButton")
        }
    }
}

#Preview {
    VStack {
        HomePageOfflineCard(step: .goOnline, onGoOnline: {}, onOpenBookingPage: {})
        HomePageOfflineCard(step: .needsLink, onGoOnline: {}, onOpenBookingPage: {})
    }
    .padding()
    .background(Palette.bg)
}
