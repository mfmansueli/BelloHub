//
//  OnboardingViewModel+Workplace.swift
//  BelloHub
//

import Foundation

/// "Where do you see clients?" (D115): her place, home visits or both; the address of her place and the area she
/// covers. All optional: Continue always works, and Booking page has the same choices later.
extension OnboardingViewModel {
    var workplaceMode: WorkplaceMode { WorkplaceMode.resolved(draft.workplaceMode) }

    func setWorkplaceMode(_ mode: WorkplaceMode) {
        updateDraft { $0.workplaceMode = mode }
    }

    /// Cut at the page's limit as she types: the field never holds more than the page shows.
    func setServiceArea(_ text: String) {
        updateDraft { $0.serviceArea = String(text.prefix(BookingSetup.serviceAreaLimit)) }
    }

    /// The address she picked in the search; nil removes it.
    func setLocation(_ location: BusinessLocation?) {
        updateDraft { $0.location = location }
    }
}
