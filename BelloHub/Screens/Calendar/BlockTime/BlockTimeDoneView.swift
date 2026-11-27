//
//  BlockTimeDoneView.swift
//  BelloHub
//

import SwiftUI

/// What the Block time sheet shows once the time is closed: a seal, the clients whose visits were cancelled (one
/// list, one tap per chat, each row saying when its chat was opened: WORK-14), and a notice for visits that were kept
/// or could not be cancelled.
struct BlockTimeDoneView: View {
    let outcome: BlockTimeViewModel.Outcome
    let formatters: Formatters
    let clientName: (Appointment) -> String
    var opened: Set<UUID> = []
    /// The last message, when no chat app could open it.
    var shareText: String?
    let onMessage: (Appointment) -> Void
    let onBack: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.md) {
                SuccessSeal(size: 72).padding(.top, Spacing.lg).announcesScreen("blockTime.done.title")
                Text("blockTime.done.title")
                    .font(Typography.title).foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("blockTime.done")
                if outcome.failedCancellations > 0 {
                    InlineNotice(style: .warning, title: "blockTime.done.failed.title",
                                 message: "blockTime.done.failed.message")
                        .accessibilityIdentifier("blockTime.done.failed")
                }
                if let shareText { ShareFallbackCard(text: shareText, identifier: "blockTime.done.shareFallback") }
                if !outcome.cancelled.isEmpty { cancelledList }
                if !outcome.kept.isEmpty {
                    InlineNotice(style: .info, title: "blockTime.done.kept.title",
                                 message: "blockTime.done.kept.message")
                        .accessibilityIdentifier("blockTime.done.kept")
                }
                Button(action: onBack) { Text("blockTime.done.back") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("blockTime.done.backButton")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
    }

    private var cancelledList: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "blockTime.done.section")
            Text("blockTime.done.note")
                .font(Typography.meta).foregroundStyle(Palette.ink2).padding(.bottom, Spacing.sm)
            VStack(spacing: 0) {
                ForEach(Array(outcome.cancelled.enumerated()), id: \.element.id) { index, visit in
                    if index > 0 { Divider().overlay(Palette.hairline) }
                    row(visit, index: index)
                }
            }
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
    }

    private func row(_ visit: Appointment, index: Int) -> some View {
        Button { onMessage(visit) } label: {
            HStack(spacing: Spacing.row) {
                Avatar(name: clientName(visit), id: visit.clientID.uuidString, size: 40)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: clientName(visit))
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text(verbatim: formatters.dateTime(visit.startsAt))
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                Spacer(minLength: Spacing.sm)
                if opened.contains(visit.id) {
                    Label { Text("runningLate.opened") } icon: { Image(icon: .check) }
                        .font(Typography.metaStrong).foregroundStyle(Palette.sageText)
                } else {
                    Text("runningLate.tell")
                        .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                }
            }
            .padding(Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("blockTime.done.messageButton.\(index)")
    }
}
