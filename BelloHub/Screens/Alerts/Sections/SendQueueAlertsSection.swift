//
//  SendQueueAlertsSection.swift
//  BelloHub
//

import SwiftUI

/// The top of Alerts (D176, canvas boards "Dia cheio" and "Dia calmo"): "To send" with "See all", the one primary
/// button "Send one by one" with its count, at most 3 messages, and one line for the rest that opens the full list.
/// With nothing due now it is one slim line with the time of the next one. What passed its time is never shown here.
/// It ends with the "When to suggest" door (MR-G3, FD-56), as the full queue does.
struct SendQueueAlertsSection: View {
    let queue: SendQueue
    let wording: SendQueueWording
    let channel: (SendQueueItem) -> MessagingChannel
    let onSeeAll: () -> Void
    let onOneByOne: () -> Void
    let onRow: (SendQueueItem) -> Void

    /// Rows shown before the summary line (canvas: "Para não pesar").
    nonisolated static let rowLimit = 3

    var body: some View {
        SectionHeader(
            title: Text(LocalizedStringResource("sendQueue.title", defaultValue: "To send")),
            trailing: .action(
                Text(LocalizedStringResource("sendQueue.seeAll", defaultValue: "See all")),
                identifier: "alerts.sendQueue.seeAll", perform: onSeeAll
            ),
            identifier: "alerts.sendQueue"
        )
        .motionRow()
        if queue.now.isEmpty {
            calmLine.motionRow()
        } else {
            oneByOneButton.motionRow()
            ListCard(dividerInset: PersonRowMetrics.dividerInset) {
                ForEach(queue.now.prefix(Self.rowLimit)) { item in
                    SendQueueRow(item: item, wording: wording, style: .waiting(channel(item))) { onRow(item) }
                }
            }
            .environment(\.isOnMist, false)
            .motionRow()
            if let summary = wording.summary(queue, shown: min(queue.now.count, Self.rowLimit)) {
                lineButton(summary, identifier: "alerts.sendQueue.more").motionRow()
            }
        }
        SendQueueDoor(formatters: wording.formatters, identifier: "alerts.sendQueue.whenToSuggest").motionRow()
    }

    private var oneByOneButton: some View {
        Button(action: onOneByOne) {
            HStack(spacing: Spacing.sm) {
                Text(LocalizedStringResource("sendQueue.sendOneByOne", defaultValue: "Send one by one"))
                Text(verbatim: wording.formatters.number(queue.oneByOne.count))
                    .monospacedDigit()
            }
        }
        .buttonStyle(.belloPrimary)
        .disabled(queue.oneByOne.isEmpty)
        .accessibilityIdentifier("sendQueue.sendOneByOne")
    }

    private var calmLine: some View {
        lineButton(wording.calm(queue), identifier: "alerts.sendQueue.calm")
    }

    /// A quiet line that opens "See all" (level 1 of the notice levels: icon and words, no box).
    private func lineButton(_ text: String, identifier: String) -> some View {
        Button(action: onSeeAll) {
            LineWithAction(action: .word(Text(LocalizedStringResource("sendQueue.seeAll")))) {
                Text(spoken: text, locale: wording.formatters.locale)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(Typography.meta)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier(identifier)
    }
}
