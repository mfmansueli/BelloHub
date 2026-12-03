//
//  ClientRow.swift
//  BelloHub
//

import SwiftUI

/// One client in the list: avatar, then the name, when she was last seen (or what is booked) and her words (a new
/// answer, First visit, a tag) as pills under it (5C, 5J). Reads as one VoiceOver element: "Ana Costa, Aug 30, Glow
/// Facial, Sensitive skin".
/// The word always sits under the name (owner, 2026-11-28; `ListRowContent`, ROW-1): beside a long name it was
/// squeezed into a column one syllable wide ("Pri / mei / ra"), and in German or Turkish even short names left it no
/// room.
struct ClientRow: View {
    let entry: ClientListEntry
    let badge: ClientRowBadge
    let formatters: Formatters
    let now: Date

    @Environment(\.locale) private var locale

    var body: some View {
        ListRowContent(title: Text(verbatim: entry.client.name)) {
            PhotoAvatar(name: entry.client.name, ownerID: entry.client.id, size: Spacing.touchTarget).fixedAvatarText()
        } details: {
            if let summary { Text(spoken: summary, locale: locale) }
        } badges: {
            newsBadge
            badgeView
        }
        .frame(minHeight: Spacing.touchTarget)
        .accessibilityElement(children: .combine)
    }

    /// "New check-in", "New health form", "New answer": what arrived first, in the tone of what waits for her (D128).
    @ViewBuilder
    private var newsBadge: some View {
        if let kind = ClientNewsItem.Kind.allCases.first(where: entry.news.contains) {
            StatusChip(label: Self.newsTitle(kind), style: StatusPalette.pending)
        }
    }

    private static func newsTitle(_ kind: ClientNewsItem.Kind) -> LocalizedStringKey {
        switch kind {
        case .checkin: "clients.badge.newCheckin"
        case .healthForm: "clients.badge.newHealthForm"
        case .formAnswer: "clients.badge.newAnswer"
        }
    }

    @ViewBuilder
    private var badgeView: some View {
        switch badge {
        case .cancelsOften: StatusChip(label: "clients.badge.cancelsOften", style: StatusPalette.attention)
        case .new: StatusChip(label: "clients.badge.new", style: StatusPalette.info)
        case .tag(let name): StatusChip(text: Text(verbatim: name), style: StatusPalette.completed)
        case .none: EmptyView()
        }
    }

    /// "Aug 30 · Glow Facial", or "Booked for Oct 1 · Brazilian Glow", or nothing for someone not seen yet.
    private var summary: LocalizedStringResource? {
        switch entry.summary {
        case .lastVisit(let service, let date):
            let day = formatters.recentDate(date, now: now)
            return LocalizedStringResource(
                "clients.row.lastVisit", defaultValue: "\(day) · \(BidiIsolate.wrap(service))"
            ).localized(in: locale)
        case .booked(let service, let date):
            let day = formatters.recentDate(date, now: now)
            return LocalizedStringResource(
                "clients.row.booked", defaultValue: "Booked for \(day) · \(BidiIsolate.wrap(service))"
            ).localized(in: locale)
        case .noVisitsYet:
            return nil
        }
    }
}
