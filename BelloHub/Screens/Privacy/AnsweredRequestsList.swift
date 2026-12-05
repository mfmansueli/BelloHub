//
//  AnsweredRequestsList.swift
//  BelloHub
//

import SwiftUI

/// The data requests she marked handled (JOURNEY-01): the kind, when the client asked and when she answered, newest
/// first, so she can show she answered in time. No names: the list keeps ids and dates only.
struct AnsweredRequestsList: View {
    let requests: [AnsweredDataRequest]

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("privacy.answeredRequests.title").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ListCard(dividerInset: Spacing.md) {
                ForEach(requests.reversed()) { request in row(request) }
            }
        }
        .accessibilityIdentifier("privacy.answeredRequests")
    }

    private func row(_ request: AnsweredDataRequest) -> some View {
        let received = day(request.receivedAt)
        let answered = day(request.answeredAt)
        return VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(request.isDeletion ? "alerts.mailbox.delete.title" : "alerts.mailbox.copy.title")
                .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text(spoken: LocalizedStringResource(
                "privacy.answeredRequests.row", defaultValue: "Received \(received) · answered \(answered)"
            ), locale: locale)
            .font(Typography.meta).foregroundStyle(Palette.ink2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("privacy.answeredRequests.\(request.id)")
    }

    private func day(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .abbreviated, time: .omitted, locale: locale))
    }
}
