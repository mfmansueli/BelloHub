//
//  ProductUnit.swift
//  BelloHub
//

import Foundation

/// The units a product's amount offers (D163, R8). Her words: what is chosen is written in the product's text.
enum ProductUnit: String, CaseIterable, Identifiable {
    case milliliters
    case grams
    case drops
    case units

    var id: String { rawValue }

    /// Short, one word: the amount is read back by its last word.
    var title: LocalizedStringResource {
        switch self {
        case .milliliters: "productUnit.milliliters"
        case .grams: "productUnit.grams"
        case .drops: "productUnit.drops"
        case .units: "productUnit.units"
        }
    }
}
