//
//  EditAppointmentMovedView.swift
//  BelloHub
//

import SwiftUI

/// After Save moved the visit (D338): "Moved." and its new time, then the client's message first and Done (WORK-22: no
/// switch that only revealed a later button, and no "WhatsApp" promise without a number).
struct EditAppointmentMovedView: View {
    let moved: Appointment
    let clientName: String
    let formatters: Formatters

    @State private var agendaSheet: AgendaSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var firstName: String {
        clientName.split(separator: " ").first.map(String.init) ?? clientName
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                SuccessSeal(size: 72).announcesScreen("reschedule.done.title")
                Text("reschedule.done.title")
                    .font(Typography.title).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("reschedule.done")
                Text(verbatim: formatters.dateTime(moved.startsAt))
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
                    .accessibilityIdentifier("reschedule.done.time")
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.xl * 2)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { dock }
        .agendaSheet(item: $agendaSheet)
    }

    private var dock: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                Button { agendaSheet = .message(appointmentID: moved.id) } label: {
                    Text(spoken: LocalizedStringResource(
                        "messageClient.title", defaultValue: "Message \(firstName)"
                    ), locale: locale)
                }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("reschedule.done.messageButton")
                Button { dismiss() } label: { Text("appointment.done") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("reschedule.done.backButton")
            }
        }
    }
}
