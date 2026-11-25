//
//  CheckInReminderStoring.swift
//  BelloHub
//

import Foundation

/// Where the check-in reminders she asked for wait until they ring. Behind a protocol so the planning is tested in
/// memory.
protocol CheckInReminderStoring: Sendable {
    func load() -> [CheckInReminder]
    func save(_ reminders: [CheckInReminder])
}
