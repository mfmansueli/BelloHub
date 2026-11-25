//
//  NotificationDestination.swift
//  BelloHub
//

import Foundation

/// Where a tapped notification lands: a tab and, on that tab's stack, one screen (T1). Pure: the facts it needs from
/// the inbox and the vault come in as values, so every route is tested. A booking that is not on the iPhone yet (the
/// sync that the push started has not finished) opens Alerts, where it arrives.
struct NotificationDestination: Equatable, Sendable {
    enum Screen: Equatable, Sendable {
        case agenda(AgendaRoute)
        case client(UUID)
    }

    let tab: MainTab
    let screen: Screen?

    /// What the destination needs to know about the inbox and the vault at the moment of the tap.
    struct Lookup: Sendable {
        /// Booking ids of the requests waiting for her answer.
        var pendingRequestIDs: Set<String> = []
        /// Reschedule requests: booking id to request id.
        var rescheduleRequestIDs: [String: String] = [:]
        /// Her visits by the server's booking id.
        var appointmentIDs: [String: UUID] = [:]
    }

    static func resolve(_ route: NotificationRoute, lookup: Lookup) -> NotificationDestination {
        switch route {
        case .bookingRequest(let id), .booking(let id):
            if lookup.pendingRequestIDs.contains(id) { return alerts(.bookingRequest(id: id)) }
            if let visit = lookup.appointmentIDs[id] { return NotificationDestination(tab: .calendar, visit) }
            return alerts(nil)
        case .rescheduleRequest(let bookingID):
            return alerts(lookup.rescheduleRequestIDs[bookingID].map { .rescheduleRequest(id: $0) })
        case .waitlist:
            return alerts(.waitlist)
        case .alerts, .recordsOwed:
            return alerts(nil)
        case .appointment(let id):
            return NotificationDestination(tab: .calendar, id)
        case .client(let id):
            return NotificationDestination(tab: .clients, screen: .client(id))
        case .followUps(let filter):
            return NotificationDestination(tab: .home, screen: .agenda(.followUps(filter)))
        case .calendarToday:
            return NotificationDestination(tab: .calendar, screen: nil)
        }
    }

    private init(tab: MainTab, _ appointmentID: UUID) {
        self.init(tab: tab, screen: .agenda(.appointment(id: appointmentID)))
    }

    init(tab: MainTab, screen: Screen?) {
        self.tab = tab
        self.screen = screen
    }

    private static func alerts(_ route: AgendaRoute?) -> NotificationDestination {
        NotificationDestination(tab: .alerts, screen: route.map(Screen.agenda))
    }
}
