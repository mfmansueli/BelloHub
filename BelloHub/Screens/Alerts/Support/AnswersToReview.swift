//
//  AnswersToReview.swift
//  BelloHub
//

import Foundation

/// Alerts' "Answers to review" (P6, D231, canvas F12): what her clients answered and she has not opened yet, newest
/// first: the answers to her own forms, the health forms that came by link and were filed into a record, and the
/// consents signed by link (D231). Opening one reviews it (`FormReviewRules.opened`; a health form is marked seen as
/// its answers open, a consent as its signed copy opens), so the list empties as she goes; there is no filter and no
/// "mark all". Pure.
struct AnswersToReview: Equatable, Sendable {
    struct Item: Identifiable, Equatable, Sendable {
        let opens: AnswerToReviewTarget
        let clientID: UUID
        /// Nil when the client is no longer in her lists.
        let clientName: String?
        /// Her form's title, or the consent's label; nil for a health form (the row says "Health form"), a form no longer
        /// on this iPhone or a consent with no label (the row says its kind).
        let formTitle: String?
        let receivedAt: Date

        var id: String {
            switch opens {
            case .answer(let responseID): responseID.uuidString
            case .healthForm(let itemID, _): "health.\(itemID)"
            case .consent(let consentID, _): "consent.\(consentID.uuidString)"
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
        _ responses: [FormResponse], healthForms: [HealthFormImport] = [], consents: [ConsentToReview] = [],
        clientNames: [UUID: String], formTitle: (UUID) -> String?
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
        let signed = consents.map { consent in
            Item(
                opens: .consent(consentID: consent.id, kind: consent.kind), clientID: consent.clientID,
                clientName: clientNames[consent.clientID], formTitle: label(consent), receivedAt: consent.receivedAt
            )
        }
        return AnswersToReview(
            items: (answers + forms + signed).sorted { ($0.receivedAt, $0.id) > ($1.receivedAt, $1.id) }
        )
    }

    private static func label(_ consent: ConsentToReview) -> String? {
        let label = (consent.label ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        return label.isEmpty ? nil : label
    }
}
