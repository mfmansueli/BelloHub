//
//  SavedOptionStoring.swift
//  BelloHub
//

import Foundation

/// Where "New option" keeps a word she adds from a picker (D126): her Respostas salvas, one list per field
/// (`OptionContext`). The picker never decides; the screen hands it the store and the list, so a word added on the
/// visit
/// form, on what she knows about a client or on a correction lands in the same list Mais › Clientes shows.
/// `OptionCatalogService` is the real one; tests pass a fake.
@MainActor
protocol SavedOptionStoring: AnyObject {
    /// The words one list offers, in her order (archived ones hidden).
    func names(in context: OptionContext) -> [String]
    /// Saves a word to a list, or returns the one that already has it (spaces and letter case aside).
    @discardableResult
    func add(_ name: String, to context: OptionContext) async throws -> SavedOption
}

extension OptionCatalogService: SavedOptionStoring {}
