//
//  SendQueueFixture.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// One planner run with a fixed `now` (Thursday 2026-10-01 12:00, São Paulo) and Maria's week (Tuesday to
/// Saturday, 09:00 to 19:00): Sunday and Monday are days off.
struct SendQueueFixture {
    var now = TestClock.now
    var appointments: [Appointment] = []
    var clients: [Client] = []
    var services: [Service] = []
    var reactionNotes: [IncidentFollowUpMark] = []
    var formLinks: [FormLink] = []
    var photoPlans: [FollowUpPhotoPlan] = []
    var messageLogs: [MessageLog] = []
    var decisions: [String: SendQueueDecision] = [:]
    var optOuts: Set<String> = []
    var prefs = NotificationPrefs.standard
    var blocks: [TimeBlock] = []
    var availability = makeAvailability()
    let calendar = TestClock.calendar()

    var workdays: SendQueueWorkdays {
        SendQueueWorkdays(availability: availability, blocks: blocks, calendar: calendar)
    }

    var input: SendQueuePlanner.Input {
        SendQueuePlanner.Input(
            appointments: appointments, clients: clients, services: services, reactionNotes: reactionNotes,
            formLinks: formLinks, photoPlans: photoPlans, messageLogs: messageLogs, decisions: decisions,
            optOuts: optOuts, prefs: prefs, workdays: workdays, now: now, calendar: calendar
        )
    }

    func make() -> SendQueue {
        SendQueuePlanner.make(input)
    }

    /// Every item of one kind, wherever it sits.
    func items(_ kind: SendQueueKind) -> [SendQueueItem] {
        make().all.filter { $0.kind == kind }
    }
}

/// A fictional client with a phone number unless told otherwise.
func makeQueueClient(
    name: String = "Lia Moura", phone: String? = "+5511955550101", birthday: Birthday? = nil,
    remindersEnabled: Bool = true
) -> Client {
    Client(
        name: name, phoneE164: phone, birthday: birthday, remindersEnabled: remindersEnabled,
        createdAt: TestClock.days(-300)
    )
}

/// A visit at a São Paulo wall-clock time ("2026-10-02 14:00"), booked two weeks before unless told otherwise.
func makeQueueVisit(
    _ client: Client, at text: String, minutes: Int = 60, status: AppointmentStatus = .booked,
    bookedAt: Date? = nil, serviceID: UUID? = nil, cancelledAt: Date? = nil, cancelledBy: CancelledBy? = nil
) -> Appointment {
    let start = TestClock.date(text)
    return Appointment(
        clientID: client.id, serviceID: serviceID, serviceName: "Glow Facial", startsAt: start,
        endsAt: start.addingTimeInterval(TimeInterval(minutes * 60)), status: status, cancelledAt: cancelledAt,
        cancelledBy: cancelledBy, createdAt: bookedAt ?? TestClock.days(-14, from: start)
    )
}
