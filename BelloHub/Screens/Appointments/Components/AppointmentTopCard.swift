//
//  AppointmentTopCard.swift
//  BelloHub
//

import SwiftUI

/// Who, when, what and how it stands, in one card (9C to 9F, 13D): the client, "Today, 16:00 · Deep cleansing", the
/// chips, and the treatment plan's chip under them, which opens the plan. The card opens the client's record. At the
/// accessibility sizes the client and the time are one plain line (13J), so what to read before the visit is what she
/// sees first, and the rest (`AppointmentTopDetails`) comes after it.
struct AppointmentTopCard: View {
    let client: Client
    let appointment: Appointment
    let isFirstVisit: Bool
    let plan: PreVisitChecklist.Plan?
    let formatters: Formatters
    let now: Date
    let onOpenClient: () -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// The chevron's room, growing with its icon.
    @ScaledMetric(relativeTo: .body) private var chevronWidth: CGFloat = 10

    /// The words start here, after the avatar.
    private static let textInset = IconTile.side + Spacing.row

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
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Button(action: onOpenClient) {
                ListRowContent(title: Text(verbatim: client.name)) {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: IconTile.side)
                } details: {
                    AppointmentWhenLine(appointment: appointment, formatters: formatters, now: now)
                }
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("clientSummary.hint"))
            .accessibilityIdentifier("appointment.clientRecordLink")
            AppointmentChips(
                appointment: appointment, isFirstVisit: isFirstVisit, clientID: client.id, plan: plan,
                formatters: formatters
            )
            .padding(.leading, Self.textInset)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        // Over the column's free edge, not beside the column in a row: the row measured the plan's chip in one width
        // and drew it in a narrower one, and at xxxLarge it ran over the chip above.
        .padding(.trailing, chevronWidth + Spacing.row)
        .overlay(alignment: .trailing) {
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink3)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .belloCard()
        .contentShape(Rectangle())
        // The whole card opens the record, as drawn; the plan's chip keeps its own tap.
        .onTapGesture(perform: onOpenClient)
        .accessibilityElement(children: .contain)
    }
}

#if DEBUG
#Preview {
    AppointmentTopCard(
        client: Client(name: "Marina Costa", createdAt: Date()),
        appointment: Appointment(
            clientID: UUID(), serviceName: "Deep cleansing", startsAt: Date(), endsAt: Date().addingTimeInterval(3_600),
            status: .confirmed, createdAt: Date()
        ),
        isFirstVisit: false, plan: nil,
        formatters: Formatters(locale: .current, timeZone: .current, currencyCode: "USD"), now: Date(), onOpenClient: {}
    )
    .padding()
    .background(Palette.bg)
}
#endif
