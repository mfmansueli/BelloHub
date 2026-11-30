//
//  AppointmentLastVisitSection.swift
//  BelloHub
//

import SwiftUI

/// The client's last visit before this appointment (D127: one section where the appointment and Before you start
/// each had a card): the visit's card with its photos (a tap opens it) and what she wrote about technique, products,
/// result and reaction (`LastVisitDetails`). When the last booking was never written up, only its service and day.
struct AppointmentLastVisitSection: View {
    let visit: VisitSummary?
    /// Her latest completed booking before this one, for when no record was written.
    let lastBooking: Appointment?
    let formatters: Formatters
    let now: Date
    let loadThumbnail: (Photo) async -> Data?
    let onOpen: (VisitSummary) -> Void
    @Environment(\.locale) private var locale

    private var details: [LastVisitDetails.Row] {
        visit.map { LastVisitDetails.rows(for: $0.record, locale: locale, list: formatters.list) } ?? []
    }

    var body: some View {
        if visit != nil || lastBooking != nil {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("clientRecord.history.last")
                    .font(Typography.section)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                if let visit {
                    VisitTimelineCard(visit: visit, formatters: formatters, now: now, showsSummary: details.isEmpty,
                                      loadThumbnail: loadThumbnail, onOpen: { onOpen(visit) })
                    if !details.isEmpty { detailList }
                } else if let lastBooking {
                    bookingLine(lastBooking)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("appointment.previousVisit")
        }
    }

    private var detailList: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(details, id: \.self) { detail in
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: detail.label).font(Typography.footnoteStrong).foregroundStyle(Palette.ink2)
                    Text(spoken: detail.value, locale: locale).font(Typography.body).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("appointment.previousVisit.details")
    }

    /// A past booking with nothing written: only its day and service are known.
    private func bookingLine(_ booking: Appointment) -> some View {
        Text(spoken: "\(booking.serviceName) · \(formatters.recentDate(booking.startsAt, now: now))", locale: locale)
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityIdentifier("appointment.previousVisit.booking")
    }
}
