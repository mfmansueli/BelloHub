//
//  ReadinessServicesWords.swift
//  BelloHub
//

import Foundation

/// What the "Services" row of the readiness list shows (canvas `servicos-editor-2026-12` B2, B4, O4): the count, the
/// one note with the real reason, and the row's status. Pure: `ServicesReadiness` (and through it `GoOnlineMinimums`)
/// decides what is missing; this only picks the words and the chip, so the setup's Ready step and Booking page read
/// the same.
struct ReadinessServicesWords {
    /// "5 services" under the title; nil when there is nothing to count.
    let count: Int?
    let note: LocalizedStringResource?
    /// The note says what blocks (in the rose of a missing item) rather than a neutral next step.
    let noteIsWarning: Bool
    let status: ChecklistRow.Status

    init(services: ServicesReadiness, state: BookingReadiness.State) {
        switch services.wording {
        case .count(let total):
            self.init(count: total, note: nil, warning: false, status: ReadinessChecklist.status(state))
        case .review(let total, _, let waiting):
            // Done (one bookable service is the minimum, D215); the others are a calm review, never a lock.
            let note = LocalizedStringResource(
                "readiness.services.review", defaultValue: "Set \(waiting) more prices whenever you like"
            )
            self.init(count: total, note: note, warning: false, status: ReadinessChecklist.status(state))
        case .setPrices(let total) where state == .nextStep:
            let note = LocalizedStringResource(
                "readiness.services.pricesNext", defaultValue: "Set the prices before going online"
            )
            self.init(count: total, note: note, warning: false, status: .nextStep)
        case .setPrices(let total):
            // "Required" is for what does not exist yet; services that only wait for values carry "No price".
            let note = LocalizedStringResource(
                "readiness.services.setPrices", defaultValue: "Set your services' prices"
            )
            self.init(count: total, note: note, warning: false, status: .missingValue)
        case .noServices:
            let note = LocalizedStringResource(
                "readiness.services.none", defaultValue: "Add a service clients can book"
            )
            self.init(count: nil, note: note, warning: true, status: .missing)
        case .allOff:
            let note = LocalizedStringResource(
                "readiness.services.allOff", defaultValue: "Switch on a service"
            )
            self.init(count: nil, note: note, warning: true, status: .missing)
        case .noTime:
            let note = LocalizedStringResource(
                "readiness.services.noTime", defaultValue: "Set how long a service takes"
            )
            self.init(count: services.active, note: note, warning: true, status: .missing)
        }
    }

    private init(count: Int?, note: LocalizedStringResource?, warning: Bool, status: ChecklistRow.Status) {
        self.count = count
        self.note = note
        noteIsWarning = warning
        self.status = status
    }
}
