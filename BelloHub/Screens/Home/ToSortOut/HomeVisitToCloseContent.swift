//
//  HomeVisitToCloseContent.swift
//  BelloHub
//

import SwiftUI

/// The line of one past visit still marked as booked: a tap opens it in place with the three ways a visit ends, the
/// same as its card in Alerts (`VisitsToCloseContent`).
struct HomeVisitToCloseContent: View {
    @State private var viewModel: VisitsToCloseViewModel
    /// What she chose; until then it is open when it is the only line.
    @State private var choice: Bool?
    private let visit: Appointment
    private let clientName: String
    private let startsOpen: Bool
    private let formatters: Formatters
    private let now: Date
    private let onNoShow: (UUID) -> Void
    private let onCancel: (UUID) -> Void

    @Environment(\.locale) private var locale

    init(
        viewModel: VisitsToCloseViewModel, visit: Appointment, clientName: String, startsOpen: Bool,
        formatters: Formatters, now: Date, onNoShow: @escaping (UUID) -> Void, onCancel: @escaping (UUID) -> Void
    ) {
        _viewModel = State(initialValue: viewModel)
        self.visit = visit
        self.clientName = clientName
        self.startsOpen = startsOpen
        self.formatters = formatters
        self.now = now
        self.onNoShow = onNoShow
        self.onCancel = onCancel
    }

    private var isOpen: Bool { choice ?? startsOpen }
    private var identifier: String { "toClose.visit.\(visit.id.uuidString)" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { choice = !isOpen } label: {
                ListRowContent(title: title, accessories: [.icon(.chevronDown, Palette.ink2)]) {
                    IconTile(icon: .calendarCheck, area: .agenda)
                } details: {
                    details
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .frame(minHeight: 64)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier(identifier)
            if isOpen {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if let message = viewModel.errorMessage {
                        ErrorNotice(
                            message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissError
                        )
                        .accessibilityIdentifier("toClose.error")
                    }
                    buttons
                }
                .padding(.horizontal, Spacing.md)
                .padding(.bottom, Spacing.md)
                .transition(.opacity)
            }
        }
        .motionSettle(isOpen)
    }

    // MARK: - Parts

    private var title: Text {
        isOpen ? Text(verbatim: clientName) : Text("home.toSort.visitToClose")
    }

    private var details: Text {
        let day = formatters.recentDate(visit.startsAt, now: now)
        guard isOpen else { return Text(spoken: "\(clientName) · \(day)", locale: locale) }
        let service = BidiIsolate.wrap(visit.serviceName)
        let time = BidiIsolate.wrapLeftToRight(formatters.time(visit.startsAt))
        return Text(spoken: LocalizedStringResource(
            "toClose.card.message", defaultValue: "\(service) · \(day), \(time). Still marked as booked."
        ), locale: locale)
    }

    private var buttons: some View {
        FittingRow(fillsWidth: true) {
            Button { viewModel.complete(visit.id) } label: { Text("appointment.action.complete") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("\(identifier).complete")
            Button { onNoShow(visit.id) } label: { Text("appointment.action.noShow") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("\(identifier).noShow")
            // The first step: the cancel sheet the host opens asks before anything changes.
            Button(role: .destructive) { onCancel(visit.id) } label: { Text("appointment.action.cancel") }
                .buttonStyle(.belloDestructive)
                .accessibilityIdentifier("\(identifier).cancel")
        }
        .disabled(viewModel.closingIDs.contains(visit.id))
    }
}
