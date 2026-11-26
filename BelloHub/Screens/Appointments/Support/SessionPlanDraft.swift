//
//  SessionPlanDraft.swift
//  BelloHub
//

import Foundation

/// What the plan form holds while she edits it (4.8).
struct SessionPlanDraft: Equatable, Sendable {
    var serviceID: UUID?
    var name = ""
    /// A starting value for the stepper, not advice: the service's own follow-up interval replaces it when she picks
    /// a service that has one (`SessionPlanViewModel.selectService`).
    var totalSessions = 6
    var intervalWeeks = 4
    var sessionsBefore = 0
    var notes = ""
    var remindToRebook = true

    init() {}

    init(plan: SessionPlan) {
        serviceID = plan.serviceID
        name = plan.name
        totalSessions = plan.totalSessions
        intervalWeeks = plan.intervalWeeks
        sessionsBefore = plan.sessionsBefore ?? 0
        notes = plan.notes ?? ""
        remindToRebook = plan.remindToRebook
    }
}
