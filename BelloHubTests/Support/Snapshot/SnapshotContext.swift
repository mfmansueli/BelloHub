//
//  SnapshotContext.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What a component's state is built with in one cell: the cell itself, the words of the String Catalog in its
/// localization, and formatters in its locale. A state shows the app's real words, never English stand-ins.
@MainActor
struct SnapshotContext {
    let configuration: SnapshotConfiguration

    var locale: Locale { configuration.locale }

    var localization: AppLocalization { configuration.localization }

    /// Dates, times, numbers and prices in the cell's locale; one fixed zone so the times do not move with the Mac.
    var formatters: Formatters {
        Formatters(locale: locale, timeZone: TimeZone(identifier: "Europe/Berlin") ?? .gmt, currencyCode: "EUR")
    }

    /// The catalog's text for `key` in this localization. A key the catalog lacks fails the test, since the key
    /// itself would be drawn.
    func string(_ key: String, sourceLocation: SourceLocation = #_sourceLocation) -> String {
        var resource = LocalizedStringResource(String.LocalizationValue(key))
        resource.locale = locale
        let value = String(localized: resource)
        if value == key {
            Issue.record("\(key) is not in the String Catalog", sourceLocation: sourceLocation)
        }
        return value
    }

    /// A catalog text with arguments (`LocalizedStringResource("key", defaultValue: "… \(value)")`).
    func string(_ resource: LocalizedStringResource) -> String {
        resource.resolved(in: locale)
    }
}
