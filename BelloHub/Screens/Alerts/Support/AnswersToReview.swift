//
//  AnswersToReview.swift
//  BelloHub
//

import Foundation

/// Alerts' "Answers to review" (P6, D231, canvas F12): what her clients answered and she has not opened yet, newest
/// first: the answers to her own forms and the health forms that came by link and were filed into a record. Opening
/// one reviews it (`FormReviewRules.opened`; a health form is marked seen as its answers open), so the list empties as
/// she goes; there is no filter and no "mark all". Pure.
struct AnswersToReview: Equatable, Sendable {
    struct Item: Identifiable, Equatable, Sendable {
        let opens: AnswerToReviewTarget
        let clientID: UUID
        /// Nil when the client is no longer in her lists.
        let clientName: String?
        /// Her form's title; nil for a health form (the row says "Health form") or a form no longer on this iPhone.
        let formTitle: String?
        let receivedAt: Date

        var id: String {
            switch opens {
            case .answer(let responseID): responseID.uuidString
            case .healthForm(let itemID, _): "health.\(itemID)"
            }
        }

        var isHealthForm: Bool {
            if case .healthForm = opens { true } else { false }
        }
    }

    let items: [Item]

    var isEmpty: Bool { items.isEmpty }

    static let empty = AnswersToReview(items: [])

    static func make(
        _ responses: [FormResponse], healthForms: [HealthFormImport] = [], clientNames: [UUID: String],
        formTitle: (UUID) -> String?
    ) -> AnswersToReview {
        let answers = responses.filter(\.isNew).map { response in
            Item(
                opens: .answer(responseID: response.id), clientID: response.clientID,
                clientName: clientNames[response.clientID], formTitle: formTitle(response.formID),
                receivedAt: response.receivedAt
            )
        }
        let forms = healthForms.map { form in
            Item(
                opens: .healthForm(itemID: form.id, formID: form.formID), clientID: form.clientID,
                clientName: clientNames[form.clientID], formTitle: nil, receivedAt: form.at
            )
        }
        return AnswersToReview(
            items: (answers + forms).sorted { ($0.receivedAt, $0.id) > ($1.receivedAt, $1.id) }
        )
    }
}
