//
//  AppointmentViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AppointmentViewModel")
@MainActor
struct AppointmentViewModelTests {
    private func makeModel(_ store: AppointmentTestStore, visitID: UUID) -> AppointmentViewModel {
        AppointmentViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault, profile: store.profile,
            setup: store.setup, catalogProvider: FakeHealthFormCatalogProvider(), now: { [now = store.now] in now }
        )
    }

    @Test("The detail loads the visit, its glance, the client's no-show standing and the actions for the moment")
    func loadsAnUpcomingVisit() async {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 48)
        let model = makeModel(store, visitID: visit.id)

        await model.refreshAsync()

        #expect(!model.isLoading)
        #expect(model.visit?.appointment.id == visit.id)
        #expect(model.checklist != nil)
        #expect(model.noShow?.counted == 0)
        #expect(model.layout?.primary == .beforeYouStart)
        #expect(model.reminder == .notSent)
        #expect(!model.showsNoShowHistory)
    }

    @Test("A visit whose time has passed is completed from the detail")
    func completesAPastVisit() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: -3)
        let model = makeModel(store, visitID: visit.id)
        await model.refreshAsync()
        #expect(model.layout?.primary == .complete)

        await model.completeAsync()

        #expect(model.actionErrorMessage == nil)
        #expect(model.visit?.appointment.status == .completed)
        #expect(try await store.visit(visit.id)?.status == .completed)
        #expect(model.layout?.primary == .registerVisit)
    }

    @Test("A Mark completed tapped by mistake is undone right after, and the visit can be closed again")
    func undoesAMistakenComplete() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: -3)
        let model = makeModel(store, visitID: visit.id)
        await model.refreshAsync()
        await model.completeAsync()
        #expect(model.layout?.secondary == [.undoComplete])

        await model.reopenAsync()

        #expect(model.actionErrorMessage == nil)
        #expect(try await store.visit(visit.id)?.status == .booked)
        #expect(model.layout?.primary == .complete)
        #expect(!model.offersToRegister)
    }

    @Test("An undo tapped after its window says it can only be undone right after the change, and stays closed")
    func undoTooLate() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: -3)
        try await store.appointments.complete(id: visit.id, now: store.now)
        let later = store.now.addingTimeInterval(AppointmentTransitions.undoWindow + 60)
        let model = AppointmentViewModel(
            appointmentID: visit.id, appointments: store.appointments, vault: store.vault, profile: store.profile,
            setup: store.setup, catalogProvider: FakeHealthFormCatalogProvider(), now: { later }
        )
        await model.refreshAsync()

        await model.reopenAsync()

        #expect(model.actionErrorMessage == "This can only be undone right after the change.")
        #expect(try await store.visit(visit.id)?.status == .completed)
        #expect(model.layout?.secondary.contains(.undoComplete) == false)
    }

    @Test("A no-show of a link visit undone: the server forgets the mark and confirms the booking again")
    func undoesANoShowOfALinkVisit() async throws {
        let store = await AppointmentTestStore()
        let reporter = RecordingLinkChanges()
        store.appointments.linkChanges = reporter
        let visit = await store.save(hoursFromNow: -3, bookingID: "bk-9")
        try await store.appointments.markNoShow(id: visit.id, forgive: false, now: store.now)
        let model = makeModel(store, visitID: visit.id)
        await model.refreshAsync()
        #expect(model.layout?.secondary == [.undoNoShow])
        #expect(model.layout?.primary == .bookAgain)

        await model.reopenAsync()

        #expect(try await store.visit(visit.id)?.status == .booked)
        #expect(reporter.changes.last
            == .noShowUndone(bookingID: "bk-9", clientID: store.client.id, markID: visit.id))
    }

    @Test("An upcoming visit cannot be completed early")
    func upcomingVisitIsNotCompleted() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 48)
        let model = makeModel(store, visitID: visit.id)
        await model.refreshAsync()

        await model.completeAsync()

        #expect(try await store.visit(visit.id)?.status == .booked)
    }

    @Test("The history row shows when she missed this visit or has misses counting")
    func showsNoShowHistoryWhenThereIsSomethingToSee() async {
        let store = await AppointmentTestStore()
        await store.save(hoursFromNow: -24 * 10, status: .noShow)
        let visit = await store.save(hoursFromNow: 48)
        let model = makeModel(store, visitID: visit.id)

        await model.refreshAsync()

        #expect(model.noShow?.counted == 1)
        #expect(model.showsNoShowHistory)
    }

    @Test("An unknown visit says it is missing")
    func missingVisit() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store, visitID: UUID())
        await model.refreshAsync()
        #expect(model.isMissing)
        #expect(model.visit == nil)
        #expect(model.layout == nil)
    }

    @Test("She confirmed ends No answer yet, and a link visit tells the booking site (D62-8)")
    func sheConfirmed() async throws {
        let store = await AppointmentTestStore()
        let reporter = RecordingLinkChanges()
        store.appointments.linkChanges = reporter
        var visit = await store.save(hoursFromNow: 24, bookingID: "bk-7")
        visit.reminderSentAt = store.now.addingTimeInterval(-3_600)
        await store.repository.save(visit)
        let model = makeModel(store, visitID: visit.id)
        await model.refreshAsync()
        guard case .waiting = model.reminder else {
            Issue.record("expected No answer yet, got \(model.reminder)")
            return
        }

        await model.markClientConfirmedAsync()

        #expect(model.reminder == .confirmed(at: store.now))
        #expect(try await store.visit(visit.id)?.clientConfirmedAt == store.now)
        #expect(reporter.changes.last == .clientConfirmed(bookingID: "bk-7"))
    }

}
