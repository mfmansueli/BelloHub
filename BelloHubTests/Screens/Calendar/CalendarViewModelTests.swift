//
//  CalendarViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarViewModel")
@MainActor
struct CalendarViewModelTests {
    private func makeModel(_ world: CalendarWorld, vault: VaultService? = nil) -> CalendarViewModel {
        CalendarViewModel(
            timeZoneID: "America/Sao_Paulo", firstWeekday: 2, appointments: world.appointments,
            timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup, vault: vault ?? world.vault,
            now: TestClock.now
        )
    }

    private func started(_ world: CalendarWorld) async -> CalendarViewModel {
        let model = makeModel(world)
        model.startListening()
        await Wait.untilMain { !model.isLoading }
        return model
    }

    @Test("It starts on today, in the business zone, in the day mode")
    func start() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        #expect(model.selectedDay == TestClock.date("2026-10-01 00:00") && model.mode == .day)
        #expect(model.isLoading)
        #expect(model.weekDays.count == 7 && model.weekDays.first == TestClock.date("2026-09-28 00:00"))
    }

    @Test("Listening delivers the week's visits and blocks, and the client names")
    func listening() async throws {
        let world = try await CalendarWorld.make()
        let visit = makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00"))
        try await world.appointments.book(visit)
        try await world.timeBlocks.block([makeBlock(start: friday("14:00"))])
        let model = await started(world)
        await Wait.untilMain { model.blocks.count == 1 && !model.clients.isEmpty }
        #expect(model.appointments.map(\.id) == [visit.id])
        #expect(model.visits(on: TestClock.date("2026-10-01 00:00")).map(\.id) == [visit.id])
        #expect(model.clientName(of: visit) == "Ana Costa")
        let bands = model.layout(for: friday("00:00")).bands
        #expect(bands.contains { if case .blocked = $0.kind { true } else { false } })
        model.stopListening()
    }

    @Test("A change in the vault reaches the calendar without reloading")
    func live() async throws {
        let world = try await CalendarWorld.make()
        let model = await started(world)
        #expect(model.appointments.isEmpty)
        let visit = makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00"))
        try await world.appointments.book(visit)
        #expect(await Wait.untilMain { model.appointments.count == 1 })
        _ = try await world.appointments.cancel(id: visit.id, by: .professional, policy: .standard, now: TestClock.now)
        #expect(await Wait.untilMain { model.visits(on: model.selectedDay).isEmpty })
        model.stopListening()
    }

    @Test("Stepping moves a day in the day mode and a week in the week mode, and reads the new week")
    func stepping() async throws {
        let world = try await CalendarWorld.make()
        let model = await started(world)
        model.step(by: 1)
        #expect(model.selectedDay == friday("00:00"))
        model.step(by: -2)
        #expect(model.selectedDay == TestClock.date("2026-09-30 00:00"))
        model.mode = .week
        model.step(by: 1)
        #expect(model.selectedDay == TestClock.date("2026-10-07 00:00"))
        let nextWeek = makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-08 10:00"))
        try await world.appointments.book(nextWeek)
        #expect(await Wait.untilMain { model.appointments.map(\.id) == [nextWeek.id] })
        model.goToToday(now: TestClock.now)
        #expect(model.selectedDay == TestClock.date("2026-10-01 00:00"))
        model.stopListening()
    }

    @Test("Selecting a day inside the week does not restart the reading; another week does")
    func selecting() async throws {
        let world = try await CalendarWorld.make()
        let model = await started(world)
        model.select(day: TestClock.date("2026-10-03 18:00"))
        #expect(model.selectedDay == TestClock.date("2026-10-03 00:00"))
        #expect(!model.isLoading)
        model.select(day: TestClock.date("2026-10-12 09:00"))
        #expect(model.selectedDay == TestClock.date("2026-10-12 00:00"))
        model.stopListening()
    }

    @Test("A cancelled visit leaves the calendar and a no-show stays")
    func cancelledHidden() async throws {
        let world = try await CalendarWorld.make()
        let day = TestClock.date("2026-10-01 00:00")
        try await world.appointments.book(makeVisit(start: TestClock.date("2026-10-01 10:00"), status: .cancelled))
        let missed = makeVisit(start: TestClock.date("2026-10-01 11:00"), status: .noShow)
        try await world.appointments.book(missed)
        let model = await started(world)
        #expect(model.visits(on: day).map(\.id) == [missed.id])
    }

    @Test("The weeks on each side are read with the one shown, so a swipe lands on a ready page")
    func neighboursReady() async throws {
        let world = try await CalendarWorld.make()
        let model = await started(world)
        #expect(model.isLoaded(TestClock.date("2026-10-08 00:00")), "next week")
        #expect(model.isLoaded(TestClock.date("2026-09-24 00:00")), "last week")
        #expect(!model.isLoaded(TestClock.date("2026-10-15 00:00")), "two weeks away")
        model.select(day: TestClock.date("2026-10-08 00:00"))
        #expect(!model.isLoading, "the next week shows at once, without the skeleton")
        #expect(await Wait.untilMain { model.isLoaded(TestClock.date("2026-10-15 00:00")) })
        model.stopListening()
    }

    @Test("The day's line, free time and dots come from the visits, her hours and her shortest service")
    func dayReading() async throws {
        let world = try await CalendarWorld.make(availability: makeAvailability(breaks: [], bufferMinutes: 0))
        try await world.appointments.book(makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00")))
        let model = await started(world)
        await Wait.untilMain { model.appointments.count == 1 && model.services.count == 2 }
        let today = TestClock.date("2026-10-01 00:00")
        let brief = model.brief(for: today, now: TestClock.now)
        #expect(brief.clients == 1 && brief.isToday)
        let windows = model.freeWindows(on: today, now: TestClock.now)
        #expect(windows.map(\.interval.end).contains(TestClock.date("2026-10-01 15:00")))
        #expect(windows.last?.interval.start == TestClock.date("2026-10-01 16:00"))
        #expect(model.occupancy(weekOf: today, now: TestClock.now)[today]?.level == .low)
        #expect(model.works(on: today) && !model.works(on: TestClock.date("2026-10-05 00:00")))
        model.stopListening()
    }

    @Test("A visit shows what she wrote to remember at the client's last visit")
    func reminders() async throws {
        let world = try await CalendarWorld.make()
        var earlier = TreatmentRecord(clientID: world.ana.id, serviceName: "Glow", createdAt: TestClock.days(-30),
                                      performedAt: TestClock.days(-30))
        earlier.nextVisitReminder = "Lighter pressure near the eyes"
        try await world.repository.save(earlier)
        let visit = makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00"))
        let other = makeVisit(clientID: world.beatriz.id, start: TestClock.date("2026-10-01 16:00"))
        try await world.appointments.book(visit)
        try await world.appointments.book(other)
        let model = await started(world)
        #expect(await Wait.untilMain { model.reminder(for: visit) == "Lighter pressure near the eyes" })
        #expect(model.reminder(for: other) == nil)
        model.stopListening()
    }

    @Test("A whole-day booking starts at her first working time, or nine o'clock on a day off")
    func bookingStart() async throws {
        let world = try await CalendarWorld.make(availability: makeAvailability(startMinutes: 10 * 60))
        let model = makeModel(world)
        #expect(model.bookingStart(on: friday("00:00")) == friday("10:00"))
        #expect(model.bookingStart(on: TestClock.date("2026-10-05 00:00")) == TestClock.date("2026-10-05 09:00"))
    }

    @Test("The visible hours are the same for every day of the week, so the week grid lines up")
    func sharedScale() async throws {
        let world = try await CalendarWorld.make()
        try await world.appointments.book(makeVisit(start: TestClock.date("2026-10-01 07:30")))
        let model = await started(world)
        let thursday = model.layout(for: TestClock.date("2026-10-01 00:00"))
        let saturday = model.layout(for: TestClock.date("2026-10-03 00:00"))
        #expect(thursday.window.duration == saturday.window.duration)
        #expect(thursday.hourMarks.count == saturday.hourMarks.count)
        model.stopListening()
    }

    @Test("Appearing again, back from a visit, keeps the week on screen: no skeleton, no second reading (WORK-12)")
    func appearingAgain() async throws {
        let world = try await CalendarWorld.make()
        let visit = makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00"))
        try await world.appointments.book(visit)
        let model = await started(world)
        await Wait.untilMain { model.appointments.count == 1 }
        model.startListening()
        #expect(!model.isLoading)
        #expect(model.appointments.map(\.id) == [visit.id])
        model.stopListening()
    }

    @Test("Stopping forgets everything that was read")
    func stopping() async throws {
        let world = try await CalendarWorld.make()
        try await world.appointments.book(makeVisit(clientID: world.ana.id, start: TestClock.date("2026-10-01 15:00")))
        let model = await started(world)
        await Wait.untilMain { !model.clients.isEmpty }
        model.stopListening()
        #expect(model.appointments.isEmpty && model.blocks.isEmpty && model.clients.isEmpty && model.isLoading)
        model.startListening()
        #expect(await Wait.untilMain { !model.isLoading && model.appointments.count == 1 })
        model.stopListening()
    }

    @Test("A vault that cannot be opened says so instead of loading forever")
    func unavailable() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world, vault: VaultService(repository: nil))
        model.startListening()
        #expect(model.errorMessage != nil && !model.isLoading)
    }

    // MARK: - Business time zone (fix-reschedule-day)

    @Test("A day's open hours are drawn in the calendar's zone, whatever zone her hours were saved in",
          arguments: ZoneMismatch.all)
    func businessZone(_ zones: ZoneMismatch) async throws {
        let world = try await CalendarWorld.make(availability: zones.availability)
        let model = CalendarViewModel(
            timeZoneID: zones.business, firstWeekday: 2, appointments: world.appointments,
            timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup, vault: world.vault, now: TestClock.now
        )
        let layout = model.layout(for: zones.day)
        #expect(layout.day == zones.day)
        #expect(layout.workingWindows == [DateInterval(start: zones.at("09:00"), end: zones.at("18:00"))])
        #expect(
            model.visibleMinutes(forWeekOf: zones.day) == CalendarDayLayout.VisibleMinutes(start: 9 * 60, end: 18 * 60)
        )
    }

    // MARK: - Pages (D118)

    @Test("A day next to the shown one is a page turn, the same day nothing, any other a jump")
    func selectChanges() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        #expect(model.select(day: model.selectedDay) == .none)
        #expect(model.select(day: friday("09:00")) == .page(forward: true))
        #expect(model.select(day: TestClock.date("2026-10-01 00:00")) == .page(forward: false))
        #expect(model.select(day: TestClock.date("2026-10-06 00:00")) == .jump)
    }

    @Test("The pages stay built around their anchor until a day lands beyond them")
    func pageAnchor() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        let anchor = model.pageAnchor
        model.select(day: TestClock.date("2026-11-20 00:00"))
        #expect(model.pageAnchor == anchor)
        #expect(model.pages.contains(model.selectedPage))
        model.select(day: TestClock.date("2028-02-01 00:00"))
        #expect(model.pageAnchor == TestClock.date("2028-02-01 00:00"))
        #expect(model.pages.contains(model.selectedPage))
    }

    @Test("A page is the day in the day mode and the week's first day in the week mode")
    func selectedPage() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        #expect(model.selectedPage == TestClock.date("2026-10-01 00:00"))
        model.mode = .week
        #expect(model.selectedPage == TestClock.date("2026-09-28 00:00"))
        #expect(model.select(day: TestClock.date("2026-10-03 00:00")) == .none, "same week, same page")
        #expect(model.selectedPage == TestClock.date("2026-09-28 00:00"))
    }

    @Test("A swipe to the next week keeps the weekday; in the day mode it shows that day")
    func showPage() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        model.showPage(friday("00:00"))
        #expect(model.selectedDay == friday("00:00"))
        model.mode = .week
        model.showPage(TestClock.date("2026-10-05 00:00"))
        #expect(model.selectedDay == TestClock.date("2026-10-09 00:00"))
        model.shiftWeek(by: -1)
        #expect(model.selectedDay == friday("00:00"))
    }

    @Test("Today has nothing to do while today's page is shown")
    func showingToday() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        #expect(model.isShowingToday(now: TestClock.now))
        model.step(by: 1)
        #expect(!model.isShowingToday(now: TestClock.now))
        model.mode = .week
        #expect(model.isShowingToday(now: TestClock.now), "Friday is in today's week")
        model.goToToday(now: TestClock.now)
        #expect(model.selectedDay == TestClock.date("2026-10-01 00:00"))
    }
}
