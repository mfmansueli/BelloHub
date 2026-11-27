//
//  SessionPlanChoice.swift
//  BelloHub
//

import Foundation

/// A treatment plan a visit can be put in, for "Part of a plan" on New appointment and on the visit form (D62-9). One
/// owner for which plans are offered: the client's running plans, newest first, plus the one the visit is already in
/// even when that plan has ended, so a link is never dropped without her choosing.
struct SessionPlanChoice: Identifiable, Equatable, Sendable {
    let plan: SessionPlan
    let progress: SessionPlanProgress

    var id: UUID { plan.id }

    /// The session a new visit in this plan would be: the first with nothing booked, else the next to happen.
    var nextSession: Int {
        progress.sessionToBook ?? progress.currentSessionNumber ?? progress.totalSessions
    }

    static func choices(
        plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark], keeping linkedID: UUID? = nil,
        calendar: Calendar
    ) -> [SessionPlanChoice] {
        plans
            .sorted { ($0.startDate, $0.id.uuidString) > ($1.startDate, $1.id.uuidString) }
            .compactMap { plan -> SessionPlanChoice? in
                let progress = SessionPlanProgress.make(
                    plan: plan, appointments: appointments, marks: marks, calendar: calendar
                )
                let isRunning = SessionPlanStatus.of(plan, progress: progress).isActive
                guard isRunning || plan.id == linkedID else { return nil }
                return SessionPlanChoice(plan: plan, progress: progress)
            }
    }
}
