//
//  ServiceOption.swift
//  BelloHub
//

import Foundation

/// One choice inside a service (D183): a body area, a hair length, a massage length. It has its own time and price;
/// the service's follow-up, photos, aftercare, patch test and contraindications apply to every option.
struct ServiceOption: Identifiable, Hashable, Codable, Sendable, Positioned {
    let id: UUID
    var name: String
    var minutes: Int
    /// Optional information, in the business currency, shown by the service's own `priceDisplay` (D4).
    var priceAmount: Decimal?
    var position: Int

    init(id: UUID = UUID(), name: String, minutes: Int, priceAmount: Decimal? = nil, position: Int = 0) {
        self.id = id
        self.name = name
        self.minutes = minutes
        self.priceAmount = priceAmount
        self.position = position
    }
}
