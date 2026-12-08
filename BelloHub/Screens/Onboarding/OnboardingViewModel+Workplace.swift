//
//  OnboardingViewModel+Workplace.swift
//  BelloHub
//

import Foundation

/// "Where do you see clients?" (D115): her business country and time zone (D215), her place, home visits or both;
/// the address of her place and the area she covers. All optional: Continue always works, and Booking page has the
/// same choices later.
extension OnboardingViewModel {
    var workplaceMode: WorkplaceMode { WorkplaceMode.resolved(draft.workplaceMode) }

    /// Her country's zones only (D215): the agenda, the reminders and the booking page read the one she keeps.
    var timeZoneOptions: [String] {
        BusinessTimeZones.options(current: draft.timeZoneID, preset: region)
    }

    /// A zone outside her country's list is ignored.
    func setTimeZone(_ identifier: String) {
        guard let zone = BusinessTimeZones.choosing(identifier, current: draft.timeZoneID, preset: region)
        else { return }
        updateDraft { $0.timeZoneID = zone }
    }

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
