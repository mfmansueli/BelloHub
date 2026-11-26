//
//  CheckinWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-12: the check-in card quotes the option the client tapped with the check-in page's own words, in every
/// localization, so the app never shows her a stronger word than the client chose. Reads the page's words from the
/// copy `scripts/sync-server-contract.sh` puts in the test bundle (`checkin-words.json`, from web/src/i18n): the
/// simulator cannot read the source tree.
@Suite("Check-in words")
struct CheckinWordsTests {
    private static let options = [
        ("alerts.mailbox.checkin.good", "cl5.good"), ("alerts.mailbox.checkin.okay", "cl5.okay"),
        ("alerts.mailbox.checkin.irritated", "cl5.irritated"), ("alerts.mailbox.checkin.reaction", "cl5.reaction")
    ]

    private final class BundleToken {}

    private static func webCatalog(_ localization: AppLocalization) throws -> [String: String] {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "checkin-words", withExtension: "json"))
        let all = try JSONDecoder().decode([String: [String: String]].self, from: Data(contentsOf: url))
        return try #require(all[localization.rawValue], "no check-in words for \(localization.rawValue)")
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
