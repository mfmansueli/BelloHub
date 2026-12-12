//
//  SendQueueSettingsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Messages to send" in More (D176): one switch per kind of message, its time, and the switch of
/// the notice. Everything is saved in her notification prefs as she taps it (`NotificationSettingsService`). The
/// reminder uses the reminder switch and hour she already had, which the e-mail reminder follows too.
@MainActor
@Observable
final class SendQueueSettingsViewModel {
    private let service: NotificationSettingsService
    private let toasts: ToastService?
    let calendar: Calendar

    /// The order of the kinds on the screen: the visit's own messages first, then dates.
    nonisolated static let order: [SendQueueKind] = [
        .reminder, .aftercare, .howDidItGo, .noShow, .cancelled, .returnDue, .notBack, .reactionFollowUp, .birthday
    ]
    /// "1 hour after" to "4 hours after", for the kinds timed from the visit.
    static let hourChoices = [1, 2, 3, 4]

    init(service: NotificationSettingsService, calendar: Calendar = .current, toasts: ToastService? = nil) {
        self.service = service
        self.calendar = calendar
        self.toasts = toasts
    }

    var prefs: NotificationPrefs { service.prefs }

    func isOn(_ kind: SendQueueKind) -> Bool {
        kind == .reminder ? prefs.clientRemindersEnabled : prefs.sendQueue.isOn(kind)
    }

    func setOn(_ kind: SendQueueKind, _ isOn: Bool) {
        update { prefs in
            if kind == .reminder {
                prefs.clientRemindersEnabled = isOn
            } else if isOn {
                prefs.sendQueue.off.remove(kind)
            } else {
                prefs.sendQueue.off.insert(kind)
            }
        }
    }

    /// The clock time of a kind (the reminder's is her reminder hour).
    func time(_ kind: SendQueueKind) -> Date {
        let minutes = kind == .reminder ? prefs.reminderTimeMinutes : prefs.sendQueue.minutes(for: kind)
        return NotificationSettingsRules.date(forMinutes: minutes, calendar: calendar)
    }

    func setTime(_ kind: SendQueueKind, _ date: Date) {
        let minutes = NotificationSettingsRules.minutes(of: date, calendar: calendar)
        update { prefs in
            if kind == .reminder {
                prefs.reminderTimeMinutes = minutes
            } else {
                prefs.sendQueue.minutes[kind.rawValue] = minutes
            }
        }
    }

    /// Hours after the visit, for aftercare and a missed visit.
    func hours(_ kind: SendQueueKind) -> Int {
        max(1, prefs.sendQueue.minutes(for: kind) / 60)
    }

    func setHours(_ kind: SendQueueKind, _ hours: Int) {
        update { $0.sendQueue.minutes[kind.rawValue] = hours * 60 }
    }

    var notifies: Bool { prefs.sendQueue.notifies }

    func setNotifies(_ isOn: Bool) {
        update { $0.sendQueue.notifies = isOn }
    }

    // MARK: - Private

    /// Saves one change; a failed save keeps the switch where it was and offers Try again (toasts.md S39).
    private func update(_ change: @escaping (inout NotificationPrefs) -> Void) {
        var updated = prefs
        change(&updated)
        guard updated != prefs else { return }
        do {
            try service.save(updated)
        } catch {
            toasts?.showSaveFailed { [weak self] in self?.update(change) }
        }
    }
}
