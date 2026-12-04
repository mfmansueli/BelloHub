//
//  VisitsToCloseContent.swift
//  BelloHub
//

import SwiftUI

/// The rows of "Visits to close" (`VisitsToCloseSection`), three before "See all". Closing a visit is what lets its
/// follow-ups, its plan progress and "Records to finish" move, so each row offers the three ways a past visit ends.
struct VisitsToCloseContent: View {
    @State private var viewModel: VisitsToCloseViewModel
    private let visits: [Appointment]
    private let clientNames: [UUID: String]
    private let formatters: Formatters
    private let now: Date
    private let onNoShow: (UUID) -> Void
    private let onCancel: (UUID) -> Void

    @Environment(\.locale) private var locale

    init(
        viewModel: VisitsToCloseViewModel, visits: [Appointment], clientNames: [UUID: String], formatters: Formatters,
        now: Date, onNoShow: @escaping (UUID) -> Void, onCancel: @escaping (UUID) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.visits = visits
        self.clientNames = clientNames
        self.formatters = formatters
        self.now = now
        self.onNoShow = onNoShow
        self.onCancel = onCancel
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "toClose.title")
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissError)
                    .environment(\.isOnMist, false)
                    .accessibilityIdentifier("toClose.error")
            }
            AlertListCard(
                items: visits, limit: AlertListLimit.rows, seeAllIdentifier: "toClose.seeAll", row: row
            )
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("toClose")
    }

    // MARK: - Row

    private func row(_ visit: Appointment) -> some View {
        let id = visit.id.uuidString
        let service = BidiIsolate.wrap(visit.serviceName)
        let day = formatters.recentDate(visit.startsAt, now: now)
        let time = BidiIsolate.wrapLeftToRight(formatters.time(visit.startsAt))
        let isClosing = viewModel.closingIDs.contains(visit.id)
        return AlertRow(
            icon: .clock, area: .agenda, title: Text(verbatim: clientNames[visit.clientID] ?? ""),
            message: Text(spoken: LocalizedStringResource(
                "toClose.card.message", defaultValue: "\(service) · \(day), \(time). Still marked as booked."
            ), locale: locale),
            identifier: "toClose.visit.\(id)"
        ) {
            FittingRow(fillsWidth: true) {
                Button { viewModel.complete(visit.id) } label: { Text("appointment.action.complete") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("toClose.visit.\(id).complete")
                Button { onNoShow(visit.id) } label: { Text("appointment.action.noShow") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("toClose.visit.\(id).noShow")
                // The first step: the cancel sheet the host opens asks before anything changes.
                Button(role: .destructive) { onCancel(visit.id) } label: { Text("appointment.action.cancel") }
                    .buttonStyle(.belloDestructive)
                    .accessibilityIdentifier("toClose.visit.\(id).cancel")
            }
            .disabled(isClosing)
        }
    }
}
