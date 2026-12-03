//
//  VisitsToCloseContent.swift
//  BelloHub
//

import SwiftUI

/// The cards of "Visits to close" (`VisitsToCloseSection`). Closing a visit is what lets its follow-ups, its plan
/// progress and "Records to complete" move, so each card offers the three ways a past visit ends.
struct VisitsToCloseContent: View {
    @State private var viewModel: VisitsToCloseViewModel
    private let visits: [Appointment]
    private let clientNames: [UUID: String]
    private let formatters: Formatters
    private let now: Date
    private let limit: Int?
    private let onNoShow: (UUID) -> Void
    private let onCancel: (UUID) -> Void
    private let onSeeAll: (() -> Void)?

    @Environment(\.locale) private var locale

    init(
        viewModel: VisitsToCloseViewModel, visits: [Appointment], clientNames: [UUID: String], formatters: Formatters,
        now: Date, limit: Int?, onNoShow: @escaping (UUID) -> Void, onCancel: @escaping (UUID) -> Void,
        onSeeAll: (() -> Void)?
    ) {
        _viewModel = State(initialValue: viewModel)
        self.visits = visits
        self.clientNames = clientNames
        self.formatters = formatters
        self.now = now
        self.limit = limit
        self.onNoShow = onNoShow
        self.onCancel = onCancel
        self.onSeeAll = onSeeAll
    }

    private var shown: [Appointment] { limit.map { Array(visits.prefix($0)) } ?? visits }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: "toClose.title")
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissError)
                    .accessibilityIdentifier("toClose.error")
            }
            ForEach(shown) { visit in card(visit).motionRow() }
            if let onSeeAll, shown.count < visits.count {
                Button(action: onSeeAll) { Text("home.records.seeAll") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("toClose.seeAll")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("toClose")
    }

    // MARK: - Card

    private func card(_ visit: Appointment) -> some View {
        let id = visit.id.uuidString
        let service = BidiIsolate.wrap(visit.serviceName)
        let day = formatters.recentDate(visit.startsAt, now: now)
        let time = BidiIsolate.wrapLeftToRight(formatters.time(visit.startsAt))
        let isClosing = viewModel.closingIDs.contains(visit.id)
        return AlertCard(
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
