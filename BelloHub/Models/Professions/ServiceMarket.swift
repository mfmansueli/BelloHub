//
//  ServiceMarket.swift
//  BelloHub
//

/// What one country suggests: six services per profession, in the order she sees them, with the minutes usual there.
struct ServiceMarket: Equatable, Codable, Sendable {
    struct Suggestion: Equatable, Codable, Sendable {
        let key: String
        let minutes: Int
    }

    struct Offer: Equatable, Codable, Sendable {
        /// The keys that start chosen, among `services`.
        let selected: [String]
        let services: [Suggestion]
    }

    /// The language the country's names were written in, the fallback for a word another language misses.
    let localization: String
    /// By `ProfessionID` raw value.
    let professions: [String: Offer]

    func offer(for profession: ProfessionID) -> Offer? {
        professions[profession.rawValue]
    }
}
