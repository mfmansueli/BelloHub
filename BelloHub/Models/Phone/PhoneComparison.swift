//
//  PhoneComparison.swift
//  BelloHub
//

/// Whether two texts are the same number. Only `same` lets a confirmation pass.
enum PhoneComparison: String, Codable, CaseIterable, Sendable {
    case same
    case different
    case unreadableFirst
    case unreadableSecond
    /// There is no engine, so nothing can be said.
    case engineUnavailable
}
