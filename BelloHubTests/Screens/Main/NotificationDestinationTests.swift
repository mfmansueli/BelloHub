//
//  NotificationDestinationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

@MainActor
@Suite("NotificationDestination")
struct NotificationDestinationTests {
    private let visit = UUID()

    private var lookup: NotificationDestination.Lookup {
        NotificationDestination.Lookup(
            pendingRequestIDs: ["req"], rescheduleRequestIDs: ["b9": "r9"], appointmentIDs: ["b1": visit]
        )
    }

    private func resolve(_ route: NotificationRoute) -> NotificationDestination {
        NotificationDestination.resolve(route, lookup: lookup)
    }

    private func alerts(_ route: AgendaRoute?) -> NotificationDestination {
        NotificationDestination(tab: .alerts, screen: route.map { .agenda($0) })
    }

    @Test("A booking opens its request while it waits, its visit once it is on the iPhone, Alerts until it syncs")
    func bookings() {
        #expect(resolve(.bookingRequest(id: "req")) == alerts(.bookingRequest(id: "req")))
        #expect(resolve(.booking(id: "req")) == alerts(.bookingRequest(id: "req")))
        #expect(resolve(.booking(id: "b1")) == .init(tab: .calendar, screen: .agenda(.appointment(id: visit))))
        #expect(resolve(.booking(id: "unknown")) == alerts(nil))
    }

    @Test("Reschedule, waitlist, client, follow-ups, today and records owed")
    func others() {
        #expect(resolve(.rescheduleRequest(bookingID: "b9")) == alerts(.rescheduleRequest(id: "r9")))
        #expect(resolve(.rescheduleRequest(bookingID: "gone")) == alerts(nil))
        #expect(resolve(.waitlist) == alerts(.waitlist))
        let client = UUID()
        #expect(resolve(.client(id: client)) == .init(tab: .clients, screen: .client(client)))
        #expect(resolve(.followUps(.reminders)) == .init(tab: .home, screen: .agenda(.followUps(.reminders))))
        #expect(resolve(.calendarToday) == .init(tab: .calendar, screen: .calendarToday))
        #expect(resolve(.recordsOwed) == .init(tab: .alerts, screen: .alertsFocus(.recordsOwed)))
        #expect(
            resolve(.mailboxItem(id: "ck-1")) == .init(tab: .alerts, screen: .alertsFocus(.mailboxItem(id: "ck-1")))
        )
        #expect(resolve(.appointment(id: visit)) == .init(tab: .calendar, screen: .agenda(.appointment(id: visit))))
    }

    @Test("An answer already filed opens its review (F16), a health form its answers; one still in the mailbox, Alerts")
    func filedItems() {
        let client = UUID()
        let response = UUID()
        let form = UUID()
        let lookup = NotificationDestination.Lookup(
            pendingRequestIDs: [], rescheduleRequestIDs: [:], appointmentIDs: [:],
            filedItems: [
                "item-1": .answer(clientID: client, responseID: response),
                "item-3": .healthForm(clientID: client, formID: form)
            ]
        )
        #expect(
            NotificationDestination.resolve(.mailboxItem(id: "item-1"), lookup: lookup)
                == .init(tab: .clients, screen: .formResponse(clientID: client, responseID: response))
        )
        #expect(
            NotificationDestination.resolve(.mailboxItem(id: "item-3"), lookup: lookup)
                == .init(tab: .clients, screen: .healthAnswer(clientID: client, formID: form))
        )
        #expect(
            NotificationDestination.resolve(.mailboxItem(id: "item-2"), lookup: lookup)
                == .init(tab: .alerts, screen: .alertsFocus(.mailboxItem(id: "item-2")))
        )
    }

    @Test("Opening selects the tab and puts the one screen on its stack; a tap is handed out once")
    func navigationOpens() {
        let navigation = MainNavigation()
        navigation.open(resolve(.waitlist))
        #expect(navigation.selection == .alerts)
        #expect(navigation.alertsPath.count == 1)
        navigation.open(resolve(.calendarToday), now: TestClock.now)
        #expect(navigation.selection == .calendar)
        #expect(navigation.calendarPath.isEmpty)
        #expect(navigation.calendarDay == TestClock.now, "Your day shows today, not the day she left (JOURNEY-05)")
        navigation.open(resolve(.mailboxItem(id: "ck-1")))
        #expect(navigation.selection == .alerts)
        #expect(navigation.alertsPath.isEmpty, "a place on the list, nothing pushed")
        #expect(navigation.alertsFocus == .mailboxItem(id: "ck-1"))
        navigation.reset()
        #expect(navigation.alertsPath.isEmpty)
        #expect(navigation.alertsFocus == nil)

        let taps = NotificationTapService()
        taps.receive(userInfo: ["kind": "waitlist"])
        #expect(taps.take() == .waitlist)
        #expect(taps.take() == nil)
        taps.receive(userInfo: ["nothing": "ours"])
        #expect(taps.pending == nil)
    }

    @Test("The review opens over the client's record, so Back lands there (P6)")
    func reviewOverRecord() {
        let navigation = MainNavigation()
        let client = UUID()
        navigation.open(.init(tab: .clients, screen: .formResponse(clientID: client, responseID: UUID())))
        #expect(navigation.selection == .clients)
        #expect(navigation.clientsPath.count == 2)
    }
}
