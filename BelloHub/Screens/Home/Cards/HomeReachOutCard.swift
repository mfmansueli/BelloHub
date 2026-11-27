//
//  HomeReachOutCard.swift
//  BelloHub
//

import SwiftUI

/// The one secondary card of Home (routine-a item 4): check-ins, returns, clients not back lately and birthdays in a
/// single summary that opens the follow-up queue. The first rows say why they are there, in the queue's own words, and
/// a tap does what the queue's main action does (HOME-09).
struct HomeReachOutCard: View {
    let reachOut: HomeReachOut
    let formatters: Formatters
    var onAction: (FollowUpAction) -> Void = { _ in }

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("home.reachOut.title")
                .font(Typography.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, Spacing.xs)
            Text("home.reachOut.subtitle")
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .padding(.bottom, Spacing.row)
            ListCard(dividerInset: Spacing.md) {
                ForEach(reachOut.preview) { row in preview(row).motionRow() }
                NavigationLink(value: AgendaRoute.followUps(.all)) {
                    HomeCountRow(
                        icon: .repeatArrows, tone: .peach, title: Text("home.reachOut.open"),
                        count: formatters.number(reachOut.count)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("home.reachOut.open")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.reachOut")
    }

    @ViewBuilder
    private func preview(_ row: FollowUpQueue.Row) -> some View {
        if let action = FollowUpAction.primary(for: row.primary) {
            Button { onAction(action) } label: { previewContent(row) }
                .buttonStyle(.plain)
                .accessibilityHint(Text(FollowUpAction.title(for: row.primary.kind).localized(in: locale)))
                .accessibilityIdentifier("home.reachOut.row.\(row.client.id.uuidString)")
        } else {
            previewContent(row)
                .accessibilityIdentifier("home.reachOut.row.\(row.client.id.uuidString)")
        }
    }

    private func previewContent(_ row: FollowUpQueue.Row) -> some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            Avatar(name: row.client.name, id: row.client.id.uuidString, size: 40)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: row.client.name).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(spoken: FollowUpReasonText(formatters: formatters).why(row.primary.reason), locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(icon: .forward)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
