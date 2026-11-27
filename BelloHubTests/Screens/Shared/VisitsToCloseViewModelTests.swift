//
//  VisitsToCloseViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("VisitsToCloseViewModel")
@MainActor
struct VisitsToCloseViewModelTests {
    @Test("Mark completed closes the past visit through the calendar")
    func complete() async throws {
        let service = AppointmentService(repository: InMemoryClientRecordRepository())
        let visit = makeAppointment(clientID: UUID(), daysFromNow: -1, status: .booked)
        try await service.book(visit)
        let model = VisitsToCloseViewModel(appointments: service, now: { TestClock.now })

        await model.completeAsync(visit.id)

        #expect(try await service.appointment(id: visit.id)?.status == .completed)
        #expect(model.errorMessage == nil && model.closingIDs.isEmpty)
    }

    @Test("Mark completed raises Visit completed with Undo, and Undo reopens the visit (W33)")
    func completeOffersUndo() async throws {
        // The vault stamps changes with the test clock, so the 15-minute undo window is measured from the same time.
        let service = AppointmentService(repository: InMemoryClientRecordRepository(clock: { TestClock.now }))
        let visit = makeAppointment(clientID: UUID(), daysFromNow: -1, status: .booked)
        try await service.book(visit)
        let toasts = ToastProbe()
        let model = VisitsToCloseViewModel(appointments: service, toasts: toasts.service, now: { TestClock.now })

        await model.completeAsync(visit.id)

        #expect(toasts.current?.message == AgendaToast.visitCompleted)
        #expect(toasts.current?.action?.title == .undo)
        toasts.tapAction()
        #expect(await Wait.untilMain { toasts.current?.message == AgendaToast.reopened })
        #expect(try await service.appointment(id: visit.id)?.status == .booked)
    }

    @Test("A calendar that cannot be written says so, and the error can be dismissed")
    func failure() async {
        let model = VisitsToCloseViewModel(
            appointments: AppointmentService(vault: VaultService(repository: nil)), now: { TestClock.now }
        )
        await model.completeAsync(UUID())
        #expect(model.errorMessage != nil)
        model.dismissError()
        #expect(model.errorMessage == nil)
    }
}
