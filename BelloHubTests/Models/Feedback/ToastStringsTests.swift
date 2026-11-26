//
//  ToastStringsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A toast never names a client or shows anything from a record (D76, docs/plans/toasts.md section 1.10): the only
/// arguments a `toast.*` key may take are counts. Read from the committed String Catalog, so a new key is checked the
/// moment it is merged.
@Suite("Toast strings")
struct ToastStringsTests {
    private static let localizations = [
        "en", "en-GB", "pt-BR", "pt-PT", "es-MX", "es-419", "es", "it", "fr", "de", "tr", "id", "hi", "ar"
    ]

    private static func catalog() throws -> [String: Any] {
        let url = URL(filePath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
            .appending(path: "BelloHub/SupportFiles/Localizable.xcstrings")
        let data = try Data(contentsOf: url)
        let root = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        return try #require(root["strings"] as? [String: Any])
    }

    /// Every text of an entry: plain values and every plural or device variation.
    private static func values(of node: Any) -> [String] {
        guard let dictionary = node as? [String: Any] else { return [] }
        var found: [String] = []
        if let unit = dictionary["stringUnit"] as? [String: Any], let value = unit["value"] as? String {
            found.append(value)
        }
        for (key, child) in dictionary where key != "stringUnit" {
            found += values(of: child)
        }
        return found
    }

    @Test("No toast.* text in any localization carries a text argument, only counts")
    func toastKeysTakeOnlyCounts() throws {
        let strings = try Self.catalog()
        let keys = strings.keys.filter { $0.hasPrefix("toast.") }
        #expect(!keys.isEmpty)
        let textArgument = /%(\d+\$)?@/
        for key in keys {
            for value in Self.values(of: strings[key] as Any) {
                #expect(value.firstMatch(of: textArgument) == nil, "\(key) has a text argument: \(value)")
            }
        }
    }

    @Test("Every button title exists in all fourteen localizations")
    func buttonTitlesAreLocalized() throws {
        let strings = try Self.catalog()
        for title in ToastAction.Title.allCases {
            let key = "toast.action.\(title.rawValue)"
            let entry = try #require(strings[key] as? [String: Any], "\(key) is missing")
            let localized = try #require(entry["localizations"] as? [String: Any])
            for localization in Self.localizations {
                #expect(localized[localization] != nil, "\(key) has no \(localization)")
            }
        }
    }
}
