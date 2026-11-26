//
//  NewAppointmentPlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Part of a plan" on New appointment (D62-9): booking the next session of a treatment plan.
@Suite("NewAppointmentViewModel: a treatment plan's session")
@MainActor
struct NewAppointmentPlanTests {
    /// Friday 2026-10-02, a working day of the test week.
    private let friday = TestClock.date("2026-10-02 10:00")

    private func savePlan(_ world: CalendarWorld, serviceID: UUID?, ending: SessionPlanEnding? = nil) async throws
        -> SessionPlan {
        let plan = SessionPlan(
            clientID: world.ana.id, name: "", serviceID: serviceID, serviceName: "Deep Cleansing", totalSessions: 4,
            intervalWeeks: 3, startDate: TestClock.days(-30), remindToRebook: true, ending: ending
        )
        try await world.repository.save(plan)
        return plan
    }

    private func loaded(
        _ world: CalendarWorld, startsAt: Date? = nil, prefill: NewAppointmentPrefill = NewAppointmentPrefill()
    ) async -> NewAppointmentViewModel {
        let model = NewAppointmentViewModel(
            clientID: world.ana.id, startsAt: startsAt, prefill: prefill, timeZoneID: "America/Sao_Paulo",
            appointments: world.appointments, timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup,
            vault: world.vault, catalogProvider: FakeHealthFormCatalogProvider(), now: { TestClock.now }
        )
        await model.loadAsync()
        return model
    }

    @Test("Book session from a plan opens on the plan, its service and its day, and books the visit into it")
    func booksIntoThePlan() async throws {
        let world = try await CalendarWorld.make()
        let plan = try await savePlan(world, serviceID: world.deep.id)
        let model = await loaded(
            world, prefill: NewAppointmentPrefill(serviceID: world.deep.id, sessionPlanID: plan.id, day: friday)
        )

        #expect(model.planChoices.map(\.id) == [plan.id])
        #expect(model.chosenPlanID == plan.id)
        #expect(model.selectedService?.id == world.deep.id)
        #expect(model.day == model.days.start(of: friday))

        model.selectTime(minutes: 10 * 60)
        #expect(await model.bookAsync())
        let stored = try await world.appointments.appointments(for: world.ana.id)
        #expect(stored.first?.sessionPlanID == plan.id)
    }

    @Test("A plan's day already past opens today")
    func pastDayOpensToday() async throws {
        let world = try await CalendarWorld.make()
        let plan = try await savePlan(world, serviceID: world.deep.id)
        let model = await loaded(
            world, prefill: NewAppointmentPrefill(sessionPlanID: plan.id, day: TestClock.days(-10))
        )

        #expect(model.day == model.days.start(of: TestClock.now))
    }

    @Test("Choosing a plan takes its service; choosing none books a visit in no plan")
    func choosingAPlan() async throws {
        let world = try await CalendarWorld.make()
        let plan = try await savePlan(world, serviceID: world.deep.id)
        let model = await loaded(world, startsAt: friday)
        #expect(model.chosenPlanID == nil && model.selectedService?.id == world.glow.id)

        model.selectPlan(plan.id)
        #expect(model.selectedService?.id == world.deep.id)

        model.selectPlan(nil)
        #expect(await model.bookAsync())
        #expect(try await world.appointments.appointments(for: world.ana.id).first?.sessionPlanID == nil)
    }

    @Test("An ended plan is not offered, and a prefill pointing at it books in no plan")
    func endedPlanIsNotOffered() async throws {
        let world = try await CalendarWorld.make()
        let plan = try await savePlan(world, serviceID: world.deep.id, ending: .stopped)
        let model = await loaded(world, startsAt: friday, prefill: NewAppointmentPrefill(sessionPlanID: plan.id))

        #expect(model.planChoices.isEmpty)
        #expect(model.chosenPlanID == nil)
    }

    @Test("Another client starts in no plan")
    func otherClient() async throws {
        let world = try await CalendarWorld.make()
        let plan = try await savePlan(world, serviceID: world.deep.id)
        let model = await loaded(world, startsAt: friday, prefill: NewAppointmentPrefill(sessionPlanID: plan.id))
        #expect(model.chosenPlanID == plan.id)

        model.selectClient(world.beatriz.id)

        #expect(model.chosenPlanID == nil && model.planChoices.isEmpty)
    }
}
