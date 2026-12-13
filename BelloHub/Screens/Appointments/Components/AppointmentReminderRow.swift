//
//  AppointmentReminderRow.swift
//  BelloHub
//

import SwiftUI

/// The reminder on the line of 3.2 Appointment: nothing before a reminder, "Confirmed" once the client said yes, and
/// while no answer came quiet words (level 1, D125: they inform, nothing is blocked) with "Mark as confirmed" (D62-8),
/// "I sent it" (only the chat was opened) and "Remind again" under it. Opening WhatsApp proves no sending (routine-a
/// item 6): the line says what is known.
struct AppointmentReminderRow: View {
    let reminder: AppointmentReminder
    let formatters: Formatters
    let onConfirmed: () -> Void
    let onMarkSent: () -> Void
    let onRemind: () -> Void
    /// D176: Call, beside "Reminder not sent".
    var onCall: () -> Void = {}
    @Environment(\.locale) private var locale

    var body: some View {
        switch reminder {
        case .notSent:
            EmptyView()
        case .confirmed:
            words(Text("appointment.reminder.confirmed"))
                .accessibilityIdentifier("appointment.reminderConfirmed")
        case .waiting(let state):
            waiting(state)
        case .missed:
            missed
        }
    }

    private func waiting(_ state: MessageDeliveryState) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            words(Text(spoken: waitingLine(state), locale: locale))
            // The client answered on WhatsApp or in person: one tap ends "No answer yet". The links wrap whole
            // (ROW-1).
            FlowLayout(spacing: Spacing.md, lineSpacing: 0, wrapsLongChildren: true) {
                link("appointment.reminder.sheConfirmed", identifier: "appointment.sheConfirmedButton",
                     action: onConfirmed)
                if state.isOpened {
                    link("followUpQueue.action.sent", identifier: "appointment.reminderSentButton", action: onMarkSent)
                }
                link("appointment.reminder.remind", identifier: "appointment.remindAgainButton", action: onRemind)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.reminderWaiting")
    }

    /// "Reminder not sent" with Call beside it (fila-envio, "Quando passa a hora"): a quiet line (level 1), the time to
    /// send has passed. One `LineWithAction`, so Call sits beside the words while both fit whole and no stacked link
    /// leaves its 44 pt under the line (the tall gap under "Ligar").
    private var missed: some View {
        LineWithAction(action: .button(
            Text("sendQueue.oneByOne.call"), identifier: "appointment.reminderMissedCall", perform: onCall
        )) {
            words(Text(LocalizedStringResource("appointment.reminder.missed", defaultValue: "Reminder not sent")))
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.reminderMissed")
    }

    private func words(_ text: Text) -> some View {
        text
            .font(Typography.meta)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// "Chat opened on Saturday, 28 November, 20:05. This does not confirm it was sent. No answer from the client yet."
    private func waitingLine(_ state: MessageDeliveryState) -> String {
        let delivery = FollowUpReasonText(formatters: formatters).delivery(state)
        return "\(delivery) \(LocalizedStringResource("appointment.reminder.noReply").resolved(in: locale))"
    }

    private func link(_ title: LocalizedStringKey, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Text(title) }
            .buttonStyle(.belloLink)
            .accessibilityIdentifier(identifier)
    }
}
