//
//  NotificationRouteTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI
import Testing

@Suite("NotificationRoute")
struct NotificationRouteTests {
    @Test("Server pushes: a request, other booking events, reschedule, waitlist and the mailbox")
    func serverPayloads() {
        func route(_ info: [String: String]) -> NotificationRoute? { NotificationRoute(userInfo: info) }
        #expect(route(["kind": "booking", "id": "b1", "event": "request"]) == .bookingRequest(id: "b1"))
        #expect(route(["kind": "booking", "id": "b1", "event": "moved"]) == .booking(id: "b1"))
        #expect(route(["kind": "bookingLate", "id": "b2"]) == .booking(id: "b2"))
        #expect(route(["kind": "bookingConfirmed", "id": "b3"]) == .booking(id: "b3"))
        #expect(route(["kind": "rescheduleRequest", "id": "b4"]) == .rescheduleRequest(bookingID: "b4"))
        #expect(route(["kind": "waitlist", "id": "w1"]) == .waitlist)
        #expect(route(["kind": "mailbox"]) == .alerts)
        // D67: the server's "Something new from a client" opens the item's card once the phone opened it.
        #expect(route(["kind": "mailbox", "id": "ck-1", "alerted": "1"]) == .mailboxItem(id: "ck-1"))
        #expect(route(["kind": "booking"]) == .alerts, "no id: Alerts")
        #expect(route(["aps": "x"]) == nil)
    }

    @Test("The iPhone's own notifications round-trip through their payload")
    func localPayloads() {
        let visit = UUID()
        let next = PlannedNotification(
            id: "bello.nextVisit.x", kind: .nextVisit, fireDate: TestClock.now, title: "t", body: "b",
            targetID: visit.uuidString
        )
        #expect(NotificationRoute(userInfo: next.userInfo) == .appointment(id: visit))
        func route(_ kind: LocalNotificationKind) -> NotificationRoute? {
            NotificationRoute(userInfo: NotificationRoute.userInfo(local: kind.rawValue))
        }
        #expect(route(.birthday) == .followUps(.birthdays))
        #expect(route(.dailySummary) == .calendarToday)
        #expect(route(.remindersReady) == .followUps(.reminders))
        #expect(route(.recordsToWrite) == .recordsOwed)
        #expect(route(.followUpsDue) == .followUps(.returns))
        let reminded = UUID()
        let reminder = NotificationRoute.userInfo(
            local: LocalNotificationKind.checkInReminder.rawValue, id: reminded.uuidString
        )
        #expect(NotificationRoute(userInfo: reminder) == .client(id: reminded))
        let client = UUID()
        let form = NotificationRoute.userInfo(local: NotificationRoute.healthFormKind, id: client.uuidString)
        #expect(NotificationRoute(userInfo: form) == .client(id: client))
        // P6 (F16): an alert that names its answer opens it.
        let answer = UUID()
        let named = NotificationRoute.userInfo(
            local: NotificationRoute.formAnswerKind, id: client.uuidString, answerID: answer.uuidString
        )
        #expect(NotificationRoute(userInfo: named) == .formResponse(clientID: client, responseID: answer))
        let health = NotificationRoute.userInfo(
            local: NotificationRoute.healthFormKind, id: client.uuidString, answerID: answer.uuidString
        )
        #expect(NotificationRoute(userInfo: health) == .healthAnswer(clientID: client, formID: answer))
        let checkIn = NotificationRoute.userInfo(local: NotificationRoute.checkInKind, id: "ck-1")
        #expect(NotificationRoute(userInfo: checkIn) == .mailboxItem(id: "ck-1"))
        let bare = NotificationRoute.userInfo(local: NotificationRoute.checkInKind)
        #expect(NotificationRoute(userInfo: bare) == .alerts)
    }

    @Test("A check-in reminder set from a note opens that note over the client's record (JOURNEY-14)")
    @MainActor
    func checkInReminderOpensTheNote() {
        let client = UUID(), note = UUID()
        let planned = PlannedNotification(
            id: "bello.checkIn", kind: .checkInReminder, fireDate: TestClock.now, title: "", body: "",
            targetID: client.uuidString, noteID: note.uuidString
        )
        #expect(NotificationRoute(userInfo: planned.userInfo) == .incident(clientID: client, incidentID: note))
        let destination = NotificationDestination.resolve(
            .incident(clientID: client, incidentID: note), lookup: .init()
        )
        #expect(destination.tab == .clients)
        #expect(destination.screen == .incident(clientID: client, incidentID: note))

        let navigation = MainNavigation()
        navigation.open(destination)
        #expect(navigation.selection == .clients && navigation.clientsPath.count == 1)
        #expect(navigation.clientsRecordSheet == .incidentDetail(clientID: client, incidentID: note))
    }

    @Test("A paused client's try opens Alerts (JOURNEY-07)")
    func bookingAttemptOpensAlerts() {
        #expect(NotificationRoute(userInfo: ["kind": "bookingAttempt", "id": "a1"]) == .alerts)
        #expect(PushEvent(userInfo: ["kind": "bookingAttempt"], wasOpened: false)?.kind == .bookingAttempt)
    }
}
