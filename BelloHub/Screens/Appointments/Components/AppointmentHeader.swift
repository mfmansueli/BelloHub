//
//  AppointmentHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of a booking (D166): the client's face and name, "Today, 16:00 · Deep cleansing", and the chips only when
/// something is not normal. A tap on the client opens the client's record. At the accessibility sizes the client and
/// the time are one plain line (13J), so what to read before the visit is what she sees first, and the rest
/// (`AppointmentHeaderDetails`) comes after it.
struct AppointmentHeader: View {
    let client: Client
    let appointment: Appointment
    let isFirstVisit: Bool
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    let now: Date
    let onOpenClient: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// As on Home's card of the next visit.
    private static let avatarSide: CGFloat = 60

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            Button(action: onOpenClient) {
                Text(spoken: "\(client.name) · \(formatters.time(appointment.startsAt))", locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("clientSummary.hint"))
            .accessibilityIdentifier("appointment.clientRecordLink")
        } else {
            VStack(alignment: .leading, spacing: Spacing.row) {
                who
                AppointmentChips(
                    appointment: appointment, isFirstVisit: isFirstVisit, clientID: client.id, plan: plan,
                    formatters: formatters
                )
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .contain)
        }
    }

    private var who: some View {
        Button(action: onOpenClient) {
            HStack(spacing: Spacing.md) {
                PhotoAvatar(name: client.name, ownerID: client.id, size: Self.avatarSide)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    WordFitTitle(text: client.name, isHeader: false)
                    AppointmentWhenLine(appointment: appointment, formatters: formatters, now: now)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .forward)
                    .iconFont(14, weight: .semibold)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientSummary.hint"))
        .accessibilityIdentifier("appointment.clientRecordLink")
    }
}

#if DEBUG
#Preview {
    AppointmentHeader(
        client: Client(name: "Marina Costa", createdAt: Date()),
        appointment: Appointment(
            clientID: UUID(), serviceName: "Deep cleansing", startsAt: Date(), endsAt: Date().addingTimeInterval(3_600),
            status: .confirmed, createdAt: Date()
        ),
        isFirstVisit: false, plan: nil,
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "USD"), now: Date(), onOpenClient: {}
    )
    .padding()
    .background(MistBackdrop())
}
#endif
