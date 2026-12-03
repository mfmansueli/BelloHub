//
//  HomeToSortRow.swift
//  BelloHub
//

import SwiftUI

/// One line of "To sort out" (D162), the same on Home and on the list See all pushes. A line of one thing opens it; a
/// line of several opens where they are.
struct HomeToSortRow: View {
    /// What the lines that are not links do.
    struct Actions {
        let onRequests: () -> Void
        let onVisitsToClose: () -> Void
        let onRecord: (RecordPending.Item) -> Void
        let onRecords: () -> Void
        let onAnswers: () -> Void
        let onNoShow: (UUID) -> Void
        let onCancel: (UUID) -> Void
    }

    let line: HomeToSort.Line
    /// The only line: one visit to close shows its buttons at once.
    let isAlone: Bool
    let clientNames: [UUID: String]
    let formatters: Formatters
    let now: Date
    let actions: Actions
    @Environment(\.locale) private var locale

    var body: some View {
        switch line {
        case .requests(let count):
            button("home.today.requests", action: actions.onRequests) {
                HomeCountRow(
                    icon: .calendar, area: .agenda, title: Text("home.today.requests"), count: formatters.number(count)
                )
            }
        case .waitlist(let count):
            link("home.today.waitlist", to: .waitlist) {
                HomeCountRow(
                    icon: .clock, area: .agenda, title: Text("home.today.waitlist"), count: formatters.number(count)
                )
            }
        case .visitToClose(let visit):
            HomeVisitToCloseRow(
                visit: visit, clientName: clientNames[visit.clientID] ?? "", startsOpen: isAlone,
                formatters: formatters, now: now, onNoShow: actions.onNoShow, onCancel: actions.onCancel
            )
        case .visitsToClose(let count):
            button("home.toSort.visitsToClose", action: actions.onVisitsToClose) {
                HomeCountRow(
                    icon: .calendarCheck, area: .agenda, title: Text("toClose.title"), count: formatters.number(count)
                )
            }
        case .record(let item):
            button("home.records.\(item.id)", action: { actions.onRecord(item) }, label: {
                HomeCountRow(
                    icon: .register, area: .clients, title: Text("home.toSort.record"),
                    subtitle: Text(spoken: subtitle(item), locale: locale)
                )
            })
            .accessibilityHint(Text(item.kind == .draft ? "home.records.continue.hint" : "home.records.register.hint"))
        case .records(let count):
            button("home.toSort.records", action: actions.onRecords) {
                HomeCountRow(
                    icon: .register, area: .clients, title: Text("home.toSort.records"), count: formatters.number(count)
                )
            }
        case .unfinishedVisits(let count):
            link("home.today.unfinished", to: .followUps(.visits)) {
                HomeCountRow(
                    icon: .register, area: .clients, title: Text("home.today.unfinished"),
                    count: formatters.number(count)
                )
            }
        case .reminders(let count):
            link("home.today.reminders", to: .followUps(.reminders)) {
                HomeCountRow(
                    icon: .chat, area: .messages, title: Text("home.today.reminders"), count: formatters.number(count)
                )
            }
        case .answers(let count, let clientID):
            answers(count: count, clientID: clientID)
        case .followUps(let count):
            link("home.reachOut.open", to: .followUps(.all)) {
                HomeCountRow(
                    icon: .repeatArrows, area: .messages, title: Text("home.reachOut.title"),
                    count: formatters.number(count)
                )
            }
        case .birthdays(let count):
            link("home.reachOut.birthdays", to: .followUps(.birthdays)) {
                HomeCountRow(
                    icon: .gift, area: .messages, title: Text("followUpQueue.filter.birthdays"),
                    count: formatters.number(count)
                )
            }
        }
    }

    // MARK: - Parts

    @ViewBuilder
    private func answers(count: Int, clientID: UUID?) -> some View {
        let row = HomeCountRow(
            icon: .document, area: .forms, title: Text("home.toSort.answers"),
            subtitle: clientID.flatMap { clientNames[$0] }.map { Text(verbatim: $0) }, count: formatters.number(count)
        )
        if let clientID {
            link("home.toSort.answers", to: .clientRecord(clientID: clientID)) { row }
        } else {
            button("home.toSort.answers", action: actions.onAnswers) { row }
        }
    }

    private func button(
        _ identifier: String, action: @escaping () -> Void, @ViewBuilder label: () -> some View
    ) -> some View {
        Button(action: action, label: label)
            .buttonStyle(.belloRow)
            .accessibilityIdentifier(identifier)
    }

    private func link(_ identifier: String, to route: AgendaRoute, @ViewBuilder label: () -> some View) -> some View {
        NavigationLink(value: route, label: label)
            .buttonStyle(.belloRow)
            .accessibilityIdentifier(identifier)
    }

    /// "Julia Santos · Glow facial".
    private func subtitle(_ item: RecordPending.Item) -> String {
        [clientNames[item.clientID] ?? "", item.serviceName].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}
