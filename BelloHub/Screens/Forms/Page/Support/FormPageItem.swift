//
//  FormPageItem.swift
//  BelloHub
//

import Foundation

/// One moment of a form's page: an answer, or a link made from the form (D163, F3). No IO.
struct FormPageItem: Identifiable, Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        case answer(FormAnswerRow)
        case link(FormLinkEntry)
    }

    let kind: Kind
    let date: Date

    var id: UUID {
        switch kind {
        case .answer(let row): row.id
        case .link(let entry): entry.id
        }
    }

    /// The months of the line, the newest first. An answered link is left out of `.all`: its answer stands for it.
    static func months(
        answers: [FormAnswerRow], links: [FormLinkEntry], filter: FormPageFilter, calendar: Calendar
    ) -> [Month] {
        let answerItems = answers.map { FormPageItem(kind: .answer($0), date: $0.date) }
        let linkItems = links.map { FormPageItem(kind: .link($0), date: date(of: $0.link, state: $0.state)) }
        let items: [FormPageItem] = switch filter {
        case .all: answerItems + linkItems.filter { !$0.isAnsweredLink }
        case .toSee: answerItems.filter(\.isNewAnswer)
        case .links: linkItems
        }
        let sorted = items.sorted { ($0.date, $0.id.uuidString) > ($1.date, $1.id.uuidString) }
        var months: [Month] = []
        for item in sorted {
            let month = calendar.dateInterval(of: .month, for: item.date)?.start ?? item.date
            if months.last?.start == month {
                months[months.count - 1].items.append(item)
            } else {
                months.append(Month(start: month, items: [item]))
            }
        }
        return months
    }

    /// When what the row says happened: sent, for a link that still works; else when it ended.
    static func date(of link: FormLink, state: FormLinkState) -> Date {
        switch state {
        case .created, .copied, .shared: link.createdAt
        case .answered: link.answeredAt ?? link.createdAt
        case .expired: link.expiresAt
        case .ending: link.cancelRequestedAt ?? link.createdAt
        case .ended: link.cancelledAt ?? link.createdAt
        }
    }

    struct Month: Identifiable, Equatable, Sendable {
        let start: Date
        var items: [FormPageItem]
        var id: Date { start }
    }

    private var isAnsweredLink: Bool {
        if case .link(let entry) = kind { entry.state == .answered } else { false }
    }

    private var isNewAnswer: Bool {
        if case .answer(let row) = kind { row.isNew } else { false }
    }
}
