//
//  ClientFormAnswers.swift
//  BelloHub
//

import Foundation

/// What one client's record shows about her own forms (FORMS-C, D133), from the answers kept in the vault, the form
/// versions and her links: the History and Documents lines for each answer (with her result once she reviewed it),
/// the "Para ver" items for the answers she has not reviewed, the links still waiting, and the History's changes for
/// the fields she updated from an answer. Pure.
enum ClientFormAnswers {
    /// One line per answer, newest first. The result (her range name, per indicator when there are several) shows
    /// only once she reviewed the answer: before that the line says "To review".
    static func lines(
        _ responses: [FormResponse], version: (_ formID: UUID, _ version: Int) -> CustomForm?,
        rangeName: (_ range: FormRange, _ index: Int) -> String
    ) -> [ClientFormAnswerLine] {
        responses.sorted { ($0.submittedAt, $0.id.uuidString) > ($1.submittedAt, $1.id.uuidString) }
            .compactMap { response in
                guard let form = version(response.formID, response.version) else { return nil }
                return ClientFormAnswerLine(
                    id: response.id, formTitle: form.title, version: response.version, at: response.submittedAt,
                    result: response.isNew ? nil : result(response, form: form, rangeName: rangeName),
                    isReviewed: !response.isNew
                )
            }
    }

    /// Her result in a few words: "Calm skin", or "Hydration: Calm skin · Sensitivity: Low" with several indicators.
    /// Nil for a form without points.
    static func result(
        _ response: FormResponse, form: CustomForm, rangeName: (_ range: FormRange, _ index: Int) -> String
    ) -> String? {
        let score = FormScoring.score(form, answers: response.answers)
        let parts = score.indicators.compactMap { scored -> String? in
            guard let range = scored.range, let index = scored.rangeIndex else { return nil }
            let name = rangeName(range, index)
            guard score.indicators.count > 1, let indicator = form.indicator(scored.indicatorID) else { return name }
            return "\(indicator.name): \(name)"
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// "Para ver": the answers she has not reviewed yet, each opening its review.
    static func news(_ responses: [FormResponse]) -> [ClientNewsItem] {
        responses.filter(\.isNew).map {
            ClientNewsItem(id: $0.id.uuidString, kind: .formAnswer, at: $0.receivedAt, target: .formAnswer(id: $0.id))
        }
    }

    /// The links of this client still waiting for an answer (made or shared, not expired), newest first. An answered
    /// link shows as its answer.
    static func waitingLinks(
        _ links: [FormLink], clientID: UUID, now: Date, title: (FormLink) -> String
    ) -> [ClientFormLinkStatus] {
        statuses(
            links.filter { $0.clientID == clientID && !$0.isPending && FormLinkRules.state(of: $0, now: now).isOpen },
            title: title
        )
    }

    /// What Documents lists under "Waiting" (P6, D230, A23a): the links still waiting, then the ones that expired
    /// lately with nothing back and were not sent again (`FormLinkStatusRules.recentlyExpired`), newest first.
    static func documentLinks(
        _ links: [FormLink], clientID: UUID, now: Date, title: (FormLink) -> String
    ) -> [ClientFormLinkStatus] {
        let expired = statuses(
            FormLinkStatusRules.recentlyExpired(links, clientID: clientID, now: now), title: title
        )
        return waitingLinks(links, clientID: clientID, now: now, title: title) + expired
    }

    private static func statuses(_ links: [FormLink], title: (FormLink) -> String) -> [ClientFormLinkStatus] {
        links.map { link in
            ClientFormLinkStatus(
                id: link.id.uuidString, formTitle: title(link), isShared: link.sharedAt != nil,
                at: link.sharedAt ?? link.createdAt, link: link
            )
        }
        .sorted { ($0.at, $0.id) > ($1.at, $1.id) }
    }

    /// The History's changes: each field she updated from an answer, what it said before and what it says now, the
    /// latest update of a field only. An update of an empty field starts from an empty value (`RecordChangeWording`).
    static func changes(_ responses: [FormResponse]) -> [RecordChange] {
        var latest: [String: RecordChange] = [:]
        for response in responses {
            for update in response.fieldUpdates ?? [] {
                let before = update.before ?? RecordFieldEntry(
                    key: update.after.key, name: update.after.name, kind: update.after.kind, value: ""
                )
                let change = RecordChange(
                    key: update.key, name: update.after.name,
                    from: .init(date: response.submittedAt, entry: before),
                    to: .init(date: update.at, entry: update.after), isFromAnswer: true
                )
                if let kept = latest[update.key], kept.to.date >= update.at { continue }
                latest[update.key] = change
            }
        }
        return latest.values.sorted { ($0.to.date, $0.key) > ($1.to.date, $1.key) }
    }
}
