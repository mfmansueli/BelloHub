//
//  SavedFollowUpCards.swift
//  BelloHub
//

import SwiftUI

/// The next steps on the Saved step: send the aftercare with the check-in link (one tap to the chat, she reads it
/// first), and after a reaction she noted, the reaction note, a check visit and "Remind me tomorrow". Bello Hub never
/// judges the reaction: it only offers what she may want to do next.
struct SavedFollowUpCards: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onAgendaSheet: (AgendaSheet) -> Void
    let onRecordSheet: (RecordSheet) -> Void

    @Environment(NotificationService.self) private var notifications: NotificationService?
    @Environment(PermissionService.self) private var permissions: PermissionService?
    @State private var reminded = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            if viewModel.savedWithReaction { reactionCard }
            if let appointmentID = viewModel.visitAppointmentID { aftercareCard(appointmentID) }
        }
        .onAppear { reminded = notifications?.hasCheckInReminder(clientID: viewModel.clientID) ?? false }
    }

    private func aftercareCard(_ appointmentID: UUID) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("treatmentFlow.saved.aftercare.message").font(Typography.body).foregroundStyle(Palette.ink)
            Button {
                onAgendaSheet(.message(appointmentID: appointmentID, suggested: .aftercare))
            } label: { Text("treatmentFlow.saved.aftercare.send") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("treatmentFlow.saved.sendAftercare")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    private var reactionCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("treatmentFlow.saved.reaction.message").font(Typography.body).foregroundStyle(Palette.ink)
                .accessibilityIdentifier("treatmentFlow.saved.reactionNotice")
            Button { onRecordSheet(viewModel.reactionSheet) } label: { Text("alerts.mailbox.checkin.logReaction") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("treatmentFlow.saved.logReaction")
            Button {
                onAgendaSheet(.newAppointment(
                    clientID: viewModel.clientID, startsAt: nil, prefill: viewModel.reactionCheckPrefill
                ))
            } label: { Text("incident.saved.bookCheck") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("treatmentFlow.saved.bookCheck")
            reminder
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
    }

    @ViewBuilder
    private var reminder: some View {
        if reminded {
            Label { Text("treatmentFlow.saved.reaction.reminded") } icon: { Image(systemName: "bell") }
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("treatmentFlow.saved.reminded")
        } else if let notifications, permissions?.status(of: .notifications) == .granted {
            Button {
                reminded = true
                Task { await notifications.remindToCheckIn(clientID: viewModel.clientID) }
                // W49: the label flips in place; VoiceOver hears it.
                viewModel.toasts.announce(TreatmentToast.reminderTomorrow, haptic: true)
            } label: { Text("treatmentFlow.saved.reaction.remind") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("treatmentFlow.saved.remindTomorrow")
        }
    }
}
