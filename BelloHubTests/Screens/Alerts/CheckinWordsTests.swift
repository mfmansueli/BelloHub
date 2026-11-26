//
//  CheckinWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-12: the check-in card quotes the option the client tapped with the check-in page's own words, in every
/// localization, so the app never shows her a stronger word than the client chose. Reads the web catalogs from the
/// source tree (the tests run on the Mac).
@Suite("Check-in words")
struct CheckinWordsTests {
    private static let options = [
        ("alerts.mailbox.checkin.good", "cl5.good"), ("alerts.mailbox.checkin.okay", "cl5.okay"),
        ("alerts.mailbox.checkin.irritated", "cl5.irritated"), ("alerts.mailbox.checkin.reaction", "cl5.reaction")
    ]

    /// Plurals are objects in the web catalogs: only the plain texts are kept.
    private static func webCatalog(_ localization: AppLocalization) throws -> [String: String] {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let url = root.appending(path: "web/src/i18n/\(localization.rawValue).json")
        let data = try Data(contentsOf: url)
        let object = try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        return object.compactMapValues { $0 as? String }
    }

    @Test("The card quotes the web option in every localization", arguments: AppLocalization.allCases)
    func quotesTheWebOption(localization: AppLocalization) throws {
        let web = try Self.webCatalog(localization)
        for (appKey, webKey) in Self.options {
            var resource = LocalizedStringResource(String.LocalizationValue(appKey))
            resource.locale = localization.locale
            let shown = String(localized: resource)
            let word = try #require(web[webKey], "\(webKey) missing in web \(localization.rawValue)")
            #expect(shown.contains(word), "\(appKey) in \(localization.rawValue): \(shown) does not quote \(word)")
        }
    }
}
