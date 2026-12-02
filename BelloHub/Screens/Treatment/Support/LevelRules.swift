//
//  LevelRules.swift
//  BelloHub
//

/// The level line of the camera (D143g): yellow while the iPhone is straight, turned with the lean otherwise, and not
/// drawn when it leans so much (or points so far down) that she is clearly not trying to level it. Two limits, a tight
/// one to become level and a wider one to stop, so the line does not flicker at the edge.
enum LevelRules {
    enum State: Equatable {
        case hidden
        /// The line's angle on the screen, in degrees.
        case tilted(Double)
        case level
    }

    /// Straight within this many degrees.
    static let enters = 1.0
    /// No longer straight past this many.
    static let leaves = 2.0
    /// Past this many the line is not drawn.
    static let shows = 20.0

    static func state(roll: Double?, previous: State) -> State {
        guard let roll, abs(roll) <= shows else { return .hidden }
        let limit = previous == .level ? leaves : enters
        // The line stays flat in the room, so on the screen it turns against the lean.
        return abs(roll) <= limit ? .level : .tilted(-roll)
    }
}
