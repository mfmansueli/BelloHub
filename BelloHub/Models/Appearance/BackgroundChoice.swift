//
//  BackgroundChoice.swift
//  BelloHub
//

import Foundation

/// The page behind every screen she chose in More, Appearance (D174): the drifting mist (D164), as the app came, or the
/// plain page (`Palette.bg`: black in dark mode, white in light). A setting of this iPhone, kept in its defaults
/// (`DefaultsKey.appearanceBackground`), so it stays when she signs out.
enum BackgroundChoice: String, CaseIterable, Identifiable, Sendable {
    case mist
    case plain

    /// Nothing changes for whoever never opens Appearance.
    static let standard = BackgroundChoice.mist

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .mist: "appearance.background.mist"
        case .plain: "appearance.background.plain"
        }
    }

    /// The line under the title of its tile.
    var detail: LocalizedStringResource {
        switch self {
        case .mist: "appearance.background.mist.detail"
        case .plain: "appearance.background.plain.detail"
        }
    }

    /// Whether the screens draw the mist; the plain page keeps every other part of the screen as it is.
    var showsMist: Bool { self == .mist }
}
