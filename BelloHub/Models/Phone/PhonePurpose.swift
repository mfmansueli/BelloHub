//
//  PhonePurpose.swift
//  BelloHub
//

/// Who the number is of. Her own "WhatsApp for clients" may also be a company or toll-free line.
enum PhonePurpose: String, Codable, CaseIterable, Sendable {
    case client
    case business
}
