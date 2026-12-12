//
//  CatalogAppearance.swift
//  BelloHub
//

import SwiftUI

/// Appearance the catalog previews, independent of the system setting.
enum CatalogAppearance: String, CaseIterable, Identifiable {
    case system
    case light
    case dark

    var id: String { rawValue }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
