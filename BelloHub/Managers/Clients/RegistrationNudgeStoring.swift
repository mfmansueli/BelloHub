//
//  RegistrationNudgeStoring.swift
//  BelloHub
//

import Foundation

/// Where Home's free-registration card remembers that she put it away (FT-12, `RegistrationNudge.Dismissal`).
/// Counts and dates only, never a client.
protocol RegistrationNudgeStoring: Sendable {
    func load() -> [RegistrationNudge.Dismissal]
    func save(_ dismissals: [RegistrationNudge.Dismissal])
}
