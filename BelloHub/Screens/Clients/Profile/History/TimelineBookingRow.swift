//
//  TimelineBookingRow.swift
//  BelloHub
//

import SwiftUI

/// A booking on the History that is not a recorded visit. A completed one with no record yet says "Record pending" and
/// offers to fill it in (never required). A cancelled booking or a no-show is a quiet line, so it never looks like a
/// treatment that happened.
struct TimelineBookingRow: View {
    let icon: Icon
    let tint: IconTile.Tint
    let appointment: Appointment
    let formatters: Formatters
    let now: Date
    /// Present for a completed booking with no record: opens the visit flow for it.
    var onRecord: (() -> Void)?
    @Environment(\.locale) private var locale

    var body: some View {
        RecordTimelineRow(
            icon: icon, tint: tint, heading: dayAndStatus, headingColor: ink,
            identifier: "clientRecord.booking.\(appointment.id.uuidString)", onOpen: nil, details: {
                Text(verbatim: appointment.serviceName)
            }, badges: {
                if let onRecord {
                    // An action, not a choice (D108 rule 7).
                    Button(action: onRecord) { Text("clientRecord.pending.fill") }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("clientRecord.pending.fill.\(appointment.id.uuidString)")
                }
            }
        )
    }

    private var dayAndStatus: String {
        let day = formatters.recentDate(appointment.startsAt, now: now)
        return "\(day) · \(status.resolved(in: locale))"
    }

    private var status: LocalizedStringResource {
        switch appointment.status {
        case .completed: "clientRecord.pending.title"
        case .noShow: "clientRecord.notHeld.noShow"
        default: "clientRecord.notHeld.cancelled"
        }
    }

    private var ink: Color {
        appointment.status == .completed ? Palette.amberText : Palette.neutralText
    }
}
