//
//  NewAppointmentViewModel+Plan.swift
//  BelloHub
//

import Foundation

/// "Part of a plan" (D62-9): the client's running treatment plans, the one this visit is a session of, and the service
/// that follows from choosing one. Only the visit's link is stored; the plan itself is not touched by booking.
extension NewAppointmentViewModel {
    var chosenPlan: SessionPlanChoice? { planChoices.first { $0.id == sessionPlanID } }

    /// The plan the booking is stored with: only one of the client's running plans.
    var chosenPlanID: UUID? { chosenPlan?.id }

    /// Reads the chosen client's plans and where she is in each. A plan that cannot be read hides the section; the
    /// booking itself never depends on it.
    func loadPlans() async {
        guard let clientID, let repository = vault.repository else {
            planChoices = []
            return
        }
        let plans = (try? await repository.sessionPlans(for: clientID)) ?? []
        guard !plans.isEmpty else {
            planChoices = []
            sessionPlanID = nil
            return
        }
        let appointments = (try? await repository.appointments(for: clientID)) ?? context.clientAppointments
        let marks = ((try? await repository.recordMarks()) ?? []).filter { $0.clientID == clientID }
        planChoices = SessionPlanChoice.choices(
            plans: plans, appointments: appointments, marks: marks, calendar: days.calendar
        )
        if chosenPlan == nil { sessionPlanID = nil }
        if let plan = chosenPlan?.plan { useService(of: plan) }
    }

    /// She chose a plan (or none). A plan's service becomes the visit's when it is still offered; she can change it.
    func selectPlan(_ id: UUID?) {
        sessionPlanID = id
        if let plan = chosenPlan?.plan { useService(of: plan) }
    }

    private func useService(of plan: SessionPlan) {
        guard let serviceID = plan.serviceID, services.contains(where: { $0.id == serviceID }) else { return }
        selectService(serviceID)
    }
}
