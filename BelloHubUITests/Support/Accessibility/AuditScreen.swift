//
//  AuditScreen.swift
//  BelloHubUITests
//

import Foundation

/// A screen name as the audit walks write it, split into its parts: `"pt-BR AX5 home, lower half"` is `pt-BR`, the
/// largest text size and `home, lower half`. The known findings match on the name alone, so one entry covers every
/// localization and size unless it says otherwise.
struct AuditScreen: Equatable, CustomStringConvertible {
    let locale: String
    let largestText: Bool
    let name: String

    init(locale: String, largestText: Bool, name: String) {
        self.locale = locale
        self.largestText = largestText
        self.name = name
    }

    /// Reads a tagged name. A first word that is not a localization id (`en`, `pt-BR`, `es-419`) is part of the name,
    /// and the localization is then `en`, the one the app launches in without `-AppleLanguages`.
    init(_ tagged: String) {
        var words = tagged.split(separator: " ", omittingEmptySubsequences: true).map(String.init)
        var locale = "en"
        if let first = words.first, Self.isLocaleID(first) {
            locale = first
            words.removeFirst()
        }
        var largest = false
        if words.first == "AX5" {
            largest = true
            words.removeFirst()
        }
        self.init(locale: locale, largestText: largest, name: words.joined(separator: " "))
    }

    var description: String {
        "\(AuditRun.tag(locale: locale, largestText: largestText)) \(name)"
    }

    private static func isLocaleID(_ word: String) -> Bool {
        word.range(of: "^[a-z]{2}(-[A-Za-z0-9]{2,3})?$", options: .regularExpression) != nil
    }
}
