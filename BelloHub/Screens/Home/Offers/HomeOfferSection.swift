//
//  HomeOfferSection.swift
//  BelloHub
//

import SwiftUI

/// The one offer of the moment (`HomeOffer`), with its card.
struct HomeOfferSection: View {
    /// What the cards open.
    struct Actions {
        let onSeePlans: () -> Void
        let onHeldRequests: (HeldNewClients) -> Void
        let onOpenBookingPage: () -> Void
    }

    let offer: HomeOffer
    let viewModel: HomeViewModel
    let now: Date
    let actions: Actions
    @Environment(ProfileService.self) private var profile

    var body: some View {
        switch offer {
        case .registration(let card):
            if case .held(let held) = card {
                HomeHeldClientsCard(
                    held: held, term: profile.clientTerm, onSeePlans: actions.onSeePlans,
                    onSeeRequests: { actions.onHeldRequests(held) },
                    onDismiss: { viewModel.dismissRegistrationCard(card, now: now) }
                )
            } else {
                HomeRegistrationCard(
                    card: card, limit: viewModel.registrationLimit, onSeePlans: actions.onSeePlans,
                    onDismiss: { viewModel.dismissRegistrationCard(card, now: now) }
                )
            }
        case .page(let step):
            HomePageOfflineCard(
                step: step, onGoOnline: viewModel.goOnline, onOpenBookingPage: actions.onOpenBookingPage
            )
        case .notifications:
            HomeNotificationsCard(onTurnOn: viewModel.turnOnNotifications)
        }
    }
}
