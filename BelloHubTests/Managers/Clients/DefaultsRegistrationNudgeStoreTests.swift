//
//  DefaultsRegistrationNudgeStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DefaultsRegistrationNudgeStore")
struct DefaultsRegistrationNudgeStoreTests {
    @Test("Dismissals survive a new store on the same defaults; nothing stored reads as none")
    func roundTrip() throws {
        let suite = "nudge-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        #expect(DefaultsRegistrationNudgeStore(defaults: defaults).load().isEmpty)

        let dismissals = [RegistrationNudge.Dismissal(remaining: 2, at: TestClock.now)]
        DefaultsRegistrationNudgeStore(defaults: defaults).save(dismissals)

        #expect(DefaultsRegistrationNudgeStore(defaults: defaults).load() == dismissals)
    }

    @Test("The key goes with the account")
    func clearedWithAccount() {
        #expect(DefaultsKey.clearedOnAccountDeletion.contains(DefaultsKey.registrationNudgeDismissals))
    }
}
