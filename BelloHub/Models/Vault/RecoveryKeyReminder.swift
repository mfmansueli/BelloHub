//
//  RecoveryKeyReminder.swift
//  BelloHub
//

import Foundation

/// When Home asks her to save the 12 words (ENTRY-ACCOUNT-14). Her records live only on this iPhone (D-C), so the words
/// are the one way back in after a lost key: the card stays until she confirms she saved them, from her first client
/// on, and "Later" only puts it off for a week.
enum RecoveryKeyReminder {
    static let snoozeDays = 7

    static func shows(status: RecoveryKeyStatus, snoozedUntil: Date?, clientCount: Int, now: Date) -> Bool {
        guard !status.isSaved, clientCount > 0 else { return false }
        guard let snoozedUntil else { return true }
        return now >= snoozedUntil
    }

    static func snoozed(from now: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: snoozeDays, to: now) ?? now.addingTimeInterval(Double(snoozeDays) * 86_400)
    }
}
