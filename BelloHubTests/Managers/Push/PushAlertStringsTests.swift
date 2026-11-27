//
//  PushAlertStringsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing
import UserNotifications

/// The server sends only a `loc-key` (API.md section 7) and iOS resolves it from the app's bundle, also for a closed
/// app; a key without a string reaches the lock screen as "push.booking.new". The keys come from the backend's
/// published list (`firebase/functions/contracts/push-keys.json`, copied into the test bundle by
/// `scripts/sync-server-contract.sh`), so a key added on the server fails here until the app carries it.
@Suite("Push alert strings")
struct PushAlertStringsTests {
    private final class BundleToken {}

    /// The fourteen localizations (docs/07-LOCALIZATION.md section 1), as the compiled `.lproj` folders name them.
    private static let localizations = [
        "pt-BR", "pt-PT", "es-MX", "es-419", "es", "en", "en-GB", "it", "fr", "de", "tr", "id", "hi", "ar"
    ]

    @Test("Every key the server sends has a placeholder-free text in all fourteen localizations")
    func everyKeyIsLocalized() throws {
        let keys = try serverKeys()
        #expect(keys.count >= 8)
        for localization in Self.localizations {
            let bundle = try localizedBundle(localization)
            for key in keys {
                let text = bundle.localizedString(forKey: key, value: nil, table: nil)
                #expect(text != key, "\(localization): \(key) has no string")
                #expect(!text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "\(localization): \(key)")
                #expect(!text.contains("%"), "\(localization): \(key) has a placeholder; the server sends no arguments")
                #expect(!PushPresentation.isUnresolvedKey(text), "\(localization): \(key)")
            }
        }
    }

    /// SEC-2 (docs/06 section 8): what reaches the lock screen names no one. The local notifications and the mailbox
    /// alert are built in the app, so their keys could take a name the server's cannot; only counts may be arguments.
    @Test("No push.* or notification.* text in any localization carries a text argument, only counts")
    func lockScreenTextsTakeOnlyCounts() throws {
        let textArgument = /%(\d+\$)?@/
        var checked = 0
        for localization in Self.localizations {
            let bundle = try localizedBundle(localization)
            for type in ["strings", "stringsdict"] {
                guard
                    let path = bundle.path(forResource: "Localizable", ofType: type),
                    let table = NSDictionary(contentsOfFile: path) as? [String: Any]
                else { continue }
                for (key, value) in table where key.hasPrefix("push.") || key.hasPrefix("notification.") {
                    checked += 1
                    for text in Self.texts(in: value) {
                        #expect(text.firstMatch(of: textArgument) == nil, "\(key) (\(localization)) takes a text")
                    }
                }
            }
        }
        #expect(checked > 0, "no push.* or notification.* key was found in the bundle")
    }

    @Test("Every booking event has its own text, so she can tell what happened")
    func bookingEventsDiffer() throws {
        let events = ["push.booking.new", "push.booking.request", "push.booking.moved", "push.booking.cancelled"]
        for localization in Self.localizations {
            let bundle = try localizedBundle(localization)
            let texts = events.map { bundle.localizedString(forKey: $0, value: nil, table: nil) }
            #expect(Set(texts).count == events.count, "\(localization)")
        }
    }

    @Test("A raw push key is hidden in the foreground, a resolved text is shown")
    func foregroundPresentation() {
        #expect(PushPresentation.options(forBody: "push.booking.new").isEmpty)
        let readable = PushPresentation.options(forBody: "New booking confirmed through your page")
        #expect(readable == [.banner, .list, .sound])
        #expect(!PushPresentation.isUnresolvedKey("push. Something readable"))
    }

    // MARK: - Helpers

    /// Every text inside a value: a plain string, or each plural form of a stringsdict entry.
    private static func texts(in value: Any) -> [String] {
        if let text = value as? String { return [text] }
        guard let dictionary = value as? [String: Any] else { return [] }
        return dictionary.values.flatMap { texts(in: $0) }
    }

    private func serverKeys() throws -> [String] {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "push-keys", withExtension: "json"))
        let object = try JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any]
        return try #require(object?["keys"] as? [String])
    }

    private func localizedBundle(_ localization: String) throws -> Bundle {
        let path = try #require(Bundle.main.path(forResource: localization, ofType: "lproj"), "\(localization).lproj")
        return try #require(Bundle(path: path))
    }
}
