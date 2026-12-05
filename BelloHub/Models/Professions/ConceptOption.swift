//
//  ConceptOption.swift
//  BelloHub
//

/// One option a suggested service starts with (D183): an area, a length or a session length, with its usual minutes.
/// The key names it in every language (`ServiceNames.options`): "area.underarms".
struct ConceptOption: Equatable, Codable, Sendable {
    let key: String
    let minutes: Int
}
