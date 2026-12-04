//
//  SendQueueRow.swift
//  BelloHub
//

import SwiftUI

/// One message of the send queue (D176): the client's picture and name, one line of why ("Reminder · Fri, 14:00"),
/// a small status when it is late or waiting, and its one action under the words (D110: no word at a row's end): "Send"
/// (or "SMS") while it waits, "Add" when her record has no number, "I didn't send it" once done, "Send anyway" when it
/// was left behind. A message due later today shows its time at the end instead of an action.
struct SendQueueRow: View {
    enum Style: Equatable {
        /// Due now: the action sends it, by this channel.
        case waiting(MessagingChannel)
        /// Due later: its time at the end, no action.
        case later
        /// Opened today: "I didn't send it" puts it back.
        case done
        /// Its time passed today: "Send anyway".
        case leftBehind
    }

    let item: SendQueueItem
    let wording: SendQueueWording
    let style: Style
    let onAction: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// A later message's time sits at the row's end, but from xxLarge on it moves under the words: a 12-hour time
    /// ("11:00 p.m.") beside a long name would split the name mid-word (snapshot sweep). `ListRowContent` stacks its
    /// figures only at the accessibility sizes, which is late for a figure this wide.
    private var timeUnderWords: Bool { dynamicTypeSize >= .xxLarge }

    var body: some View {
        PersonRow(
            name: item.client.name, person: .client(item.client.id),
            accessories: style == .later && !timeUnderWords ? [.figure(wording.nextMoment(item.due))] : [],
            wordsIdentifier: "sendQueue.row.\(item.id)"
        ) {
            Text(spoken: wording.line(item), locale: locale)
            if style == .later, timeUnderWords {
                Text(verbatim: wording.nextMoment(item.due)).font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            if let status = statusText {
                Text(verbatim: status)
                    .font(Typography.footnote)
                    .foregroundStyle(item.isLate(now: wording.now, calendar: wording.formatters.calendar)
                        ? Palette.amberText : Palette.ink2)
                    .accessibilityIdentifier("sendQueue.status.\(item.id)")
            }
        } badges: {
            if let title = actionTitle {
                Button(action: onAction) { Text(title) }
                    .buttonStyle(.belloCompactSecondary)
                    .accessibilityIdentifier(actionIdentifier)
            }
        }
        .padding(.horizontal, Spacing.md)
    }

    private var statusText: String? {
        style == .done ? wording.opened(item) : wording.status(item)
    }

    private var actionTitle: LocalizedStringResource? {
        switch style {
        case .waiting(let channel):
            guard item.hasPhone else { return LocalizedStringResource("sendQueue.row.add", defaultValue: "Add") }
            return channel == .whatsapp
                ? LocalizedStringResource("sendQueue.row.send", defaultValue: "Send")
                : LocalizedStringResource("sendQueue.row.sms", defaultValue: "SMS")
        case .later: return nil
        case .done: return LocalizedStringResource("sendQueue.row.notSent", defaultValue: "I didn't send it")
        case .leftBehind: return LocalizedStringResource("sendQueue.row.sendAnyway", defaultValue: "Send anyway")
        }
    }

    private var actionIdentifier: String {
        switch style {
        case .waiting: item.hasPhone ? "sendQueue.send.\(item.id)" : "sendQueue.addPhone.\(item.id)"
        case .later: ""
        case .done: "sendQueue.notSent.\(item.id)"
        case .leftBehind: "sendQueue.sendAnyway.\(item.id)"
        }
    }
}
