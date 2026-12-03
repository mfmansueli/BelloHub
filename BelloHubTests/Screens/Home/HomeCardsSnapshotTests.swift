//
//  HomeCardsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Home's cards in every snapshot cell (`ComponentSnapshot`): Today with every kind of line (`HomeCountRow` on
/// `ListRowContent`) and its See all, the booking page offer, the free registrations card and the new clients waiting
/// card (`HomeHeldClientsCard`, with each market's longest sums), and the next visit (`HomeNextVisitCard`, its two
/// actions stacked, HOME-3), in their states.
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

    @Test("The new clients waiting card fits in every language, theme, text size and width, with 1, 2 and 5 clients")
    func heldClients() async {
        await ComponentSnapshot("HomeHeldClientsCard")
            .state("1 client, one visit") { context in
                HomeHeldClientsCard(
                    held: Self.held(count: 1, value: Self.market(context).visit, context), onSeePlans: {},
                    onSeeRequests: {}, onDismiss: {}
                )
            }
            .state("2 clients, a large sum") { context in
                HomeHeldClientsCard(
                    held: Self.held(count: 2, value: Self.market(context).large, context), onSeePlans: {},
                    onSeeRequests: {}, onDismiss: {}
                )
            }
            .state("5 clients, no price") { context in
                HomeHeldClientsCard(
                    held: Self.held(count: 5, value: nil, context), onSeePlans: {}, onSeeRequests: {}, onDismiss: {}
                )
            }
            // A Latin symbol in every language: Arabic once drew "$R" (w5-waiting review).
            .state("2 patients, Brazilian reais") { _ in
                HomeHeldClientsCard(
                    held: HeldNewClients(requestIDs: ["a", "b"], count: 2, value: 12_480, currencyCode: "BRL"),
                    term: .patient, onSeePlans: {}, onSeeRequests: {}, onDismiss: {}
                )
            }
            .state("1 student, one request") { context in
                HomeHeldClientsCard(
                    held: Self.held(count: 1, value: Self.market(context).visit, context), term: .student,
                    onSeePlans: {}, onSeeRequests: {}, onDismiss: {}
                )
            }
            .sweep()
    }

    @Test("The next visit card fits in every language, theme, text size and width, today and on another day")
    func nextVisit() async {
        await ComponentSnapshot("HomeNextVisitCard")
            .state("today, running late") { context in
                Self.nextVisitCard(daysFromNow: 0, context)
            }
            .state("another day") { context in
                Self.nextVisitCard(daysFromNow: 3, context)
            }
            .state("with what to read before it") { context in
                Self.nextVisitCard(daysFromNow: 0, context, summary: BeforeVisitSummary(
                    important: ImportantToKnow(
                        allergies: ["Fragrance", "Latex"], sensitivities: ["Acids over 20%"], note: nil
                    ),
                    last: [.written(Self.lastVisit)]
                ))
            }
            .sweep()
    }

    // MARK: - Helpers

    /// A booked visit of Ana Costa, today at a later hour or `daysFromNow` days ahead (no Running late then).
    static func nextVisitCard(
        daysFromNow: Int, _ context: SnapshotContext, summary: BeforeVisitSummary? = nil
    ) -> some View {
        let client = makeClient(name: "Ana Costa")
        let start = TestClock.now.addingTimeInterval(TimeInterval(daysFromNow * 86_400 + 2 * 3_600))
        let visit = Appointment(
            clientID: client.id, serviceName: "Glow Facial", startsAt: start, endsAt: start.addingTimeInterval(3_600),
            status: .confirmed, createdAt: TestClock.now
        )
        let digest = AgendaDigest.make(
            AgendaDigest.Input(
                appointments: [visit], clients: [client], services: [], blocks: [], availability: makeAvailability(),
                prefs: .standard, now: TestClock.now
            ),
            days: CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
        )
        return HomeNextVisitCard(
            digest: digest, visit: AgendaDigest.Visit(appointment: visit, client: client),
            formatters: context.formatters, onRunningLate: {},
            showsRunningLate: daysFromNow == 0, summary: summary
        )
    }

    /// A finished visit with one line about how the client felt.
    static var lastVisit: VisitSummary {
        var record = makeRecord(clientID: UUID(), createdAt: TestClock.days(-20))
        record.reaction = "Mild stinging on the cheeks"
        return VisitSummary(
            record: record, visitDate: .resolve(record, appointmentStart: nil), photos: [], incidents: [], state: .finalized,
            summary: nil
        )
    }

    static func held(count: Int, value: Decimal?, _ context: SnapshotContext) -> HeldNewClients {
        HeldNewClients(
            requestIDs: (0..<count).map { "req-\($0)" }, count: count, value: value,
            currencyCode: market(context).currencyCode
        )
    }

    /// A market's currency, one visit's price and a large sum of waiting visits (the longest amounts to draw).
    struct Market {
        let currencyCode: String
        let visit: Decimal
        let large: Decimal

        init(_ currencyCode: String, _ visit: Decimal, _ large: Decimal) {
            self.currencyCode = currencyCode
            self.visit = visit
            self.large = large
        }
    }

    static func market(_ context: SnapshotContext) -> Market {
        switch context.localization {
        case .ptBR: Market("BRL", 120, 12_480)
        case .esMX: Market("MXN", 650, 24_950.5)
        case .en, .es419: Market("USD", 85, 4_280)
        case .enGB: Market("GBP", 70, 3_640)
        case .tr: Market("TRY", 1_250, 34_999.99)
        case .id: Market("IDR", 350_000, 12_480_000)
        case .hi: Market("INR", 1_800, 94_500)
        case .ar: Market("SAR", 250, 12_480)
        case .ptPT, .es, .it, .fr, .de: Market("EUR", 65, 3_480.5)
        }
    }
}
