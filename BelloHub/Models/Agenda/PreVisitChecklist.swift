//
//  PreVisitChecklist.swift
//  BelloHub
//

import Foundation

/// Everything the professional glances at before she starts a visit (3.2 and 3.3), derived from what the vault holds
/// about the client. Pure: the ViewModel reads the vault and hands the values in. It informs and never blocks (D16).
struct PreVisitChecklist: Equatable, Sendable {
    /// What the vault holds, read for one visit.
    struct Input: Sendable {
        let client: Client
        let appointment: Appointment
        var service: Service?
        var forms: [HealthForm] = []
        var consents: [ConsentRecord] = []
        var patchTests: [PatchTest] = []
        var catalog: HealthFormCatalog?
        var plans: [SessionPlan] = []
        var appointments: [Appointment] = []
        /// The client's records reduced to their links, for the visits she recorded for a plan.
        var marks: [RecordMark] = []
        /// "Ask again every N months", the professional's setting.
        var reviewMonths = HealthFormTemplateRules.defaultReviewMonths
        /// When each consent link still waiting for the client's signature was sent (consents by link, F6).
        var consentLinksWaiting: [Date] = []
        /// Every stored version of her own forms, for the consents before the visit (P8, F13).
        var customForms: [CustomForm] = []
    }

    struct Plan: Equatable, Sendable {
        let planID: UUID
        let name: String
        let intervalWeeks: Int
        let progress: SessionPlanProgress
        /// This visit is a session of the plan (it was booked into it).
        let isThisVisitsPlan: Bool
        /// Which session this visit is, when it is one of the plan's and counts in it.
        let thisVisitsSession: Int?
    }

    let contraindications: ContraindicationStatus
    let patchTest: PatchTestStatus
    /// When the client last gave her health history (a signed paper form or an older answered one); nil when never.
    let healthFormSignedAt: Date?
    /// The form is older than "ask again every N months".
    let healthFormReviewDue: Bool
    /// Signed, waiting for a signature or none (D188). Health forms count under `healthFormSignedAt`, not here.
    let consentStatus: ConsentStatus
    /// When the latest consent record she marked signed is dated; nil when none is signed (D55).
    var consentSignedAt: Date? { consentStatus.signedAt }
    /// The plan this visit belongs to, or the client's plan in progress.
    let plan: Plan?
    /// Her latest completed visit before this one.
    let lastVisit: Appointment?
    /// The service's "Remind me to take before and after photos" is on (WORK-17): her own reminder, said in Before you
    /// start.
    let remindsPhotos: Bool
    /// The health form and the consents worth her attention before this visit (P8, F13, F15a, F15b).
    var care = BeforeVisitCare.empty

    static func make(_ input: Input, now: Date, calendar: Calendar) -> PreVisitChecklist {
        let form = HealthFormTemplateRules.latestForm(in: input.forms)
        let signed = HealthFormTemplateRules.lastHealthFormDate(forms: input.forms, records: input.consents)
        let own = input.appointments.filter { $0.clientID == input.client.id }
        return PreVisitChecklist(
            contraindications: ContraindicationStatus.make(service: input.service, form: form, catalog: input.catalog),
            patchTest: PatchTestStatus.make(service: input.service, patchTests: input.patchTests, now: now),
            healthFormSignedAt: signed,
            healthFormReviewDue: HealthFormTemplateRules.suggestsUpdate(
                signedAt: signed, months: input.reviewMonths, now: now, calendar: calendar
            ),
            consentStatus: ConsentStatus.make(consents: input.consents, waitingLinks: input.consentLinksWaiting),
            plan: plan(
                for: input.appointment, plans: input.plans, appointments: own, marks: input.marks, calendar: calendar
            ),
            lastVisit: BeforeVisitSummary.lastBooking(
                of: input.client.id, before: input.appointment.startsAt, in: own
            ),
            remindsPhotos: input.service?.remindBeforeAfterPhotos ?? false,
            care: BeforeVisitCare.make(
                BeforeVisitCare.Input(
                    service: input.service, versions: input.customForms, records: input.consents,
                    healthAnsweredAt: signed, reviewMonths: input.reviewMonths
                ), now: now, calendar: calendar
            )
        )
    }

    /// The plan the visit is booked into, otherwise the most recently started one that still runs.
    private static func plan(
        for appointment: Appointment, plans: [SessionPlan], appointments: [Appointment], marks: [RecordMark],
        calendar: Calendar
    ) -> Plan? {
        let linked = appointment.sessionPlanID.flatMap { id in plans.first { $0.id == id } }
        let chosen = linked ?? SessionPlanChoice.choices(
            plans: plans, appointments: appointments, marks: marks, calendar: calendar
        ).first?.plan
        return chosen.map {
            let progress = SessionPlanProgress.make(
                plan: $0, appointments: appointments, marks: marks, calendar: calendar
            )
            return Plan(
                planID: $0.id, name: $0.title, intervalWeeks: $0.intervalWeeks, progress: progress,
                isThisVisitsPlan: linked != nil,
                thisVisitsSession: progress.sessionNumber(ofAppointment: appointment.id)
            )
        }
    }
}
