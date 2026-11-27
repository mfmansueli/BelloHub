//
//  MoveRefusedNotice.swift
//  BelloHub
//

import SwiftUI

/// On a link visit whose move the booking site refused: which time was refused and why, that the visit stays at the
/// server's time, and what she can do (choose another time, message the client, keep this time).
/// CALENDAR-APPOINTMENTS-07.
struct MoveRefusedNotice: View {
    let refusal: LinkMoveRefusal
    let currentStart: Date
    let formatters: Formatters
    let onChooseTime: () -> Void
    let onMessage: () -> Void
    let onKeep: () -> Void

    @Environment(\.locale) private var locale

    private var message: LocalizedStringResource {
        let attempted = when(refusal.attemptedStart)
        let current = when(currentStart)
        switch refusal.reason {
        case .timeTaken:
            return LocalizedStringResource(
                "appointment.moveRefused.timeTaken",
                defaultValue: """
                \(attempted) was already booked online, so the visit stays at \(current). Choose another time or \
                message the client.
                """
            )
        case .refused:
            return LocalizedStringResource(
                "appointment.moveRefused.refused",
                defaultValue: """
                Your booking page did not accept the move to \(attempted), so the visit stays at \(current). \
                Choose another time or message the client.
                """
            )
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(
                style: .warning, title: Text("appointment.moveRefused.title"),
                message: Text(spoken: message, locale: locale)
            )
            FittingRow(spacing: Spacing.row, fillsWidth: true) {
                Button(action: onChooseTime) { Text("newAppointment.chooseAnother") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("appointment.moveRefused.chooseTime")
                Button(action: onMessage) { Text("reschedule.done.message") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("appointment.moveRefused.message")
            }
            Button(action: onKeep) {
                Text("appointment.moveRefused.keep").font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                    .frame(minHeight: Spacing.touchTarget)
            }
            .accessibilityIdentifier("appointment.moveRefused.keep")
        }
    }

    /// "Friday, October 2, 15:00" in the business time zone (the Alerts style).
    private func when(_ date: Date) -> String {
        "\(formatters.weekdayDayMonth(date)), \(formatters.time(date))"
    }
}
