//
//  PhoneEngineVersions.swift
//  BelloHub
//

/// What answers. The app and the booking site must have the same three.
struct PhoneEngineVersions: Codable, Hashable, Sendable {
    let engine: String
    let metadata: String
    let rules: Int
}
