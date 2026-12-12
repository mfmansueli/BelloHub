//
//  IPhoneCalendarViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of iPhone Calendar (MR-F2, D324): her appointments in the iPhone's calendar (with the system's
/// access flow) and whether they show names. Both settings save on change (R3).
@MainActor
@Observable
final class IPhoneCalendarViewModel {
    private(set) var isConnecting = false

    private let calendar: CalendarIntegrationService
    private let notifications: NotificationSettingsService
    private let settings: any SettingsOpening
    private let toasts: ToastService?

    init(
        calendar: CalendarIntegrationService, notifications: NotificationSettingsService,
        settings: any SettingsOpening = SystemSettingsOpener(), toasts: ToastService? = nil
    ) {
        self.calendar = calendar
        self.notifications = notifications
        self.settings = settings
        self.toasts = toasts
    }

    var access: IPhoneCalendarAccess {
        IPhoneCalendarAccess(access: calendar.access, enabled: calendar.isEnabled)
    }

    var showsAppointments: Bool { calendar.isConnected }

    /// The events say "Bello Hub appointment" instead of the client and the service (on by default).
    var hidesNames: Bool { notifications.hideNamesOnLockScreen }

    func refresh() {
        calendar.refresh()
    }

    // MARK: - Show my appointments

    func setShowsAppointments(_ on: Bool) {
        Task { await setShowsAppointmentsAsync(on) }
    }

    /// The switch shows the state; what it cannot show is whether the calendar took the write, so a refused write or
    /// removal is a problem toast with Try again (toasts.md S35). A refusal of access needs no toast: the row turns
    /// into the way to Settings.
    func setShowsAppointmentsAsync(_ on: Bool) async {
        guard !isConnecting else { return }
        isConnecting = true
        defer { isConnecting = false }
        if on {
            switch await calendar.connect() {
            case .connected:
                // With write-only access nothing is written (the mirror needs to read back), so it is not said.
                if calendar.access == .full { toasts?.announce(Self.visitsInCalendarText, haptic: true) }
            case .notWritten:
                showCalendarProblem(retrying: true)
            case .notAllowed:
                break
            }
        } else if !(await calendar.disconnect()) {
            showCalendarProblem(retrying: false)
        }
    }

    // MARK: - Hide names

    /// `MainView` writes the calendar again when this changes, so the events follow at once.
    func setHidesNames(_ value: Bool) {
        notifications.setHideNamesOnLockScreen(value)
    }

    func openSettings() {
        settings.openSettings()
    }

    // MARK: - Private

    /// Some of it happened (the switch moved, the calendar did not follow): the warning, not the error.
    private func showCalendarProblem(retrying on: Bool) {
        toasts?.show(
            Self.calendarProblemText, kind: .problem, feedback: .needsAttention,
            action: ToastAction(.tryAgain) { [weak self] in
                Task { await self?.setShowsAppointmentsAsync(on) }
            }
        )
    }

    // MARK: - Texts

    static var visitsInCalendarText: String {
        String(interface: LocalizedStringResource(
            "toast.integrations.calendarOn", defaultValue: "Your visits are in Apple Calendar"
        ))
    }

    static var calendarProblemText: String {
        String(interface: LocalizedStringResource(
            "toast.integrations.calendarFailed", defaultValue: "Couldn't update Apple Calendar"
        ))
    }
}
