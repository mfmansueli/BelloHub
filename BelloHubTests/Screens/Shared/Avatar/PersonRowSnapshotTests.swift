//
//  PersonRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows of the lists of people (D160) in every snapshot cell (`ComponentSnapshot`): every localization (German,
/// Hindi and Arabic are the hard ones), theme, text size and width.
@MainActor
@Suite("Person rows snapshots")
struct PersonRowSnapshotTests {
    private let longName = "Maria Aparecida dos Santos Oliveira"

    private func makeEntry(
        _ name: String, _ summary: ClientRowSummary, isNew: Bool = false, news: Set<ClientNewsItem.Kind> = []
    ) -> ClientListEntry {
        let client = makeListedClient(name: name)
        return ClientListEntry(
            client: client,
            habits: HabitsCalculator.habits(
                for: client.id, appointments: [], now: TestClock.now, calendar: TestClock.calendar()
            ),
            summary: summary, isDueToReturn: false, isNew: isNew, news: news
        )
    }

    private func clientRow(
        _ entry: ClientListEntry, badge: ClientRowBadge = .none, in context: SnapshotContext
    ) -> some View {
        ClientRow(entry: entry, badge: badge, formatters: context.formatters, now: TestClock.now)
            .padding(.horizontal, Spacing.md)
    }

    @Test("A client row fits: first visit as text, a booking, a last visit with its chips")
    func clientRows() async {
        let day = TestClock.days(3)
        await ComponentSnapshot("ClientRow")
            .state("first visit") { context in
                clientRow(makeEntry(longName, .noVisitsYet, isNew: true), in: context)
            }
            .state("booked") { context in
                clientRow(
                    makeEntry("Ana Costa", .booked(service: "Brazilian Glow Facial", date: day), isNew: true),
                    badge: .tag("Sensitive skin"), in: context
                )
            }
            .state("needs her") { context in
                clientRow(
                    makeEntry(
                        longName, .lastVisit(service: "Glow Facial", date: TestClock.days(-20)), news: [.formAnswer]
                    ),
                    badge: .cancelsOften, in: context
                )
            }
            .sweep()
    }

    @Test("The other lists of people fit: waitlist, import and a card with its dividers")
    func otherRows() async {
        await ComponentSnapshot("PersonRows")
            .state("waitlist with an action") { context in
                WaitlistPersonRow(
                    entry: makeWaitlistRequest(id: "wl-1"), formatters: context.formatters, canOffer: true,
                    cancelsOften: true, isOffering: false, result: nil, onOffer: {}, onRemove: {}
                )
            }
            .state("import, chosen") { _ in
                ImportEntryRow(
                    entry: ImportEntry(
                        id: "row-1", displayName: longName, rowNumber: 1, outcome: .ready(makeListedClient())
                    ),
                    phoneText: "+55 11 98765-4321", isSelected: true, isAlreadyInList: true, action: {}
                )
                .padding(.horizontal, Spacing.md)
            }
            .state("a card of people") { context in
                ListCard(dividerInset: PersonRowMetrics.dividerInset) {
                    ForEach([longName, "Ana Costa"], id: \.self) { name in
                        PersonRow(name: name, person: .unknown(id: name), accessories: [.chevron]) {
                            Text(verbatim: context.string("clients.badge.new"))
                        } badges: {
                            StatusChip(label: "clients.badge.newHealthForm", style: StatusPalette.pending)
                        }
                        .padding(.horizontal, Spacing.md)
                    }
                }
            }
            .sweep()
    }
}
