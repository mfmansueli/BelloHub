//
//  BlockTimeDoneView.swift
//  BelloHub
//

import SwiftUI

/// What the Block time sheet shows once the time is closed: a seal, the clients whose visits were cancelled (one
/// list, one tap per chat, each row saying when its chat was opened: WORK-14), and the notices for visits that could
/// not be cancelled or were kept, one place in one stack (D125, `BlockTimeDoneNotices`).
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
                NoticeStack(notices: notices, identifier: "blockTime.done.notices") { notice in
                    noticeRow(notice)
                }
                if !outcome.cancelled.isEmpty { cancelledList }
                Button(action: onBack) { Text("blockTime.done.back") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("blockTime.done.backButton")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
    }

    private var notices: [BlockTimeDoneNotice] {
        BlockTimeDoneNotices.ordered(
            failedCancellations: outcome.failedCancellations, hasShareFallback: shareText != nil,
            keptCount: outcome.kept.count
        )
    }

    /// The visits not cancelled ask something of her, but this screen has no button for them (she opens each one),
    /// so the line takes the failure tone instead of an action.
    @ViewBuilder
    private func noticeRow(_ notice: BlockTimeDoneNotice) -> some View {
        switch notice {
        case .failed:
            StatusLine(
                title: Text("blockTime.done.failed.title"), text: Text("blockTime.done.failed.message"), icon: .alert,
                tone: .attention
            )
            .accessibilityIdentifier("blockTime.done.failed")
        case .shareFallback:
            if let shareText { ShareFallbackCard(text: shareText, identifier: "blockTime.done.shareFallback") }
        case .kept:
            StatusLine(title: Text("blockTime.done.kept.title"), text: Text("blockTime.done.kept.message"), icon: .info)
                .accessibilityIdentifier("blockTime.done.kept")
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
            // "Tell" or "Opened" under the name, never beside it (ROW-1).
            ListRowContent(title: Text(verbatim: clientName(visit))) {
                PhotoAvatar(name: clientName(visit), ownerID: visit.clientID, size: 40)
            } details: {
                Text(verbatim: formatters.dateTime(visit.startsAt))
            } badges: {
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
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("blockTime.done.messageButton.\(index)")
    }
}
