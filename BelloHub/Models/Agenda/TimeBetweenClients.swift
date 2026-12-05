//
//  TimeBetweenClients.swift
//  BelloHub
//

import Foundation

/// The one rule for the suggested "time between clients" (w5-onb contract, D115): a professional who visits clients at
/// home (only, or as well as her own place) needs the trip between them, so 30 minutes; otherwise her profession's
/// routine (short barber visits need little reset, a tattoo station the longest clean-up); with no profession yet, the
/// app's standard. Pure. The starter week and Booking page's "Suggested for …" both ask it, and neither clears the
/// "suggested hours" flag: a suggestion is not her choice.
enum TimeBetweenClients {
    /// Travel between two home visits, in minutes.
    static let travelMinutes = 30

    static func suggestedMinutes(profession: ProfessionID?, mode: WorkplaceMode?) -> Int {
        if WorkplaceMode.resolved(mode).visitsHomes { return travelMinutes }
        guard let profession else { return AvailabilitySettings.defaultBufferMinutes }
        return minutes(for: profession)
    }

    /// Judgement from how each trade books (`ProfessionAgendaDefaults` has the rest of the routine).
    private static func minutes(for profession: ProfessionID) -> Int {
        switch profession {
        case .esthetician, .lash, .makeup, .massage, .braids, .injectables, .footcare: 15
        case .hair, .nail, .waxing: 10
        case .tattoo: 30
        case .barber: 5
        case .other: AvailabilitySettings.defaultBufferMinutes
        }
    }
}
