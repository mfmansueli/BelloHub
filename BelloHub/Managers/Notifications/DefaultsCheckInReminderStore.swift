//
//  DefaultsCheckInReminderStore.swift
//  BelloHub
//

import Foundation

/// The reminders as JSON in `UserDefaults` (`DefaultsKey.checkInReminders`): a client id and a time each, never a
/// name. `@unchecked Sendable` because `UserDefaults` is documented as thread-safe but the SDK does not mark it
/// `Sendable`; remove when it does.
struct DefaultsCheckInReminderStore: CheckInReminderStoring, @unchecked Sendable {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    func load() -> [CheckInReminder] {
        guard let data = defaults.data(forKey: DefaultsKey.checkInReminders),
              let reminders = try? JSONDecoder().decode([CheckInReminder].self, from: data) else { return [] }
        return reminders
    }

    func save(_ reminders: [CheckInReminder]) {
        if reminders.isEmpty {
            defaults.removeObject(forKey: DefaultsKey.checkInReminders)
        } else if let data = try? JSONEncoder().encode(reminders) {
            defaults.set(data, forKey: DefaultsKey.checkInReminders)
        }
    }
}
