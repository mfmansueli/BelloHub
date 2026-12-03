//
//  ServiceConcept.swift
//  BelloHub
//

/// One service technique, apart from its words and from the countries that offer it: a builder gel overlay is one
/// concept in every language, and never the same one as acrylic nails.
struct ServiceConcept: Equatable, Codable, Sendable {
    let profession: ProfessionID
    /// Weeks until a client is due again. Only services that existed before the catalog by country carry one; nothing
    /// is guessed for a new one.
    let followUpWeeks: Int?
    /// Whether the service starts with the before and after photos reminder.
    let photos: Bool
    /// The minutes it was suggested with before the catalog by country, for a draft started then.
    let earlierMinutes: Int?
}
