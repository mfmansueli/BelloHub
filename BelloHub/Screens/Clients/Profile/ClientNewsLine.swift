//
//  ClientNewsLine.swift
//  BelloHub
//

import SwiftUI

/// "Para ver" on the record (D128): one line, only when something arrived that she has not looked at. One thing says
/// what and when ("New check-in · Yesterday, 14:30") and opens it; several say how many and of which kinds and open
/// History with the new ones first. It replaces nothing she must do: it is a notice, never a task.
struct ClientNewsLine: View {
    let line: ClientNews.Line
    let formatters: Formatters
    let now: Date
    let onOpen: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: onOpen) {
            HStack(spacing: Spacing.row) {
                // Level 2, an action line (D125): the rose dot, the words in ink, the action word in rose.
                Circle().fill(Palette.rose).frame(width: 8, height: 8).accessibilityHidden(true)
                Text(verbatim: text)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: Spacing.sm)
                Text("clientRecord.news.open")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.roseText)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("clientRecord.news")
    }

    private var text: String {
        switch line {
        case .one(let item):
            let when = "\(formatters.recentDate(item.at, now: now)), \(formatters.time(item.at))"
            return "\(Self.title(item.kind).resolved(in: locale)) · \(when)"
        case .several(let count, let kinds):
            let head = LocalizedStringResource("clientRecord.news.count", defaultValue: "\(count) new")
                .resolved(in: locale)
            let names = formatters.list(kinds.map { Self.kindName($0).resolved(in: locale) })
            return "\(head) · \(names)"
        }
    }

    /// One thing, said as what it is.
    static func title(_ kind: ClientNewsItem.Kind) -> LocalizedStringResource {
        switch kind {
        case .checkin: "clientRecord.news.one.checkin"
        case .healthForm: "clientRecord.news.one.healthForm"
        case .formAnswer: "clientRecord.news.one.answer"
        }
    }

    /// A kind inside "3 new · check-in and health form".
    static func kindName(_ kind: ClientNewsItem.Kind) -> LocalizedStringResource {
        switch kind {
        case .checkin: "clientRecord.news.kind.checkin"
        case .healthForm: "clientRecord.news.kind.healthForm"
        case .formAnswer: "clientRecord.news.kind.answer"
        }
    }
}
