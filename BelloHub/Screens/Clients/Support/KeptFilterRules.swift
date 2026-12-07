//
//  KeptFilterRules.swift
//  BelloHub
//

import Foundation

/// The filter at the end of Documents' "Kept" title (D188 H2): the same `FilterMenu` as History, with only the kinds
/// she has, shown only once Kept is long enough to need it. Pure.
enum KeptFilterRules {
    /// More than this many kept documents brings the filter.
    static let shownAbove = 5

    /// The kinds Kept holds, in the menu's order.
    static func kinds(in kept: [ClientDocument]) -> [ClientDocumentKind] {
        let present = Set(kept.map(\.kind))
        return ClientDocumentKind.allCases.filter(present.contains)
    }

    /// More than five documents, of at least two kinds: one kind leaves nothing to filter.
    static func showsFilter(_ kept: [ClientDocument]) -> Bool {
        kept.count > shownAbove && kinds(in: kept).count > 1
    }

    /// The choice in force: nil (everything) while the filter is not shown or the chosen kind is gone.
    static func effective(_ selection: ClientDocumentKind?, in kept: [ClientDocument]) -> ClientDocumentKind? {
        guard let selection, showsFilter(kept), kinds(in: kept).contains(selection) else { return nil }
        return selection
    }

    /// Kept as the filter shows it.
    static func filtered(_ kept: [ClientDocument], by selection: ClientDocumentKind?) -> [ClientDocument] {
        guard let kind = effective(selection, in: kept) else { return kept }
        return kept.filter { $0.kind == kind }
    }
}
