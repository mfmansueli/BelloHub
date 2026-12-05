//
//  LightDarkChoice.swift
//  BelloHub
//

import Foundation

/// Light or dark, as she chose in More, Appearance (D174): the iPhone's own setting (as the app came), always light or
/// always dark. A setting of this iPhone (`DefaultsKey.appearanceLightDark`). The camera screens stay dark whatever
/// she chose: they show a photo.
enum LightDarkChoice: String, CaseIterable, Identifiable, Sendable {
    case system
    case light
    case dark

    /// Nothing changes for whoever never opens Appearance.
    static let standard = LightDarkChoice.system

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .system: "appearance.lightDark.system"
        case .light: "appearance.lightDark.light"
        case .dark: "appearance.lightDark.dark"
        }
    }
}
