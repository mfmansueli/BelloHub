//
//  AppointmentReminderRow.swift
//  BelloHub
//

import SwiftUI

/// The reminder line of 3.2 Appointment: nothing before a reminder, "Confirmed" once the client said yes, and while
/// no answer came the amber row with "Mark as confirmed" (D62-8), "I sent it" (only the chat was opened) and
/// "Remind again". Opening WhatsApp proves no sending (routine-a item 6): the line says what is known.
struct AppointmentReminderRow: View {
    let reminder: AppointmentReminder
    let formatters: Formatters
    let onConfirmed: () -> Void
    let onMarkSent: () -> Void
    let onRemind: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        switch reminder {
        case .notSent:
            EmptyView()
        case .confirmed:
            Label { Text("appointment.reminder.confirmed") } icon: { Image(icon: .check) }
                .font(Typography.meta)
                .foregroundStyle(Palette.sageText)
                .accessibilityIdentifier("appointment.reminderConfirmed")
        case .waiting(let state):
            waiting(state)
        }
    }

    private func waiting(_ state: MessageDeliveryState) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(spoken: FollowUpReasonText(formatters: formatters).delivery(state), locale: locale)
                    Text("appointment.reminder.noReply")
                }
            } icon: { Image(icon: .clock) }
            .font(Typography.meta)
            .foregroundStyle(Palette.amberText)
            .fixedSize(horizontal: false, vertical: true)
            // The client answered on WhatsApp or in person: one tap ends "No answer yet".
            link("appointment.reminder.sheConfirmed", identifier: "appointment.sheConfirmedButton", action: onConfirmed)
            HStack(spacing: Spacing.row) {
                if state.isOpened {
                    link("followUpQueue.action.sent", identifier: "appointment.reminderSentButton", action: onMarkSent)
                }
                Spacer(minLength: Spacing.sm)
                link("appointment.reminder.remind", identifier: "appointment.remindAgainButton", action: onRemind)
            }
        }
        .padding(Spacing.md)
        .background(Palette.amberBg, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.reminderWaiting")
    }

    private func link(_ title: LocalizedStringKey, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget)
        }
        .accessibilityIdentifier(identifier)
    }
}
