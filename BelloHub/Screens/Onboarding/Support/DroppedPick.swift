//
//  DroppedPick.swift
//  BelloHub
//

/// A suggestion she had chosen that her new country does not offer: chosen again if she moves to one that does, and
/// named on the Services step until then.
struct DroppedPick: Equatable, Codable, Sendable {
    let key: String
    /// As she saw it.
    let name: String
}
