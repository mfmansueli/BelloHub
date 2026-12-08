//
//  AppDependencies+UITestServers.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension AppDependencies {
    /// Apple Calendar granted without a dialog and kept in memory, so a UI test never touches the simulator's calendar.
    static func uiTestCalendar(
        appointments: AppointmentService, vault: VaultService, defaults: UserDefaults
    ) -> CalendarIntegrationService {
        CalendarIntegrationService(
            provider: UITestCalendarAccess(), writer: UITestCalendarWriter(), appointments: appointments, vault: vault,
            defaults: defaults
        )
    }

    /// No network in a UI test: either the in-memory fake server (`-uiOnline fake`) or none at all.
    static func uiTestBookingServer(options: LaunchOptions) -> any BookingRepository {
        switch options.uiOnline {
        case "fake": UITestBookingRepository()
        case "returning": UITestBookingRepository(slug: "maria")
        // D205: her page lives at an address her other device chose, and that device took it offline.
        case "otherDevice": UITestBookingRepository(slug: "maria-studio", pageFromAnotherDevice: true)
        default: OfflineBookingRepository()
        }
    }

    /// The inbox of a UI-test launch: the in-memory inbox server when `-uiInbox` names a scenario, none otherwise.
    static func makeUITestInbox(
        options: LaunchOptions, keyManager: KeyManager, vault: VaultService, appointments: AppointmentService,
        defaults: UserDefaults, prefs: any NotificationPrefsStoring
    ) -> InboxServices {
        let scenario = options.uiInbox.flatMap(UITestInboxRepository.Scenario.init(rawValue:))
        let inbox: any InboxRepository = scenario.map { scenario -> any InboxRepository in
            let server = UITestInboxRepository(
                scenario: scenario, publicKey: { try keyManager.currentInboxPublicKey() }
            )
            server.actOnTheWebWhenTheAppLeaves()
            return server
        } ?? OfflineInboxRepository()
        return InboxServices.make(
            repository: inbox, keys: keyManager, vault: vault, appointments: appointments,
            pushProvider: NoPushTokenProvider(), defaults: defaults, retryDelays: [.seconds(2)], pollInterval: nil,
            notifier: UITestNotificationPoster(), notificationPrefs: prefs
        )
    }
}
#endif
