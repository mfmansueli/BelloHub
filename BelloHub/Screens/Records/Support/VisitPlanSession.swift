//
//  VisitPlanSession.swift
//  BelloHub
//

import Foundation

/// Which session of a treatment plan one visit is, for its details (D62-9): the plan its record (or its booking) is
/// linked to, and its place among the plan's sessions. Pure.
struct VisitPlanSession: Equatable, Sendable {
    let planID: UUID
    let clientID: UUID
    let title: String
    /// Nil when the visit does not count in the plan's sessions (a draft, or more visits than sessions).
    let session: Int?
    let totalSessions: Int

    /// `appointments` are the client's: the record's own booking is read among them.
    static func make(
        record: TreatmentRecord, plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark],
        calendar: Calendar
    ) -> VisitPlanSession? {
        let appointment = record.appointmentID.flatMap { id in appointments.first { $0.id == id } }
        guard let planID = record.sessionPlanID ?? appointment?.sessionPlanID,
              let plan = plans.first(where: { $0.id == planID }) else { return nil }
        let progress = SessionPlanProgress.make(
            plan: plan, appointments: appointments, marks: marks, calendar: calendar
        )
        let session = progress.sessionNumber(ofRecord: record.id)
            ?? record.appointmentID.flatMap { progress.sessionNumber(ofAppointment: $0) }
        return VisitPlanSession(
            planID: plan.id, clientID: plan.clientID, title: plan.title, session: session,
            totalSessions: progress.totalSessions
        )
    }
}
