//
//  SettingsAppNameTests.swift
//  BelloHubTests
//

import Foundation
import Testing

/// R2-05: every line that sends her to the iPhone's Settings app uses the name iOS itself shows under that app's icon
/// in her language, so she finds the icon she is told to open. The names are the iPhone display names of
/// `Preferences.app` in the iOS 27.0 runtime (`InfoPlist~iphone.strings`); es-MX and es-419 read "Configuración",
/// Spain "Ajustes", Hindi "सेटिंग" (singular). Re-check the table when a new iOS renames the app.
@Suite("Settings app name")
struct SettingsAppNameTests {
    private static let names: [String: String] = [
        "en": "Settings", "en-GB": "Settings", "pt-BR": "Ajustes", "pt-PT": "Definições", "es": "Ajustes",
        "es-MX": "Configuración", "es-419": "Configuración", "it": "Impostazioni", "fr": "Réglages",
        "de": "Einstellungen", "tr": "Ayarlar", "id": "Pengaturan", "hi": "सेटिंग", "ar": "الإعدادات"
    ]

    /// English lines that say "Settings" about something of the app's own, not the iPhone's Settings app.
    private static let ownSettings: Set<String> = ["aiSettings.settings"]

    @Test("Every line that names the Settings app names it as iOS does, in all fourteen localizations")
    func settingsAppIsNamedAsIOSDoes() throws {
        let english = try table("en")
        let keys = english.compactMap { key, value in
            value.range(of: #"\bSettings\b"#, options: .regularExpression) != nil ? key : nil
        }
        .filter { !Self.ownSettings.contains($0) }
        #expect(keys.count >= 10, "the lines that open Settings were not found")
        for (localization, name) in Self.names {
            let lines = try table(localization)
            for key in keys {
                let text = try #require(lines[key], "\(localization): \(key) has no string")
                #expect(text.contains(name), "\(localization): \(key) should say \(name): \(text)")
                if localization == "hi" { #expect(!text.contains("सेटिंग्स"), "hi: \(key) uses the plural") }
            }
        }
    }

    /// The compiled String Catalog of one localization, key to text (plural variants live in the .stringsdict).
    private func table(_ localization: String) throws -> [String: String] {
        let path = try #require(Bundle.main.path(forResource: localization, ofType: "lproj"), "\(localization).lproj")
        let url = URL(filePath: path).appending(path: "Localizable.strings")
        return try #require(NSDictionary(contentsOf: url) as? [String: String], "\(localization) table")
    }
}
