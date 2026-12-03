//
//  TimelineBookingRow.swift
//  BelloHub
//

import SwiftUI

/// A booking on the History that is not a recorded visit. A completed one with no record yet says "Visit with no record"
/// and offers to register it (never required). A cancelled booking or a no-show is a quiet line with a gray dot, so it
/// never looks like a treatment that happened.
struct TimelineBookingRow: View {
    let appointment: Appointment
    let formatters: Formatters
    let now: Date
    var isLast = false
    /// Present for a completed booking with no record: opens the visit flow for it.
    var onRecord: (() -> Void)?
    @Environment(\.locale) private var locale

    var body: some View {
        RecordTimelineRow(
            date: appointment.startsAt, dot: isPending ? .area(.clients) : .quiet, title: appointment.serviceName,
            titleColor: isPending ? Palette.ink : Palette.ink2, formatters: formatters, now: now, isLast: isLast,
            identifier: "clientRecord.booking.\(appointment.id.uuidString)", onOpen: nil, details: {
                Text(verbatim: status.resolved(in: locale))
            }, badges: {
                if let onRecord {
                    // An action, not a choice (D108 rule 7).
                    Button(action: onRecord) { Text("clientRecord.pending.fill") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("clientRecord.pending.fill.\(appointment.id.uuidString)")
                }
            }
        )
    }

    private var isPending: Bool { appointment.status == .completed }

    private var status: LocalizedStringResource {
        switch appointment.status {
        case .completed: "clientRecord.pending.title"
        case .noShow: "clientRecord.notHeld.noShow"
        default: "clientRecord.notHeld.cancelled"
        }
    }
}
