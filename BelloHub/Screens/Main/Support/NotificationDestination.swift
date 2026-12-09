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
        /// A reaction note over the client's record (JOURNEY-14).
        case incident(clientID: UUID, incidentID: UUID)
        /// A place on the Alerts tab's own list (it pushes nothing).
        case alertsFocus(AlertsFocus)
        /// The Calendar tab on today (JOURNEY-05: the tab alone kept the day she left it on).
        case calendarToday
        /// P6 (F16): the review of one answer, over the client's record, so Back lands there.
        case formResponse(clientID: UUID, responseID: UUID)
        /// One health form's answers, over the client's record.
        case healthAnswer(clientID: UUID, formID: UUID)
    }

    /// Something the mailbox brought and filed by itself, not seen yet.
    enum Filed: Equatable, Sendable {
        case answer(clientID: UUID, responseID: UUID)
        case healthForm(clientID: UUID, formID: UUID)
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
        /// Answers and health forms already filed and not seen yet, by mailbox item id.
        var filedItems: [String: Filed] = [:]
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
        case .alerts:
            return alerts(nil)
        case .mailboxItem(let id):
            // Filed by itself: it opens itself (F16), over the client's record. The rest waits on Alerts.
            return onThisPhone(lookup.filedItems[id].map(filed) ?? route)
        default:
            return onThisPhone(route)
        }
    }

    private static func filed(_ item: Filed) -> NotificationRoute {
        switch item {
        case .answer(let clientID, let responseID): .formResponse(clientID: clientID, responseID: responseID)
        case .healthForm(let clientID, let formID): .healthAnswer(clientID: clientID, formID: formID)
        }
    }

    /// The routes that need no lookup: the iPhone's own notifications and the mailbox.
    private static func onThisPhone(_ route: NotificationRoute) -> NotificationDestination {
        switch route {
        case .recordsOwed:
            NotificationDestination(tab: .alerts, screen: .alertsFocus(.recordsOwed))
        case .mailboxItem(let id):
            NotificationDestination(tab: .alerts, screen: .alertsFocus(.mailboxItem(id: id)))
        case .appointment(let id):
            NotificationDestination(tab: .calendar, id)
        case .client(let id):
            NotificationDestination(tab: .clients, screen: .client(id))
        case .incident(let clientID, let incidentID):
            NotificationDestination(tab: .clients, screen: .incident(clientID: clientID, incidentID: incidentID))
        case .followUps(let filter):
            NotificationDestination(tab: .home, screen: .agenda(.followUps(filter)))
        case .calendarToday:
            NotificationDestination(tab: .calendar, screen: .calendarToday)
        case .formResponse(let clientID, let responseID):
            NotificationDestination(tab: .clients, screen: .formResponse(clientID: clientID, responseID: responseID))
        case .healthAnswer(let clientID, let formID):
            NotificationDestination(tab: .clients, screen: .healthAnswer(clientID: clientID, formID: formID))
        case .bookingRequest, .booking, .rescheduleRequest, .waitlist, .alerts:
            alerts(nil)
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
