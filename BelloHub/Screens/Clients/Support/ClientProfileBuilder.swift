//
//  ClientProfileBuilder.swift
//  BelloHub
//

import Foundation

/// Builds the profile of one client. The numbers come from their owners: `HabitsCalculator` for the habits and
/// `SessionPlanProgress` for the plan; this only picks which appointment is "last" and "next".
enum ClientProfileBuilder {
    /// What the vault holds about one client.
    struct Input: Sendable {
        let client: Client
        var appointments: [Appointment] = []
        var plans: [SessionPlan] = []
        /// Her records reduced to their links: visits recorded for a plan count in it.
        var marks: [RecordMark] = []
        var forms: [HealthForm] = []
        var consents: [ConsentRecord] = []
        var checkins: [ClientCheckin] = []
        var files: [ClientFile] = []
    }

    static func make(_ input: Input, now: Date, calendar: Calendar) -> ClientProfileSnapshot {
        let client = input.client
        let own = input.appointments.filter { $0.clientID == client.id }
        return ClientProfileSnapshot(
            client: client,
            habits: HabitsCalculator.habits(
                for: client.id, appointments: own, written: input.marks, now: now, calendar: calendar
            ),
            lastVisit: own.filter { $0.status == .completed }.max { $0.startsAt < $1.startsAt },
            nextAppointment: own.filter { $0.status.holdsTime && $0.startsAt >= now }.min { $0.startsAt < $1.startsAt },
            todayAppointment: own
                .filter {
                    ($0.status.holdsTime || $0.status == .completed) && calendar.isDate($0.startsAt, inSameDayAs: now)
                }
                .min { $0.startsAt < $1.startsAt },
            plans: plans(input.plans, appointments: own, marks: input.marks, calendar: calendar),
            consents: input.consents.sorted { $0.effectiveDate > $1.effectiveDate },
            forms: input.forms.sorted { ($0.signedAt ?? .distantPast) > ($1.signedAt ?? .distantPast) },
            checkins: input.checkins.sorted { ($0.sentAt, $0.id.uuidString) > ($1.sentAt, $1.id.uuidString) },
            files: input.files.sorted { ($0.createdAt, $0.id.uuidString) > ($1.createdAt, $1.id.uuidString) }
        )
    }

    /// Every plan with its progress and status, the most recently started first.
    private static func plans(
        _ plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark], calendar: Calendar
    ) -> [ClientProfileSnapshot.PlanEntry] {
        plans
            .sorted { ($0.startDate, $0.id.uuidString) > ($1.startDate, $1.id.uuidString) }
            .map { plan in
                let progress = SessionPlanProgress.make(
                    plan: plan, appointments: appointments, marks: marks, calendar: calendar
                )
                return ClientProfileSnapshot.PlanEntry(
                    plan: plan, progress: progress, status: SessionPlanStatus.of(plan, progress: progress)
                )
            }
    }
}
