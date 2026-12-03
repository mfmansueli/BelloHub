//
//  PhoneFixture.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// One row of the shared telephone fixtures (web/phone-engine/fixtures/types.ts). Which fields are there depends on the
/// kind of row.
struct PhoneFixture: Decodable, Sendable {
    let id: String
    let kind: String
    let purpose: PhonePurpose

    // identity and plan
    let input: String?
    let region: String?
    let ok: Bool?
    let e164: String?
    let reason: String?
    let numberKind: String?
    let national: String?
    let international: String?
    /// In an editing row it is the country before the edit.
    let country: String?

    // equal: each is a text and its country
    let first: [String?]?
    let second: [String?]?
    let result: PhoneComparison?

    // structure
    let value: String?

    // asYouType: what was typed, and what the field shows then
    let steps: [[String]]?

    // editing
    let before: String?
    let action: String?
    let replacement: String?
    let chosen: Bool?
    let suggested: String?
    let after: String?
    let countryAfter: String?
    let chosenAfter: Bool?
    let isInternational: Bool?

    private enum CodingKeys: String, CodingKey {
        case id, kind, purpose, input, region, ok, e164, reason, numberKind, national, international, country
        case first = "a"
        case second = "b"
        case result, value, steps, before, action, replacement, chosen, suggested, after, countryAfter, chosenAfter
        case isInternational
    }
}
