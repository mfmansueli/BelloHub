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
        // Level 2 (D125): the kit's action line in the amber of the approved prototype (5B), the whole row the button.
        ActionLine(text: Text(verbatim: text), isFilled: true, identifier: "clientRecord.news", action: onOpen)
    }

    private var text: String {
        switch line {
        case .one(let item):
            let when = formatters.recentMoment(item.at, now: now, midSentence: true)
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
