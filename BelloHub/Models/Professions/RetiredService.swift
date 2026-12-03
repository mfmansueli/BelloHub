//
//  RetiredService.swift
//  BelloHub
//

/// A suggestion of an earlier version that no list has any more. Its key is never used for something else; it is kept
/// so a setup started before the update still shows what she had chosen.
struct RetiredService: Equatable, Codable, Sendable {
    let profession: ProfessionID
    let minutes: Int
    let followUpWeeks: Int?
    let photos: Bool
}
