//
//  FormSectionHeading.swift
//  BelloHub
//

import Foundation

/// A heading of her document (form import fidelity, C1): a section (level 1) or a subsection (level 2), carried by a
/// question of kind `section` whose text is the heading's exact words. Never answered and never counted as a question.
/// Published inside `PublicForm` (`"section": { "level": 1 }`), so the coding key is part of the wire.
struct FormSectionHeading: Hashable, Codable, Sendable {
    var level: Int

    static let levels = 1...2

    init(level: Int = 1) {
        self.level = min(max(level, Self.levels.lowerBound), Self.levels.upperBound)
    }
}
