//
//  FormIndicator.swift
//  BelloHub
//

import Foundation

/// Something her answers add points to, named by her ("Total", "Hydration", "Profile A"). A points form starts with
/// one indicator; she can add more. Never shown to the client.
struct FormIndicator: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var name: String
    /// Sorted by start, the first at 0 (`CustomFormRules.rangesAreValid`).
    var ranges: [FormRange]

    init(id: UUID = UUID(), name: String, ranges: [FormRange] = [FormRange(start: 0)]) {
        self.id = id
        self.name = name
        self.ranges = ranges
    }
}
