//
//  CatalogTextSize.swift
//  BelloHub
//

import SwiftUI

/// Dynamic Type sizes the catalog previews, from the smallest to the largest accessibility size.
enum CatalogTextSize: String, CaseIterable, Identifiable {
    case small
    case standard
    case large
    case accessibility3
    case accessibility5

    var id: String { rawValue }

    var dynamicTypeSize: DynamicTypeSize {
        switch self {
        case .small: .small
        case .standard: .large
        case .large: .xxxLarge
        case .accessibility3: .accessibility3
        case .accessibility5: .accessibility5
        }
    }
}
