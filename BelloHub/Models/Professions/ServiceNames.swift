//
//  ServiceNames.swift
//  BelloHub
//

/// The names of the suggested services in one language (`Resources/Services/service-names-<localization>.json`).
struct ServiceNames: Equatable, Codable, Sendable {
    let localization: String
    /// `needs_review` until a native reader signs the names off; information, not a gate (D41).
    let status: String
    /// Every concept, by key.
    let names: [String: String]
    /// The wording a service takes while another one on screen has the same name (hair and barber both cut hair). Its
    /// own text, never cut from a sentence.
    let sharedNames: [String: String]
    /// Words one country uses instead, by region code then key ("Manicuría" in Argentina).
    let regional: [String: [String: String]]
    /// Names of the retired services and of the aliases, by key.
    let retired: [String: String]
    /// Names of the options of the suggested services, by option key ("area.underarms": "Underarms").
    var options: [String: String]?

    func name(of key: String, region: String) -> String? {
        regional[region]?[key] ?? names[key]
    }
}
