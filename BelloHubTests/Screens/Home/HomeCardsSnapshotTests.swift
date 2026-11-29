//
//  HomeCardsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Home's cards in every snapshot cell (`ComponentSnapshot`): Today with every kind of line (`HomeCountRow` on
/// `ListRowContent`) and its See all, the booking page offer and the free registrations card, in their states.
@MainActor
@Suite("Home cards snapshots")
struct HomeCardsSnapshotTests {
    @Test("Today fits in every language, theme, text size and width")
    func today() async {
        let pending = HomePending(items: [
            .bookingRequests(count: 3), .waitlist(count: 2), .reminders(count: 12), .unfinishedVisits(count: 1),
            .notifications
        ])
        await ComponentSnapshot("HomeTodayCard")
            .state("every line") { context in
                HomeTodayCard(
                    pending: pending, formatters: context.formatters, onBookingRequests: {},
                    onTurnOnNotifications: {}
                )
            }
            .state("notifications offer") { context in
                HomeTodayCard(
                    pending: HomePending(items: [.notifications]), formatters: context.formatters,
                    onBookingRequests: {}, onTurnOnNotifications: {}
                )
            }
            .sweep()
    }

    @Test("The booking page offer fits in every language, theme, text size and width")
    func pageOffline() async {
        await ComponentSnapshot("HomePageOfflineCard")
            .state("go online") { _ in HomePageOfflineCard(step: .goOnline, onGoOnline: {}, onOpenBookingPage: {}) }
            .state("needs a link") { _ in
                HomePageOfflineCard(step: .needsLink, onGoOnline: {}, onOpenBookingPage: {})
            }
            .state("failed") { _ in HomePageOfflineCard(step: .failed, onGoOnline: {}, onOpenBookingPage: {}) }
            .sweep()
    }

    @Test("The free registrations card fits in every language, theme, text size and width")
    func registration() async {
        await ComponentSnapshot("HomeRegistrationCard")
            .state("3 left") { _ in
                HomeRegistrationCard(card: .fewLeft(remaining: 3), limit: 10, onSeePlans: {}, onDismiss: {})
            }
            .state("used up") { _ in
                HomeRegistrationCard(card: .usedUp, limit: 10, onSeePlans: {}, onDismiss: {})
            }
            .sweep()
    }
}
