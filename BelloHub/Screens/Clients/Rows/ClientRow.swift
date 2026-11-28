//
//  ClientRow.swift
//  BelloHub
//

import SwiftUI

/// One client in the list: avatar, then the name, when she was last seen (or what is booked) and her one word (First
/// visit, a tag) stacked under it. Reads as one VoiceOver element: "Ana Costa, Glow Facial, Aug 30, Sensitive skin".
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
            PhotoAvatar(name: entry.client.name, ownerID: entry.client.id, size: 48).fixedAvatarText()
        } details: {
            if let summary { Text(spoken: summary, locale: locale) }
        } badges: {
            badgeView
        }
        .padding(.vertical, Spacing.xs)
        .frame(minHeight: Spacing.touchTarget)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var badgeView: some View {
        switch badge {
        case .cancelsOften:
            badgeLabel(Text("clients.badge.cancelsOften"), color: Palette.coralText, dot: Palette.coralText)
        case .new:
            badgeLabel(Text("clients.badge.new"), color: Palette.roseText, dot: Palette.rose)
        case .tag(let name):
            badgeLabel(Text(verbatim: name), color: Palette.ink2, dot: nil)
        case .none:
            EmptyView()
        }
    }

    private func badgeLabel(_ text: Text, color: Color, dot: Color?) -> some View {
        HStack(spacing: Spacing.xs + Spacing.xxs) {
            if let dot {
                Circle().fill(dot).frame(width: 6, height: 6).accessibilityHidden(true)
            }
            text.font(Typography.footnoteStrong).foregroundStyle(color)
        }
    }

    /// "Glow Facial · Aug 30", or "Booked for Oct 1 · Brazilian Glow", or nothing for someone not seen yet.
    private var summary: LocalizedStringResource? {
        switch entry.summary {
        case .lastVisit(let service, let date):
            let day = formatters.recentDate(date, now: now)
            return LocalizedStringResource(
                "clients.row.lastVisit", defaultValue: "\(BidiIsolate.wrap(service)) · \(day)"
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
