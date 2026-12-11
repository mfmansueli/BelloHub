//
//  CheckinWordsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-12: the check-in card quotes the option the client tapped with the check-in page's own words, in every
/// localization, so the app never shows her a stronger word than the client chose. The fourth answer is the
/// exception (D281): the page says it in the client's voice ("I want to talk to {name}") and the card from hers
/// ("Wants to talk to you"), so the card keeps the page's verb instead of quoting it. Reads the page's words from
/// the copy `scripts/sync-server-contract.sh` puts in the test bundle (`checkin-words.json`, from web/src/i18n): the
/// simulator cannot read the source tree.
@Suite("Check-in words")
struct CheckinWordsTests {
    private static let quoted = [
        ("alerts.mailbox.checkin.good", "cl5.good"), ("alerts.mailbox.checkin.okay", "cl5.okay"),
        ("alerts.mailbox.checkin.irritated", "cl5.irritated")
    ]

    private final class BundleToken {}

    private static func webCatalog(_ localization: AppLocalization) throws -> [String: String] {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "checkin-words", withExtension: "json"))
        let all = try JSONDecoder().decode([String: [String: String]].self, from: Data(contentsOf: url))
        return try #require(all[localization.rawValue], "no check-in words for \(localization.rawValue)")
    }

    private static func appWords(_ key: String, _ localization: AppLocalization) -> String {
        var resource = LocalizedStringResource(String.LocalizationValue(key))
        resource.locale = localization.locale
        return String(localized: resource)
    }

    /// Words of three letters or more, without the page's {name}: short words (to, à, a) would match by chance.
    private static func words(_ text: String) -> Set<String> {
        let separators = CharacterSet.letters.union(.nonBaseCharacters).inverted
        return Set(text.replacingOccurrences(of: "{name}", with: " ").lowercased()
            .components(separatedBy: separators).filter { $0.unicodeScalars.count >= 3 })
    }

    @Test("The card quotes the web option in every localization", arguments: AppLocalization.allCases)
    func quotesTheWebOption(localization: AppLocalization) throws {
        let web = try Self.webCatalog(localization)
        for (appKey, webKey) in Self.quoted {
            let shown = Self.appWords(appKey, localization)
            let word = try #require(web[webKey], "\(webKey) missing in web \(localization.rawValue)")
            #expect(shown.contains(word), "\(appKey) in \(localization.rawValue): \(shown) does not quote \(word)")
        }
    }

    @Test("The talk answer keeps the page's verb in every localization", arguments: AppLocalization.allCases)
    func talkKeepsThePageVerb(localization: AppLocalization) throws {
        let web = try Self.webCatalog(localization)
        let page = try #require(web["cl5.talk"], "cl5.talk missing in web \(localization.rawValue)")
        let shown = Self.appWords("alerts.mailbox.checkin.reaction", localization)
        #expect(!Self.words(page).isDisjoint(with: Self.words(shown)),
                "alerts.mailbox.checkin.reaction in \(localization.rawValue): \(shown) shares no word with \(page)")
    }
}
