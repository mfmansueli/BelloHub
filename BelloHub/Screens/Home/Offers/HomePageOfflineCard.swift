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
        HomeOfferCard(
            icon: step == .failed ? .alert : .globe, area: .agenda, title: Text("home.pageOffline.title"),
            message: Text(message), messageColor: step == .failed ? Palette.coralText : Palette.ink2,
            identifier: "home.pageOffline"
        ) {
            button.buttonStyle(.belloLink)
        }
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
                .buttonLoading(step == .working)
                .disabled(step == .working)
                .accessibilityIdentifier("home.pageOffline.button")
        case .needsLink, .failed:
            Button(action: onOpenBookingPage) { Text("home.pageOffline.open") }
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
