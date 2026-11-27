//
//  ClientCheckinsCard.swift
//  BelloHub
//

import SwiftUI

/// "Check-ins" in History (FT-10): what the client sent after visits and she kept, newest first. Each line is the
/// day, the option the client tapped in the page's own words and the note in quotes. A kept photo is with the visit's
/// photos.
struct ClientCheckinsCard: View {
    let checkins: [ClientCheckin]
    let formatters: Formatters
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("clientRecord.history.checkins")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ListCard(dividerInset: Spacing.md) {
                ForEach(checkins) { checkin in row(checkin) }
            }
        }
        .padding(.top, Spacing.sm)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.history.checkins")
    }

    private func row(_ checkin: ClientCheckin) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: formatters.weekdayDayMonth(checkin.sentAt))
                .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            Text(checkin.feeling.title.localized(in: locale))
                .font(Typography.body).foregroundStyle(Palette.ink)
            if let note = checkin.note {
                Text(verbatim: "“\(note)”")
                    .font(Typography.body).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientRecord.history.checkin.\(checkin.id.uuidString)")
    }
}
