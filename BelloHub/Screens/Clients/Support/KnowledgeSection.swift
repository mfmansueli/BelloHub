//
//  KnowledgeSection.swift
//  BelloHub
//

import Foundation

/// The lists of what she remembers about a client (4.4). Each is a list of short entries in her own words,
/// encrypted at rest with the rest of the client's private notes (the vault seals the fields). Allergies come first:
/// they feed the safety notices on the profile, the appointment, Before you start and the export.
enum KnowledgeSection: String, CaseIterable, Identifiable, Sendable {
    case allergies
    case sensitivities
    case preferences
    case recurringRequests

    var id: String { rawValue }

    /// The list of saved options this section offers.
    var optionContext: OptionContext {
        switch self {
        case .allergies: .allergy
        case .sensitivities: .sensitivity
        case .preferences: .preference
        case .recurringRequests: .recurringRequest
        }
    }

    func entries(of client: Client) -> [String] {
        switch self {
        case .allergies: client.allergies
        case .sensitivities: client.sensitivities
        case .preferences: client.preferences
        case .recurringRequests: client.recurringRequests
        }
    }

    func setEntries(_ entries: [String], on client: inout Client) {
        switch self {
        case .allergies: client.allergies = entries
        case .sensitivities: client.sensitivities = entries
        case .preferences: client.preferences = entries
        case .recurringRequests: client.recurringRequests = entries
        }
    }
}
