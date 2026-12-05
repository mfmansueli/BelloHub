//
//  NewAppointmentViewModel+Length.swift
//  BelloHub
//

import Foundation

/// What the chosen service adds up to: its options (D183), the add-ons that show with it (D190) and the visit's length.
extension NewAppointmentViewModel {
    /// The options of the chosen service she picked (D183), in her order; empty for a plain service.
    var chosenOptions: [ServiceOption] {
        selectedService.map { ServiceOptionRules.chosen(optionIDs, of: $0) } ?? []
    }
    /// Whether the chosen service still needs its options (a service with options asks for them, D183).
    var needsOptions: Bool {
        selectedService.map { !ServiceOptionRules.isValidChoice(optionIDs, for: $0) } ?? false
    }

    /// The add-ons that show with the chosen service (D190, "Shows with").
    var offeredAddOns: [AddOn] { AddOnShowsWith.offered(addOns, with: selectedService) }

    var chosenAddOns: [AddOn] { offeredAddOns.filter { addOnIDs.contains($0.id) } }

    var totalMinutes: Int {
        guard let service = selectedService else { return 0 }
        return VisitDuration.totalMinutes(
            serviceMinutes: service.durationMinutes, optionMinutes: chosenOptions.map(\.minutes),
            addOnMinutes: chosenAddOns.map(\.minutes), guests: guestNames.count
        )
    }

    var endsAt: Date? {
        start.map { $0.addingTimeInterval(TimeInterval(totalMinutes * 60)) }
    }

    var exceedsMaximumDuration: Bool { VisitDuration.exceedsMaximum(totalMinutes) }
}
