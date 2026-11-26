//
//  ToastStringsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A toast never names a client or shows anything from a record (D76, docs/plans/toasts.md section 1.10): the only
/// arguments a `toast.*` key may take are counts. Read from the compiled catalog in the app bundle (the unit tests run
/// inside the app), because the simulator may not read the checkout's own folder.
@Suite("Toast strings")
struct ToastStringsTests {
    private static let localizations = [
        "en", "en-GB", "pt-BR", "pt-PT", "es-MX", "es-419", "es", "it", "fr", "de", "tr", "id", "hi", "ar"
    ]

    /// One compiled table of a localization: `strings` for plain texts, `stringsdict` for plurals.
    private static func table(_ type: String, localization: String) -> [String: Any] {
        guard
            let path = Bundle.main.path(
                forResource: "Localizable", ofType: type, inDirectory: nil, forLocalization: localization
            ),
            let dictionary = NSDictionary(contentsOfFile: path) as? [String: Any]
        else { return [:] }
        return dictionary
    }

    /// Every text inside a value: a plain string, or each plural form of a stringsdict entry.
    private static func texts(in value: Any) -> [String] {
        if let text = value as? String { return [text] }
        guard let dictionary = value as? [String: Any] else { return [] }
        return dictionary.values.flatMap { texts(in: $0) }
    }

    @Test("No toast.* text in any localization carries a text argument, only counts")
    func toastKeysTakeOnlyCounts() {
        let textArgument = /%(\d+\$)?@/
        var checked = 0
        for localization in Self.localizations {
            let entries = Self.table("strings", localization: localization)
                .merging(Self.table("stringsdict", localization: localization)) { plain, _ in plain }
            for (key, value) in entries where key.hasPrefix("toast.") {
                checked += 1
                for text in Self.texts(in: value) {
                    #expect(text.firstMatch(of: textArgument) == nil, "\(key) (\(localization)) has a text argument")
                }
            }
        }
        #expect(checked > 0, "no toast.* key was found in the bundle")
    }

    @Test("Every button title exists in all fourteen localizations")
    func buttonTitlesAreLocalized() {
        for localization in Self.localizations {
            let entries = Self.table("strings", localization: localization)
            for title in ToastAction.Title.allCases {
                let key = "toast.action.\(title.rawValue)"
                #expect(entries[key] != nil, "\(key) has no \(localization)")
            }
        }
    }
}
