//
//  SchedulingWarningsView.swift
//  BelloHub
//

import SwiftUI

/// The warnings of a time. They inform; nothing here blocks the booking (decision 9, D317). D125: a safety warning is a
/// coral card and an overlap an amber card, each shown; the rest are quiet status lines in one stack, the first shown
/// and the others behind "N notices" (`SchedulingWarningNotices`), so four checks no longer pile up four boxes under
/// the time. The overlap card carries its ways out (CV-NA4): pick another time, book anyway, block the time instead;
/// the screen's own button keeps its name.
struct SchedulingWarningsView: View {
    let entries: [SchedulingWarningText.Entry]
    let idPrefix: String
    /// "Some checks are missing": the client's health form or visits could not be read.
    var isIncomplete = false
    /// The ways out under an overlap; a nil one is not offered.
    var onPickAnother: (() -> Void)?
    var onBookAnyway: (() -> Void)?
    var onBlock: (() -> Void)?

    @Environment(\.locale) private var locale

    private var warnings: [SchedulingWarning] { entries.map(\.warning) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(SchedulingWarningNotices.cards(warnings), id: \.self) { warning in
                if let entry = entry(for: warning) { card(entry) }
            }
            NoticeStack(
                notices: SchedulingWarningNotices.lines(warnings, isIncomplete: isIncomplete),
                identifier: "\(idPrefix).notices"
            ) { notice in
                line(notice)
            }
        }
    }

    private func card(_ entry: SchedulingWarningText.Entry) -> some View {
        let isOverlap = if case .overlap = entry.warning { true } else { false }
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            InlineNotice(
                style: SchedulingWarningNotices.level(of: entry.warning) == .safety ? .safety : .warning,
                title: Text(spoken: entry.title, locale: locale),
                message: entry.message.map { Text($0.localized(in: locale)) },
                action: isOverlap ? onPickAnother.map { pick in
                    InlineNotice.Action(
                        title: Text("newAppointment.conflict.pickAnother"),
                        identifier: "\(idPrefix).pickAnotherButton", perform: pick
                    )
                } : nil
            )
            .accessibilityIdentifier("\(idPrefix).warning.\(entry.key)")
            if isOverlap { overlapWays }
        }
    }

    @ViewBuilder
    private var overlapWays: some View {
        if onBookAnyway != nil || onBlock != nil {
            FittingRow {
                if let onBookAnyway {
                    Button(action: onBookAnyway) { Text("newAppointment.bookAnyway") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("\(idPrefix).bookAnywayButton")
                }
                if let onBlock {
                    Button(action: onBlock) { Text("newAppointment.blockInstead") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("\(idPrefix).blockInsteadButton")
                }
            }
        }
    }

    @ViewBuilder
    private func line(_ notice: SchedulingNotice) -> some View {
        switch notice {
        case .warning(let warning):
            if let entry = entry(for: warning) {
                Group {
                    if let message = entry.message {
                        StatusLine(
                            title: Text(spoken: entry.title, locale: locale), text: Text(message.localized(in: locale)),
                            icon: .info
                        )
                    } else {
                        StatusLine(text: Text(spoken: entry.title, locale: locale), icon: .info)
                    }
                }
                .accessibilityIdentifier("\(idPrefix).warning.\(entry.key)")
            }
        case .incomplete:
            StatusLine(
                title: Text("newAppointment.incomplete.title"), text: Text("newAppointment.incomplete.message"),
                icon: .info
            )
            .accessibilityIdentifier("\(idPrefix).incompleteNotice")
        }
    }

    private func entry(for warning: SchedulingWarning) -> SchedulingWarningText.Entry? {
        entries.first { $0.warning == warning }
    }
}
