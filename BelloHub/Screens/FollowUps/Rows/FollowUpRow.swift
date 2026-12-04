//
//  FollowUpRow.swift
//  BelloHub
//

import SwiftUI

/// One client in the follow-up queue (routine-a items 5, 6 and 12): her name, then every reason she is here, each with
/// why (in plain words), where its message stands once she opened it, and its actions. On the page, with no card.
/// Several reasons of one client share the row, so nothing is lost by grouping; the first is the most urgent.
struct FollowUpRow: View {
    let row: FollowUpQueue.Row
    let formatters: Formatters
    /// True in the "Set aside" section: each reason offers "Bring back" instead of its actions.
    var isSetAside = false
    let onAction: (FollowUpAction) -> Void
    let onBook: (FollowUpItem) -> Void
    let onMarkSent: (FollowUpItem) -> Void
    let onSnooze: (FollowUpItem) -> Void
    let onDismiss: (FollowUpItem) -> Void
    let onRestore: (FollowUpItem) -> Void
    let onFinishClosing: (FollowUpItem) -> Void
    /// "Open appointment" in a reminder's menu: the visit it reminds of.
    var onOpenVisit: (UUID) -> Void = { _ in }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let wordsInset = PersonRowMetrics.picture + PersonRowMetrics.gap

    private var text: FollowUpReasonText { FollowUpReasonText(formatters: formatters) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            PersonRow(name: row.client.name, person: .client(row.client.id), titleIsHeader: true) {
                words(row.primary)
            }
            VStack(alignment: .leading, spacing: Spacing.md) {
                controls(row.primary)
                ForEach(row.items.dropFirst()) { item in
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        words(item)
                        controls(item)
                    }
                }
            }
            // Under the words, as the name is; at the accessibility sizes the picture is over them.
            .padding(.leading, dynamicTypeSize.isAccessibilitySize ? 0 : Self.wordsInset)
            .padding(.bottom, Spacing.md)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("followUps.row.\(row.client.id.uuidString)")
    }

    // MARK: - One reason

    @ViewBuilder
    private func words(_ item: FollowUpItem) -> some View {
        Text(spoken: text.why(item.reason), locale: formatters.locale)
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("followUps.reason.\(item.occurrence)")
        // Ready to send is the normal state, and its button says it. A reason that opens no chat has no message.
        if !item.kind.messageTemplates.isEmpty, item.delivery != .readyToSend {
            Label { Text(verbatim: text.delivery(item.delivery)) } icon: { Image(icon: deliveryIcon(item)) }
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("followUps.delivery.\(item.occurrence)")
        }
    }

    @ViewBuilder
    private func controls(_ item: FollowUpItem) -> some View {
        if isSetAside {
            Button { onRestore(item) } label: { Text("followUpQueue.action.restore") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("followUps.restore.\(item.occurrence)")
        } else {
            actions(item)
        }
    }

    /// One button and the ⋯ menu beside it, the same in every section (canvas inicio-2026-12, "Para contatar"):
    /// "I sent it" and "Book" moved into the menu, so a row never stacks two full-width buttons. Actions are buttons,
    /// never chips (D108 rule 7): chips are choices.
    private func actions(_ item: FollowUpItem) -> some View {
        FittingRow {
            if let action = FollowUpAction.primary(for: item) {
                Button { onAction(action) } label: { Text(FollowUpAction.title(for: item.kind)) }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("followUps.action.\(item.occurrence)")
            }
            menu(item)
        }
    }

    @ViewBuilder
    private func menu(_ item: FollowUpItem) -> some View {
        if FollowUpAction.hasMenu(item) {
            Menu {
                if FollowUpAction.offersMarkSent(item) {
                    Button { onMarkSent(item) } label: { Text("followUpQueue.action.sent") }
                        .accessibilityIdentifier("followUps.sent.\(item.occurrence)")
                }
                if FollowUpAction.offersBooking(item) {
                    Button { onBook(item) } label: { Text("followUpQueue.action.book") }
                        .accessibilityIdentifier("followUps.book.\(item.occurrence)")
                }
                if let visitID = FollowUpAction.openableVisit(item) {
                    Button { onOpenVisit(visitID) } label: { Text("followUpQueue.action.openVisit") }
                        .accessibilityIdentifier("followUps.openVisit.\(item.occurrence)")
                }
                if item.kind == .unfinishedVisit {
                    Button { onFinishClosing(item) } label: { Text("followUpQueue.action.finish") }
                        .accessibilityIdentifier("followUps.finish.\(item.occurrence)")
                } else if item.kind.canBeSetAside {
                    Button { onSnooze(item) } label: { Text("followUpQueue.action.later") }
                        .accessibilityIdentifier("followUps.later.\(item.occurrence)")
                    Button(role: .destructive) { onDismiss(item) } label: { Text("followUpQueue.action.dismiss") }
                        .accessibilityIdentifier("followUps.dismiss.\(item.occurrence)")
                }
            } label: {
                Image(icon: .more)
                    .iconFont(20, weight: .regular)
                    .foregroundStyle(Palette.ink2)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
            }
            .accessibilityLabel(Text("followUpQueue.action.more"))
            // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
            .accessibilityInputLabels([Text("followUpQueue.action.more"), Text("voiceControl.more")])
            .accessibilityIdentifier("followUps.menu.\(item.occurrence)")
        }
    }

    private func deliveryIcon(_ item: FollowUpItem) -> Icon {
        switch item.delivery {
        case .readyToSend: .chat
        case .conversationOpened: .clock
        case .markedSentByHer: .check
        }
    }
}
