//
//  BusinessTimeZones.swift
//  BelloHub
//

import Foundation

/// The time zones her business can be in (D215): only the zones of her business country, never the iPhone's. The
/// agenda, the reminders and the booking page read the business zone, so it is chosen by her, from her country's
/// list, in the setup's place step and in Language and region. Pure, one owner for both screens.
enum BusinessTimeZones {
    /// Her country's zones, in the preset's order. The saved zone is added at the end only when the country does not
    /// list it, so the row never shows a choice that is not on offer; it disappears once she picks one of the list.
    static func options(current: String, preset: RegionPreset?) -> [String] {
        var seen: [String] = []
        for id in (preset?.timeZones ?? []) + [current] where !seen.contains(id) && TimeZone(identifier: id) != nil {
            seen.append(id)
        }
        return seen
    }

    /// The zone she picked, when it is one of her country's options; nil leaves the business zone as it is.
    static func choosing(_ identifier: String, current: String, preset: RegionPreset?) -> String? {
        options(current: current, preset: preset).contains(identifier) ? identifier : nil
    }
}
