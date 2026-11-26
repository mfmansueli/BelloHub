//
//  BlockTimeViewModelTests+Edit.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// WORK-13: a block opened to change, removed, and a holiday longer than the fourteen chips.
extension BlockTimeViewModelTests {
    @Test("A block opened to change starts as it was and is replaced on save, never doubled (WORK-13)")
    func editReplaces() async throws {
        let world = try await CalendarWorld.make()
        let old = makeBlock(start: friday("14:00"))
        try await world.timeBlocks.block([old])
        let model = BlockTimeViewModel(
            day: nil, timeZoneID: "America/Sao_Paulo", appointments: world.appointments, timeBlocks: world.timeBlocks,
            bookingSetup: world.bookingSetup, vault: world.vault, editing: old, now: { TestClock.now }
        )
        #expect(model.selectedDays == [friday("00:00")])
        #expect(model.scope == .someHours && model.startMinutes == 14 * 60)
        await model.loadAsync()
        model.scope = .wholeDay

        #expect(await model.saveAsync(reasonText: "Course"))

        let stored = try await world.timeBlocks.blocks(in: range(world))
        #expect(stored.count == 1 && stored.first?.id != old.id && stored.first?.reason == "Course")
        #expect(stored.first?.startsAt == friday("00:00"))
    }

    @Test("Remove block in edit mode frees the time")
    func editRemoves() async throws {
        let world = try await CalendarWorld.make()
        let old = makeBlock(start: friday("14:00"))
        try await world.timeBlocks.block([old])
        let model = BlockTimeViewModel(
            day: nil, timeZoneID: "America/Sao_Paulo", appointments: world.appointments, timeBlocks: world.timeBlocks,
            bookingSetup: world.bookingSetup, vault: world.vault, editing: old, now: { TestClock.now }
        )
        #expect(await model.removeEditedBlock())
        #expect(model.phase == .removed)
        #expect(try await world.timeBlocks.blocks(in: range(world)).isEmpty)
    }

    @Test("Several days in a row closes every day of a holiday longer than the chips, capped at 180 days (WORK-13)")
    func longRange() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world)
        await model.loadAsync()
        model.usesRange = true
        model.setRange(start: friday("00:00"), end: TestClock.date("2026-10-31 00:00"))
        #expect(model.chosenDays.count == 30 && model.chosenDays.first == friday("00:00"))

        #expect(await model.saveAsync(reasonText: "Holiday"))

        let long = DateInterval(start: TestClock.date("2026-10-01 00:00"), end: TestClock.date("2026-11-30 00:00"))
        #expect(try await world.timeBlocks.blocks(in: long).count == 30)
        model.setRange(start: friday("00:00"), end: TestClock.date("2027-12-31 00:00"))
        #expect(model.chosenDays.count == BlockTimeViewModel.maxRangeDays)
    }
}
