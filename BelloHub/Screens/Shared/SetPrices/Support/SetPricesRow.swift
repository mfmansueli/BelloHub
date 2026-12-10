//
//  SetPricesRow.swift
//  BelloHub
//

import Foundation

/// One price to type in Set prices (V1): a service waiting for its value, or one option of a service with options
/// that waits for its own (D258: with options the value lives on each option, and the service's own amount does not
/// count).
struct SetPricesRow: Identifiable, Equatable, Sendable {
    let serviceID: UUID
    /// Set for an option's price; nil for the service's own.
    let optionID: UUID?
    let serviceName: String
    let optionName: String?
    let minutes: Int

    var id: String {
        optionID.map { "\(serviceID.uuidString).\($0.uuidString)" } ?? serviceID.uuidString
    }
}
