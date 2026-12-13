//
//  HealthFormsToUpdate.swift
//  BelloHub
//

import Foundation

/// "To update" in the health form's Usage (A19-detalhe, #32, D309): how many clients' last health form, answered or on
/// paper, is older than "Ask again every" (D246). A client with no dated form is not counted: there is nothing to
/// update, only one to ask for. Pure.
enum HealthFormsToUpdate {
    struct Client: Sendable {
        let forms: [HealthForm]
        let papers: [ConsentRecord]
    }

    static func count(_ clients: [Client], months: Int, now: Date, calendar: Calendar) -> Int {
        clients.count { client in
            let last = HealthFormTemplateRules.lastHealthFormDate(forms: client.forms, records: client.papers)
            return HealthFormTemplateRules.reviewStatus(
                signedAt: last, months: months, now: now, calendar: calendar
            ).isDue
        }
    }
}
