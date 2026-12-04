//
//  RescheduleVisitHeader.swift
//  BelloHub
//

import SwiftUI

/// The visit she is moving, as at the top of a booking (D170): the client's face and name, the service with its length,
/// and when it is now. At the accessibility sizes the face stands above the words.
struct RescheduleVisitHeader: View {
    let clientName: String
    let appointment: Appointment
    let formatters: Formatters
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// As at the top of a booking.
    private static let avatarSide: CGFloat = 60

    var body: some View {
        layout {
            PhotoAvatar(name: clientName, ownerID: appointment.clientID, size: Self.avatarSide)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                WordFitTitle(text: clientName, isHeader: false)
                Text(
                    verbatim: "\(appointment.serviceName) · " + formatters.duration(minutes: appointment.totalMinutes),
                    spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                    locale: locale
                )
                .font(Typography.meta)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("reschedule.service")
                Text(
                    spoken: LocalizedStringResource(
                        "reschedule.now", defaultValue: "Now: \(formatters.dateTime(appointment.startsAt))"
                    ), locale: locale
                )
                .font(Typography.footnoteStrong)
                .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("reschedule.visit")
    }

    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.row))
            : AnyLayout(HStackLayout(spacing: Spacing.md))
    }
}

#if DEBUG
#Preview {
    RescheduleVisitHeader(
        clientName: "Marina Costa",
        appointment: Appointment(
            clientID: UUID(), serviceName: "Deep cleansing", startsAt: Date(), endsAt: Date().addingTimeInterval(3_600),
            status: .confirmed, createdAt: Date()
        ),
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "USD")
    )
    .padding()
    .background(MistBackdrop())
}
#endif
