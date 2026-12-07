//
//  ClientProfileSnapshot.swift
//  BelloHub
//

import Foundation

/// A client's profile as the screen shows it, computed once per change of the vault.
struct ClientProfileSnapshot: Equatable, Sendable {
    /// One of her treatment plans, with where the client is in it.
    struct PlanEntry: Equatable, Sendable, Identifiable {
        let plan: SessionPlan
        let progress: SessionPlanProgress
        let status: SessionPlanStatus

        var id: UUID { plan.id }
    }

    let client: Client
    let habits: ClientHabits
    let lastVisit: Appointment?
    let nextAppointment: Appointment?
    /// Her visit today, booked, under way or just done: the day the record's next step is to write it (CLI-20).
    var todayAppointment: Appointment?
    /// Her treatment plans, the most recently started first.
    var plans: [PlanEntry] = []
    /// Her consent notes and health forms, newest first, for the record's "Documents" section.
    var consents: [ConsentRecord] = []
    var forms: [HealthForm] = []
    /// What the client sent through check-ins and she kept (FT-10), newest first.
    var checkins: [ClientCheckin] = []
    /// Her files, kept and sent by the client (D188), newest first: History says when the client sent some.
    var files: [ClientFile] = []

    /// The plans shown as cards: running, or with every session done and not yet marked finished.
    var currentPlans: [PlanEntry] { plans.filter { $0.status == .active || $0.status == .allDone } }

    /// Finished and stopped plans, kept behind "Past plans".
    var pastPlans: [PlanEntry] { plans.filter { $0.status == .finished || $0.status == .stopped } }

    /// The plan in progress, for the places that show one.
    var plan: PlanEntry? { plans.first { $0.status == .active } }
}
