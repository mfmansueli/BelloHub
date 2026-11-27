//
//  DefaultsRegistrationNudgeStore.swift
//  BelloHub
//

import Foundation

/// The card's dismissals as JSON in `UserDefaults` (`DefaultsKey.registrationNudgeDismissals`); a missing or unreadable
/// value is no dismissal, so the card shows. The defaults are always passed in (`AppDependencies.defaults`): a store
/// that fell back to `.standard` wrote past the UI-test suite, so a card put away in one test run stayed away in every
/// later run on that simulator. `@unchecked Sendable` because `UserDefaults` is documented as thread-safe
/// but the SDK does not mark it `Sendable`; remove when it does.
struct DefaultsRegistrationNudgeStore: RegistrationNudgeStoring, @unchecked Sendable {
    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults
    }

    func load() -> [RegistrationNudge.Dismissal] {
        guard let data = defaults.data(forKey: DefaultsKey.registrationNudgeDismissals),
              let dismissals = try? JSONDecoder().decode([RegistrationNudge.Dismissal].self, from: data)
        else { return [] }
        return dismissals
    }

    func save(_ dismissals: [RegistrationNudge.Dismissal]) {
        defaults.set(try? JSONEncoder().encode(dismissals), forKey: DefaultsKey.registrationNudgeDismissals)
    }
}
