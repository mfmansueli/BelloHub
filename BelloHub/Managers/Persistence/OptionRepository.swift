//
//  OptionRepository.swift
//  BelloHub
//

import Foundation

/// The options she saved to reuse (techniques, preferences…). Archiving hides one and keeps it; deleting removes it
/// from her list (owner, 2026-11-28). Neither touches what she wrote with it: records and clients hold text, not
/// options.
protocol OptionRepository: Sendable {
    func savedOptions() async throws -> [SavedOption]
    func save(_ option: SavedOption) async throws
    /// Stores several options together: a reorder renumbers many of them at once.
    func save(_ options: [SavedOption]) async throws
    /// Removes one option from her list. An id the vault does not hold changes nothing.
    func deleteSavedOption(id: UUID) async throws
}
