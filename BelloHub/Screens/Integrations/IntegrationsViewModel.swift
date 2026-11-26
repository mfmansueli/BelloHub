//
//  IntegrationsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Integrations (7.6): Apple Calendar on and off (with the system's access flow), and the
/// states of the other rows.
@MainActor
@Observable
final class IntegrationsViewModel {
    private(set) var isConnecting = false
    private(set) var showsImport = false

    private let calendar: CalendarIntegrationService
    private let settings: any SettingsOpening
    private let messagingChannel: MessagingChannel?
    private let toasts: ToastService?

    init(
        calendar: CalendarIntegrationService, messagingChannel: MessagingChannel?,
        settings: any SettingsOpening = SystemSettingsOpener(), toasts: ToastService? = nil
    ) {
        self.calendar = calendar
        self.messagingChannel = messagingChannel
        self.settings = settings
        self.toasts = toasts
    }

    var summary: IntegrationsSummary {
        IntegrationsSummary(
            calendarAccess: calendar.access, calendarEnabled: calendar.isEnabled, messagingChannel: messagingChannel
        )
    }

    var appleCalendarOn: Bool { calendar.isConnected }

    func refresh() {
        calendar.refresh()
    }

    // MARK: - Apple Calendar

    func setAppleCalendar(on: Bool) {
        Task { await setAppleCalendarAsync(on: on) }
    }

    /// The switch and its subtitle show the state; what they cannot show is whether the calendar took the write, so
    /// a refused write or removal is a problem toast with Try again (toasts.md S35). A refusal of access needs no
    /// toast: the row turns into the way to Settings.
    func setAppleCalendarAsync(on: Bool) async {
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

    func openSettings() {
        settings.openSettings()
    }

    func presentImport(_ presented: Bool) {
        showsImport = presented
    }

    // MARK: - Private

    /// Some of it happened (the switch moved, the calendar did not follow): the warning, not the error.
    private func showCalendarProblem(retrying on: Bool) {
        toasts?.show(
            Self.calendarProblemText, kind: .problem, feedback: .needsAttention,
            action: ToastAction(.tryAgain) { [weak self] in
                Task { await self?.setAppleCalendarAsync(on: on) }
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
