//
//  HomeCardsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Home's parts in every snapshot cell (`ComponentSnapshot`): the next visit at each moment, the round actions, the
/// line of today, "To sort out" with every kind of line, the offers (`HomeHeldClientsCard` with each market's longest
/// sums) and the notice with its count.
@MainActor
@Suite("Home cards snapshots")
struct HomeCardsSnapshotTests {
    @Test("To sort out fits in every language, theme, text size and width")
    func toSort() async {
        let ana = makeClient(name: "Maria Aparecida dos Santos")
        let visit = makeVisit(clientID: ana.id, start: TestClock.date("2026-09-30 13:00"))
        let record = RecordPending.Item(
            kind: .unwritten, clientID: ana.id, appointmentID: visit.id, recordID: nil, serviceID: nil,
            serviceName: "Glow Facial", date: TestClock.now
        )
        let counts: [HomeToSort.Line] = [
            .requests(count: 3), .waitlist(count: 2), .visitsToClose(count: 2), .records(count: 4),
            .unfinishedVisits(count: 1), .reminders(count: 12), .answers(count: 2, clientID: nil),
            .followUps(count: 5), .birthdays(count: 1)
        ]
        await ComponentSnapshot("HomeToSortSection")
            .state("one of each") { context in
                Self.toSortSection([.record(record), .answers(count: 2, clientID: ana.id), .reminders(count: 2)], ana,
                                   context)
            }
            .state("every count") { context in
                VStack(spacing: 0) {
                    ForEach(counts) { line in Self.toSortRow(line, ana, context) }
                }
            }
            .state("a visit to close, open") { context in
                HomeVisitToCloseContent(
                    viewModel: VisitsToCloseViewModel(
                        appointments: AppointmentService(vault: VaultService(repository: nil))
                    ),
                    visit: visit, clientName: ana.name, startsOpen: true, formatters: context.formatters,
                    now: TestClock.now, onNoShow: { _ in }, onCancel: { _ in }
                )
            }
            .sweep()
    }

    @Test("The line of today fits in every language, theme, text size and width")
    func today() async {
        await ComponentSnapshot("HomeTodayTimeline")
            .state("three of five, one not confirmed") { context in
                HomeTodayTimeline(visits: Self.restOfToday, formatters: context.formatters, onOpenDay: {})
            }
            .sweep()
    }

    @Test("The round actions and the week fit in every language, theme, text size and width")
    func actions() async {
        await ComponentSnapshot("HomeActionRow")
            .state("four, before the visit") { _ in
                HomeActionRow(moment: HomeMoment(hasVisit: true, isToday: true, canTellLate: true)) { _ in }
            }
            .state("clear day") { _ in HomeActionRow(moment: HomeMoment()) { _ in } }
            .state("the week") { _ in HomeWeekRow(openSlots: 12) }
            .sweep()
    }

    @Test("The notifications offer fits in every language, theme, text size and width")
    func notifications() async {
        await ComponentSnapshot("HomeNotificationsCard")
            .state("offer") { _ in HomeNotificationsCard(onTurnOn: {}) }
            .sweep()
    }

    @Test("Two notices fit on one line with their count, in every language, theme, text size and width")
    func notices() async {
        await ComponentSnapshot("HomeNoticeLine")
            .state("two") { _ in
                NoticeStack(
                    notices: [HomeNotice.sync(.offline), .hoursFailed], identifier: "snapshot", showsCountAtEnd: true
                ) { _ in
                    SyncNoticeLine(notice: .offline) {}
                }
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
            .state("set prices") { _ in HomePageOfflineCard(step: .setPrices, onGoOnline: {}, onOpenBookingPage: {}) }
            .state("two missing") { _ in
                HomePageOfflineCard(
                    step: .incomplete(HomePageOffer.Missing(items: [.place, .hours], mode: .studio, servicesGap: nil)),
                    onGoOnline: {}, onOpenBookingPage: {}
                )
            }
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
            .state("today") { context in
                Self.nextVisitCard(minutesFromNow: 80, context)
            }
            .state("tomorrow") { context in
                Self.nextVisitCard(minutesFromNow: 24 * 60, context)
            }
            .state("another day") { context in
                Self.nextVisitCard(minutesFromNow: 3 * 24 * 60, context)
            }
            .state("not confirmed, at home, under way") { context in
                Self.nextVisitCard(minutesFromNow: -10, context, status: .booked, isHomeVisit: true)
            }
            .state("with the note for the visit (CV-NT12)") { context in
                Self.nextVisitCard(minutesFromNow: 40, context, summary: BeforeVisitSummary(
                    important: ImportantToKnow(allergies: ["Fragrance"], sensitivities: [], note: nil)
                ), note: "Ask how the skin took the peel last time and whether the redness came back")
            }
            .state("ten minutes before, with what to read") { context in
                Self.nextVisitCard(minutesFromNow: 10, context, summary: BeforeVisitSummary(
                    important: ImportantToKnow(
                        allergies: ["Fragrance", "Latex"], sensitivities: ["Acids over 20%"], note: nil
                    ),
                    last: [.written(Self.lastVisit)]
                ))
            }
            .sweep()
    }

    // MARK: - Helpers

    /// A visit of Ana Costa, so many minutes from now.
    /// Five visits of today, the second not confirmed and the first a first visit.
    static var restOfToday: [AgendaDigest.Visit] {
        (0..<5).map { index in
            let client = makeClient(name: "Maria Aparecida dos Santos \(index)")
            let start = TestClock.now.addingTimeInterval(TimeInterval((index + 1) * 3_600))
            let visit = Appointment(
                clientID: client.id, serviceName: "Brazilian Glow Facial", startsAt: start,
                endsAt: start.addingTimeInterval(5_400), status: index == 1 ? .booked : .confirmed,
                createdAt: TestClock.now
            )
            return AgendaDigest.Visit(appointment: visit, client: client, isFirst: index == 0)
        }
    }

    static func toSortSection(_ lines: [HomeToSort.Line], _ client: Client, _ context: SnapshotContext) -> some View {
        HomeToSortSection(
            toSort: HomeToSort(lines: lines), clientNames: [client.id: client.name], formatters: context.formatters,
            now: TestClock.now, actions: toSortActions, onSeeAlerts: {}
        )
    }

    static func toSortRow(_ line: HomeToSort.Line, _ client: Client, _ context: SnapshotContext) -> some View {
        HomeToSortRow(
            line: line, isAlone: false, clientNames: [client.id: client.name], formatters: context.formatters,
            now: TestClock.now, actions: toSortActions
        )
    }

    static var toSortActions: HomeToSortRow.Actions {
        HomeToSortRow.Actions(
            onRequests: {}, onVisitsToClose: {}, onRecord: { _ in }, onRecords: {}, onAnswers: {}, onNoShow: { _ in },
            onCancel: { _ in }
        )
    }

    /// A finished visit with one line about how the client felt.
    static var lastVisit: VisitSummary {
        var record = makeRecord(clientID: UUID(), createdAt: TestClock.days(-20))
        record.reaction = "Mild stinging on the cheeks"
        return VisitSummary(
            record: record, visitDate: .resolve(record, appointmentStart: nil), photos: [], incidents: [],
            state: .locked, summary: nil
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

// MARK: - The next visit card

extension HomeCardsSnapshotTests {
    static func nextVisitCard(
        minutesFromNow: Int, _ context: SnapshotContext, status: AppointmentStatus = .confirmed,
        isHomeVisit: Bool = false, summary: BeforeVisitSummary? = nil, note: String? = nil
    ) -> some View {
        let client = makeClient(name: "Ana Costa")
        let start = TestClock.now.addingTimeInterval(TimeInterval(minutesFromNow * 60))
        var visit = Appointment(
            clientID: client.id, serviceName: "Glow Facial", startsAt: start, endsAt: start.addingTimeInterval(3_600),
            status: status, createdAt: TestClock.now
        )
        if isHomeVisit { visit.atClientHome = true }
        visit.privateNote = note
        let digest = AgendaDigest.make(
            AgendaDigest.Input(
                appointments: [visit], clients: [client], services: [], blocks: [], availability: makeAvailability(),
                prefs: .standard, now: TestClock.now
            ),
            days: CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)
        )
        return HomeNextVisitCard(
            moment: HomeMoment(digest), visit: AgendaDigest.Visit(appointment: visit, client: client),
            formatters: context.formatters, now: TestClock.now, summary: summary
        )
    }
}
