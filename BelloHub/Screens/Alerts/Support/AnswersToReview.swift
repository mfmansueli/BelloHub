//
//  AnswersToReview.swift
//  BelloHub
//

import Foundation

/// Alerts' "Answers to review" (P6, D231, canvas F12): the answers to her own forms she has not opened yet, newest
/// first. Opening one reviews it (`FormReviewRules.opened`), so the list empties as she goes; there is no filter and
/// no "mark all". A health form a client sent keeps its own row in "From your clients" (D173). Pure.
struct AnswersToReview: Equatable, Sendable {
    struct Item: Identifiable, Equatable, Sendable {
        /// The answer's id.
        let id: UUID
        let clientID: UUID
        /// Nil when the client is no longer in her lists.
        let clientName: String?
        /// Nil when the form is no longer on this iPhone.
        let formTitle: String?
        let receivedAt: Date
    }

    let items: [Item]

    var isEmpty: Bool { items.isEmpty }

    static let empty = AnswersToReview(items: [])

    static func make(
        _ responses: [FormResponse], clientNames: [UUID: String], formTitle: (UUID) -> String?
    ) -> AnswersToReview {
        let items = responses.filter(\.isNew).map { response in
            Item(
                id: response.id, clientID: response.clientID, clientName: clientNames[response.clientID],
                formTitle: formTitle(response.formID), receivedAt: response.receivedAt
            )
        }
        return AnswersToReview(
            items: items.sorted { ($0.receivedAt, $0.id.uuidString) > ($1.receivedAt, $1.id.uuidString) }
        )
    }
}
