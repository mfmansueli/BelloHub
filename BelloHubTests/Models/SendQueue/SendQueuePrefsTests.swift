//
//  SendQueuePrefsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her send queue settings (D176): every kind on by default with its own time, unknown kinds dropped, older prefs
/// read as the defaults.
@Suite("SendQueuePrefs")
struct SendQueuePrefsTests {
    @Test("By default every kind is on, at its own time")
    func defaults() {
        let prefs = SendQueuePrefs.standard

        #expect(SendQueueKind.allCases.allSatisfy(prefs.isOn))
        #expect(prefs.minutes(for: .aftercare) == 120)
        #expect(prefs.minutes(for: .noShow) == 60)
        #expect(prefs.minutes(for: .birthday) == 9 * 60)
        #expect(prefs.minutes(for: .howDidItGo) == 10 * 60)
        #expect(prefs.notifies)
    }

    @Test("A kind this version does not know is dropped, not a failure")
    func unknownKind() throws {
        let json = Data(#"{"off":["birthday","somethingNew"],"minutes":{"aftercare":180}}"#.utf8)
        let prefs = try JSONDecoder().decode(SendQueuePrefs.self, from: json)

        #expect(prefs.off == [.birthday])
        #expect(prefs.minutes(for: .aftercare) == 180)
        #expect(prefs.notifies)
    }

    @Test("It round-trips, and prefs saved before it existed read as the defaults")
    func roundTrip() throws {
        var prefs = NotificationPrefs.standard
        prefs.sendQueue.off = [.notBack]
        prefs.sendQueue.notifies = false
        let decoded = try JSONDecoder().decode(NotificationPrefs.self, from: JSONEncoder().encode(prefs))
        #expect(decoded.sendQueue == prefs.sendQueue)

        var old = try #require(
            JSONSerialization.jsonObject(with: JSONEncoder().encode(NotificationPrefs.standard)) as? [String: Any]
        )
        old.removeValue(forKey: "sendQueue")
        let older = try JSONDecoder().decode(
            NotificationPrefs.self, from: JSONSerialization.data(withJSONObject: old)
        )
        #expect(older.sendQueue == .standard)
    }
}
