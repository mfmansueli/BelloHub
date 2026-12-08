//
//  RescheduleRequestViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("RescheduleRequestViewModel")
struct RescheduleRequestViewModelTests {
    private func makeModel() async -> (RescheduleRequestViewModel, InboxRig) {
        let booking = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 1)
        let request = makeRescheduleRequest(bookingID: "bk-1", currentStart: booking.startsAt, hoursBefore: 19)
        let rig = InboxRig(repository: FakeInboxRepository(bookings: [booking], requests: [request]))
        await rig.start()
        return (
            RescheduleRequestViewModel(requestID: request.id, sync: rig.sync, appointments: rig.appointments), rig
        )
    }

    @Test("Accepting moves the visit and the request ends accepted")
    func accept() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(model.phase == .open)
        model.accept()
        #expect(await Wait.untilMain { model.phase == .accepted })
        #expect(await rig.repository.writes == ["respondRescheduleRequest:rr-1:true"])
    }

    @Test("Her own Accept is no news: the moved booking does not come back to her as booking activity (JOURNEY-19)")
    func acceptIsNotNews() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        model.accept()
        #expect(await Wait.untilMain { model.phase == .accepted })
        let moved = await Wait.untilMain {
            rig.sync.snapshot.booking(id: "bk-1")?.rescheduleCount == 1
                && BookingActivity.make(changes: rig.sync.snapshot.unseenChanges, visitIDs: [:], now: TestClock.now)
                    .isEmpty
        }
        #expect(moved, "the move is read and marked seen")
    }

    @Test("When the asked time is taken first, it says so and only declining is left")
    func slotTaken() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await rig.repository.setRescheduleOutcome(.slotTaken)
        model.accept()
        #expect(await Wait.untilMain { model.phase == .slotTaken })
        model.accept()
        #expect(await rig.repository.writes.count == 1, "a taken time cannot be accepted again")
        model.decline()
        #expect(await Wait.untilMain { model.phase == .declined })
    }

    @Test("A taken time leads to Reschedule of her visit of the booking (HOME-06)")
    func chooseAnotherTime() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(await Wait.untilMain { model.visitID != nil }, "the booking is on her calendar after the sync")
        #expect(model.visitID == rig.sync.visitIDs["bk-1"])
    }

    @Test("The request shows the face of the client whose visit it is (D167)")
    func clientOfTheVisit() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(await Wait.untilMain { model.visitID != nil }, "the booking is on her calendar after the sync")
        await model.loadAsync()
        let visitID = try #require(model.visitID)
        let visit = try await rig.appointments.appointment(id: visitID)
        #expect(model.clientID != nil)
        #expect(model.clientID == visit?.clientID)
    }

    @Test("Her calendar at the asked time is read: free, or another visit (HOME-06)")
    func calendarLine() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        await model.loadAsync()
        #expect(model.requestedTime == .free)
        let request = try #require(model.request)
        var other = makeAppointment(clientID: UUID(), daysFromNow: 0, status: .booked)
        other.startsAt = request.requestedStart
        other.endsAt = request.requestedEnd
        try await rig.appointments.book(other)
        await model.loadAsync()
        #expect(model.requestedTime == .otherVisit)
    }

    @Test("A visit canceled on the web closes the request: no answer, no card (JOURNEY-16)")
    func visitCanceled() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        var cancelled = try #require(model.booking)
        cancelled.status = .cancelledByClient
        cancelled.updatedAt = TestClock.now
        await rig.repository.replace(cancelled)
        await rig.sync.syncAsync()
        #expect(model.phase == .visitChanged)
        #expect(rig.sync.snapshot.pendingReschedules.isEmpty)
    }

    @Test("An answer the server refuses because the request was closed says so, not an error (JOURNEY-16)")
    func refusedAsClosed() async throws {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        // The server closed it because the client canceled the visit; this device has not synced since. Without the
        // server's side the sync that follows the refusal read the request back as pending, and the test raced it.
        var cancelled = try #require(model.booking)
        cancelled.status = .cancelledByClient
        cancelled.updatedAt = TestClock.now
        await rig.repository.replace(cancelled)
        await rig.repository.setWriteFailure(.rejected)
        model.decline()
        #expect(await Wait.untilMain { model.phase == .visitChanged })
        #expect(model.errorMessage == nil)
        #expect(rig.sync.snapshot.pendingReschedules.isEmpty)
    }

    @Test("The timing reads her rules from the booking it moves")
    func timing() async {
        let (model, rig) = await makeModel()
        defer { rig.cleanUp() }
        #expect(model.timing?.freeWindowHours == 24 && model.timing?.isLate == true)
        #expect(model.booking?.id == "bk-1")
    }
}
