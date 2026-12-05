//
//  VisitReactionDetails.swift
//  BelloHub
//

import Foundation

/// The three short rows under Reaction (board 15): what happened, how strong it was, and whether to follow up, each
/// opening its own list. Which one opens by itself. Pure, so the rule is tested without a screen.
enum VisitReactionDetails {
    /// One row.
    enum Row: Hashable, Sendable {
        case what
        case severity
        case followUp
    }

    /// The first row still empty opens by itself, so she starts where something is missing; nil once what happened
    /// and the severity are both there (Follow up starts on "Tomorrow", so it is never empty).
    static func firstEmpty(what: String, hasSeverity: Bool) -> Row? {
        if TreatmentAnswerFormat.textLines(what).isEmpty { return .what }
        return hasSeverity ? nil : .severity
    }
}
