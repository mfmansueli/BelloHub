//
//  HealthFormRequestRule.swift
//  BelloHub
//

import Foundation

/// When a visit offers "Send health form" (D62-6, WORK-15 first part): she has no health form for the client, or it is
/// time to ask again, and the visit is still ahead (the form is filled in before it). Whether a link can be made is
/// the server's answer, given honestly in the message sheet. Pure: `now` is a parameter.
enum HealthFormRequestRule {
    static func offers(checklist: PreVisitChecklist, appointment: Appointment, now: Date) -> Bool {
        guard appointment.status.holdsTime, appointment.endsAt > now else { return false }
        return checklist.healthFormSignedAt == nil || checklist.healthFormReviewDue
    }
}
