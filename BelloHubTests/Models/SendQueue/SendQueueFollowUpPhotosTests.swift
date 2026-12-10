//
//  SendQueueFollowUpPhotosTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// P8 (D248, canvas F14): follow-up photos planned after a visit enter "To send" on their day, alone, outside "Send
/// one by one", and leave once a form link went to the client.
@Suite("SendQueuePlanner follow-up photos")
struct SendQueueFollowUpPhotosTests {
    private let lia = makeQueueClient()
    private let recordID = makeID(840)
    private let formID = makeID(841)

    private func plan(due text: String) -> FollowUpPhotoPlan {
        FollowUpPhotoPlan(
            recordID: recordID, clientID: lia.id, formID: formID, serviceName: "Peel",
            plannedAt: TestClock.days(-7), dueDay: TestClock.calendar().startOfDay(for: TestClock.date(text))
        )
    }

    @Test("Due on its day at 10:00 for 3 days, with her form")
    func dueOnItsDay() throws {
        let item = try #require(SendQueueFixture(clients: [lia], photoPlans: [plan(due: "2026-10-01 00:00")])
            .items(.followUpPhotos).first)
        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == TestClock.date("2026-10-04 10:00"))
        #expect(item.photoFormID == formID)
        #expect(item.occurrence == MessageOccurrence.followUpPhotos(recordID: recordID))
    }

    @Test("Never merged with the day's message, never in Send one by one")
    func alone() throws {
        let visit = makeAppointment(clientID: lia.id, daysFromNow: 1, status: .booked)
        var fixture = SendQueueFixture(clients: [lia], photoPlans: [plan(due: "2026-10-01 00:00")])
        fixture.appointments = [visit]
        let queue = fixture.make()
        let photos = try #require(queue.all.first { $0.kind == .followUpPhotos })
        #expect(photos.mergedKinds.isEmpty)
        #expect(!queue.oneByOne.contains { $0.kind == .followUpPhotos })
    }

    @Test("A form link sent to her from its day on counts as sent")
    func sentByTheSheet() throws {
        var fixture = SendQueueFixture(clients: [lia], photoPlans: [plan(due: "2026-10-01 00:00")])
        fixture.messageLogs = [MessageLog(
            id: UUID(), clientID: lia.id, channel: .whatsapp, template: "formLink",
            openedAt: TestClock.date("2026-10-01 11:00")
        )]
        let item = try #require(fixture.items(.followUpPhotos).first)
        #expect(item.openedAt == TestClock.date("2026-10-01 11:00"))
    }

    @Test("The days she may choose stop at a link's 30 days; the day counts from the visit")
    func days() {
        let calendar = TestClock.calendar()
        #expect(FollowUpPhotoRules.dayOptions.max() == 30 && FollowUpPhotoRules.dayOptions.contains(7))
        #expect(FollowUpPhotoRules.dueDay(after: TestClock.date("2026-10-01 15:00"), days: 7, calendar: calendar)
                == TestClock.date("2026-10-08 00:00"))
    }
}
