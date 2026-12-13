//
//  HomePageOfflineCard.swift
//  BelloHub
//

import SwiftUI

/// The first-day card of Home (HOME-01, D115, D261): her booking page is not online yet, and the card names the next
/// step. Nothing missing: one tap puts it online here. Only her services' values missing: "Set prices" opens Set
/// prices. Other things missing: it names them and "See what's missing" opens Booking page on its list with the rows
/// lit. Without a link it says so and opens Booking page; after a failed publish it opens Booking page, which says why.
struct HomePageOfflineCard: View {
    let step: HomePageOffer.Step
    let onGoOnline: () -> Void
    let onOpenBookingPage: () -> Void
    var onSetPrices: () -> Void = {}
    var onSeeMissing: () -> Void = {}

    @Environment(\.locale) private var locale

    var body: some View {
        HomeOfferCard(
            icon: step == .failed ? .alert : .globe, area: .agenda, title: Text("home.pageOffline.title"),
            message: message, isAlert: step == .failed, identifier: "home.pageOffline"
        ) {
            button.buttonStyle(.belloLink)
        }
    }

    private var message: Text {
        switch step {
        case .goOnline, .working: Text("home.pageOffline.message")
        case .needsLink: Text("home.pageOffline.needsLink")
        case .setPrices: Text("home.pageOffline.setPrices")
        case .incomplete(let missing): Text(spoken: Self.missingText(missing, locale: locale), locale: locale)
        case .failed: Text("home.pageOffline.failed")
        }
    }

    /// "Still missing: your address and your hours.", the items in her language's list form.
    static func missingText(_ missing: HomePageOffer.Missing, locale: Locale) -> String {
        let names = missing.items
            .map { $0.noun(mode: missing.mode, servicesGap: missing.servicesGap).resolved(in: locale) }
            .formatted(.list(type: .and).locale(locale))
        return LocalizedStringResource("home.pageOffline.missing", defaultValue: "Still missing: \(names).")
            .resolved(in: locale)
    }

    @ViewBuilder
    private var button: some View {
        switch step {
        case .goOnline, .working:
            Button(action: onGoOnline) { Text("home.pageOffline.action") }
                .buttonLoading(step == .working)
                .disabled(step == .working)
                .accessibilityIdentifier("home.pageOffline.button")
        case .setPrices:
            Button(action: onSetPrices) { Text("setPrices.open") }
                .accessibilityIdentifier("home.pageOffline.setPricesButton")
        case .incomplete:
            Button(action: onSeeMissing) { Text("goOnline.seeMissing") }
                .accessibilityIdentifier("home.pageOffline.seeMissingButton")
        case .needsLink, .failed:
            Button(action: onOpenBookingPage) { Text("home.pageOffline.open") }
                .accessibilityIdentifier("home.pageOffline.openButton")
        }
    }
}

#Preview {
    VStack {
        HomePageOfflineCard(step: .goOnline, onGoOnline: {}, onOpenBookingPage: {})
        HomePageOfflineCard(step: .setPrices, onGoOnline: {}, onOpenBookingPage: {})
        HomePageOfflineCard(
            step: .incomplete(HomePageOffer.Missing(items: [.hours, .place], mode: .studio, servicesGap: nil)),
            onGoOnline: {}, onOpenBookingPage: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
