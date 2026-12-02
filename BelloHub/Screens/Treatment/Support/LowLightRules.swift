//
//  LowLightRules.swift
//  BelloHub
//

/// When the camera says there is too little light (D143g): only while it lasts. Two limits with room between them, so
/// the notice does not blink when the light sits at the edge. The values are exposure values at ISO 100: a lit
/// treatment room is about 6 to 8, a dim living room in the evening about 4.
enum LowLightRules {
    /// Darker than this, the notice shows.
    static let enters = 3.5
    /// Brighter than this, it goes.
    static let leaves = 4.5

    static func isLow(brightness: Double?, wasLow: Bool) -> Bool {
        guard let brightness else { return wasLow }
        return brightness < (wasLow ? leaves : enters)
    }
}
