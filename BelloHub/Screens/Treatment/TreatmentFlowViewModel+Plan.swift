//
//  TreatmentFlowViewModel+Plan.swift
//  BelloHub
//

import Foundation

/// "Part of a plan" on the visit form (D62-9): which of the client's treatment plans this visit counts for. A booked
/// visit starts in its booking's plan; a visit with no booking starts in the one running plan of its service, shown on
/// the form so she can change it. The link is stored on the record (and on the booking, so both say the same); it is
/// scheduling, not a word of the record, and it never leaves the iPhone.
extension TreatmentFlowViewModel {
    var chosenPlan: SessionPlanChoice? { planChoices.first { $0.id == sessionPlanID } }

    /// Which session of the plan this visit is: its own place when it already counts, else the next one.
    func session(in choice: SessionPlanChoice) -> Int {
        choice.progress.sessionNumber(ofRecord: recordID)
            ?? appointment.flatMap { choice.progress.sessionNumber(ofAppointment: $0.id) }
            ?? choice.nextSession
    }

    /// Called by `load` once the record (if any) is open.
    func loadPlans(records: [TreatmentRecord]) async {
        let stored = savedRecord?.sessionPlanID ?? appointment?.sessionPlanID
        sessionPlanID = stored
        guard let repository, let plans = try? await repository.sessionPlans(for: clientID), !plans.isEmpty else {
            planChoices = []
            return
        }
        let bookings = (try? await repository.appointments(for: clientID)) ?? []
        planChoices = SessionPlanChoice.choices(
            plans: plans, appointments: bookings, marks: records.map(RecordMark.init), keeping: stored,
            calendar: planCalendar
        )
        if savedRecord == nil, stored == nil { sessionPlanID = suggestedPlanID }
    }

    /// Her choice on the form: a plan, or none.
    func selectPlan(_ id: UUID?) {
        sessionPlanID = id
        planChosenByHer = true
        draftChanged()
    }

    /// The visit's booking or service changed before anything was stored: the plan follows, unless she chose one.
    func refreshSuggestedPlan() {
        guard !planChosenByHer, savedRecord == nil else { return }
        sessionPlanID = appointment?.sessionPlanID ?? suggestedPlanID
    }

    /// After the record is stored: the booking says the same plan as its record, so the plan counts the visit once and
    /// the calendar shows the session.
    func linkBookingToPlan() async {
        guard let booking = appointment, booking.sessionPlanID != sessionPlanID, let appointments else { return }
        do {
            appointment = try await appointments.setSessionPlan(id: booking.id, planID: sessionPlanID)
        } catch {
            // W47: the record is saved; only its booking does not count for the plan yet. It used to fail silently.
            toasts.show(TreatmentToast.planLinkFailed, kind: .problem, action: ToastAction(.tryAgain) { [weak self] in
                guard let self else { return }
                Task { await self.linkBookingToPlan() }
            })
        }
    }

    /// The one running plan of this visit's service; nil when there is none or more than one (she chooses).
    private var suggestedPlanID: UUID? {
        guard let serviceID = service?.id else { return nil }
        let matching = planChoices.filter { !$0.plan.isEnded && $0.plan.serviceID == serviceID }
        return matching.count == 1 ? matching.first?.id : nil
    }

    private var planCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }
}
