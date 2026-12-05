//
//  DraftOption.swift
//  BelloHub
//

import Foundation

/// An option of a service in the setup, before it becomes a `ServiceOption` (D183): a suggestion's area, length or
/// session length. It has no id yet, so two readings of one suggestion are equal; the saved option gets its own.
struct DraftOption: Equatable, Codable, Sendable {
    var name: String
    var minutes: Int
    var priceAmount: Decimal?
}
