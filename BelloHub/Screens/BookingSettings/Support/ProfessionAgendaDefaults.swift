//
//  ProfessionAgendaDefaults.swift
//  BelloHub
//

import Foundation

/// The agenda settings that suit a profession's routine (routine item 10): time between clients, the slot interval
/// and "Keep my day compact". Offered on Booking page as "Suggested for <profession>" with a "Use these" button; it
/// never changes anything by itself. Values are judgement from how each trade books (short barber visits on a 15-minute
/// grid with little reset time; lash, massage and braiding rooms need a fuller reset and book on the half hour; a
/// tattoo station needs the longest clean-up), not data from the catalogs, which only know services and their minutes.
struct ProfessionAgendaDefaults: Equatable, Sendable {
    let bufferMinutes: Int
    let slotStepMinutes: Int
    let compactDay: Bool

    /// Time between clients comes from `TimeBetweenClients`, the one owner of that rule (30 minutes when she visits
    /// clients at home).
    static func defaults(for profession: ProfessionID, mode: WorkplaceMode? = nil) -> ProfessionAgendaDefaults {
        let buffer = TimeBetweenClients.suggestedMinutes(profession: profession, mode: mode)
        let step = switch profession {
        case .esthetician, .hair, .nail, .barber, .waxing, .injectables, .footcare: 15
        case .lash, .makeup, .tattoo, .massage, .braids: 30
        case .other: FreeSlotsRequest.defaultStepMinutes
        }
        return ProfessionAgendaDefaults(bufferMinutes: buffer, slotStepMinutes: step, compactDay: true)
    }

    /// The suggestion for her first profession and where she sees clients, or nil when she has no profession.
    static func suggestion(
        for professions: [ProfessionID], mode: WorkplaceMode? = nil
    ) -> (profession: ProfessionID, defaults: Self)? {
        guard let first = professions.first else { return nil }
        return (first, defaults(for: first, mode: mode))
    }

    /// Whether her settings already are these values.
    func matches(_ settings: AvailabilitySettings) -> Bool {
        settings.bufferMinutes == bufferMinutes && settings.effectiveSlotStep == slotStepMinutes
            && settings.keepsDayCompact == compactDay
    }

    /// Her settings with these three values; hours, breaks, notice and window stay hers.
    func applied(to settings: AvailabilitySettings) -> AvailabilitySettings {
        var updated = settings
        updated.bufferMinutes = bufferMinutes
        updated.slotStepMinutes = slotStepMinutes
        updated.compactDay = compactDay
        return updated
    }
}
