//
//  PhoneNumberKind.swift
//  BelloHub
//

/// The kind of line a number is of. It only says which numbers the country gives to what: never proof of a phone.
enum PhoneNumberKind: String, Codable, CaseIterable, Sendable {
    case fixed
    case mobile
    case fixedOrMobile
    case voip
    case personal
    /// Company, shared-cost or toll-free: only for her own "WhatsApp for clients".
    case business
}
