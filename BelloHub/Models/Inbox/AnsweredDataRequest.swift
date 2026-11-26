//
//  AnsweredDataRequest.swift
//  BelloHub
//

import Foundation

/// A client's data request she marked handled (JOURNEY-01), listed on Privacy so she can show when it came and when
/// she answered. No name and no content: the item id, the kind and two dates.
struct AnsweredDataRequest: Identifiable, Codable, Equatable, Sendable {
    let id: String
    let isDeletion: Bool
    let receivedAt: Date
    let answeredAt: Date
}
