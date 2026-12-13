//
//  BeforeVisitCardRules.swift
//  BelloHub
//

import Foundation

/// The one owner of what "Before you start" asks for (F13, CV-AN1-AN3, CV-R6): the health form's row and its pair of
/// steps, which consents get a row, and when the card says only the calm "up to date" line. The health form is one row
/// with its state and its steps everywhere: "Send" or "Fill in here" while it is missing, "Ask by link" or "Update
/// here" once it is due (D246, D252); one word, "update", for that state (`beforeVisit.health.timeToUpdate`). What is
/// done leaves the card (D247). Pure.
enum BeforeVisitCardRules {
    /// The steps of the health form's row.
    enum HealthSteps: Equatable, Sendable {
        /// Not answered yet: send the link, or hand her the iPhone.
        case sendOrFillHere
        /// Due for an update: ask by link, or update on this iPhone with her last answers.
        case askOrUpdateHere
    }

    /// Nil when the health form needs nothing, or the card does not show it.
    static func healthSteps(_ health: BeforeVisitCare.Health, showsHealth: Bool) -> HealthSteps? {
        guard showsHealth else { return nil }
        switch health {
        case .missing: return .sendOrFillHere
        case .update: return .askOrUpdateHere
        case .current: return nil
        }
    }

    /// Something of the paperwork or the checks asks for her.
    static func asksSomething(care: BeforeVisitCare, checks: [BeforeVisitCheck], showsHealth: Bool) -> Bool {
        healthSteps(care.health, showsHealth: showsHealth) != nil || !care.actionable.isEmpty || !checks.isEmpty
    }

    /// CV-AN3: nothing is missing, so one calm line says the health form and the consent are in order.
    static func isUpToDate(care: BeforeVisitCare, checks: [BeforeVisitCheck], showsHealth: Bool) -> Bool {
        !asksSomething(care: care, checks: checks, showsHealth: showsHealth)
    }
}
