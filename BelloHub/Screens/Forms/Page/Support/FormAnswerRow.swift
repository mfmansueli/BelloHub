//
//  FormAnswerRow.swift
//  BelloHub
//

import Foundation

/// One answer in a form's list: who, when, on which version, and the points of each indicator. No IO.
struct FormAnswerRow: Identifiable, Hashable, Sendable {
    struct Points: Hashable, Sendable {
        let points: Int
        let maxPoints: Int
    }

    let id: UUID
    let clientID: UUID
    /// Nil when the client is no longer on this iPhone.
    let clientName: String?
    let date: Date
    let version: Int
    /// Each indicator's, in the form's order; empty without points or without the version's questions.
    let points: [Points]
    let isNew: Bool

    static func make(_ response: FormResponse, clientName: String?, form: CustomForm?) -> FormAnswerRow {
        let score = form.flatMap { $0.scoresPoints ? FormScoring.score($0, answers: response.answers) : nil }
        return FormAnswerRow(
            id: response.id, clientID: response.clientID, clientName: clientName, date: response.submittedAt,
            version: response.version,
            points: (score?.indicators ?? []).map { Points(points: $0.points, maxPoints: $0.maxPoints) },
            isNew: response.isNew
        )
    }
}
