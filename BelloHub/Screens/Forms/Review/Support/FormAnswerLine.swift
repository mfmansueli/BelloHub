//
//  FormAnswerLine.swift
//  BelloHub
//

import Foundation

/// One question of an answer on its line (D163, F1): what the client answered, what it said before when it changed, and
/// the points it added. Pure; the words come from `FormReviewContent`.
struct FormAnswerLine: Identifiable, Equatable, Sendable {
    /// The question's.
    let id: UUID
    let question: String
    let isOptional: Bool
    /// Nil: not answered.
    let answer: String?
    /// The same question in the answer compared with; nil when it did not ask it.
    let compared: FormReviewContent.ComparedRow?
    /// What it added; nil for nothing, and for a form with several scores, where one number would say too little.
    let points: Int?

    var isChanged: Bool { compared.map { !$0.isSame } ?? false }

    /// The line in the form's order.
    static func make(_ content: FormReviewContent) -> [FormAnswerLine] {
        let compared = Dictionary(
            (content.comparison?.rows ?? []).map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }
        )
        let counted = content.results.count == 1 ? content.results[0].counted : []
        let points = Dictionary(counted.map { ($0.id, $0.points) }, uniquingKeysWith: { first, _ in first })
        return content.answers.map { row in
            FormAnswerLine(
                id: row.id, question: row.question, isOptional: row.isOptional, answer: row.answer,
                compared: compared[row.id], points: points[row.id]
            )
        }
    }

    static func shown(_ lines: [FormAnswerLine], _ shows: FormAnswerShows) -> [FormAnswerLine] {
        shows == .all ? lines : lines.filter(\.isChanged)
    }

    /// The answers that stayed the same: what "only what changed" leaves out. A question the answer before did not
    /// ask is neither.
    static func sameCount(_ lines: [FormAnswerLine]) -> Int {
        lines.count { $0.compared?.isSame == true }
    }

    /// Where "Always remember" stands: under the first answered question not kept yet, so the next step is one tap.
    static func offersRemember(_ lines: [FormAnswerLine], kept: Set<UUID>) -> UUID? {
        let answered = lines.filter { $0.answer != nil }
        return (answered.first { !kept.contains($0.id) } ?? answered.first)?.id
    }
}
