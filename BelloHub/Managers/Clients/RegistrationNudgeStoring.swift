//
//  RegistrationNudgeStoring.swift
//  BelloHub
//

import Foundation

/// Where Home's free-registration card remembers that she put it away (FT-12, `RegistrationNudge.Dismissal`).
/// Counts, dates and the server ids of the held requests the card counted (D61), never a name or a phone.
protocol RegistrationNudgeStoring: Sendable {
    func load() -> [RegistrationNudge.Dismissal]
    func save(_ dismissals: [RegistrationNudge.Dismissal])
}
