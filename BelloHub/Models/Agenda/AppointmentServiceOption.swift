//
//  AppointmentServiceOption.swift
//  BelloHub
//

import Foundation

/// An option of the service as it was when the visit was booked (D183), like `AppointmentAddOn`: a later edit of the
/// service must not rewrite history. The visit's `serviceName` already holds the composed name.
struct AppointmentServiceOption: Hashable, Codable, Sendable {
    let optionID: UUID
    let name: String
    let minutes: Int
    let priceAmount: Decimal?

    init(optionID: UUID, name: String, minutes: Int, priceAmount: Decimal? = nil) {
        self.optionID = optionID
        self.name = name
        self.minutes = minutes
        self.priceAmount = priceAmount
    }
}
