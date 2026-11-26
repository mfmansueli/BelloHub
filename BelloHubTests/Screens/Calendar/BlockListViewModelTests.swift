//
//  BlockListViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BlockListViewModel")
@MainActor
struct BlockListViewModelTests {
    @Test("The list holds the blocks that have not ended, soonest first (WORK-13)")
    func ahead() {
        let past = makeBlock(start: TestClock.date("2026-09-30 10:00"))
        let later = makeBlock(start: TestClock.date("2026-10-20 10:00"))
        let soon = makeBlock(start: TestClock.date("2026-10-02 10:00"))
        #expect(BlockListViewModel.ahead([later, past, soon], now: TestClock.now).map(\.id) == [soon.id, later.id])
    }

    @Test("Listening delivers the blocks ahead, and a new one arrives without reloading")
    func listening() async throws {
        let world = try await CalendarWorld.make()
        try await world.timeBlocks.block([makeBlock(start: TestClock.date("2026-10-02 10:00"))])
        let model = BlockListViewModel(
            timeZoneID: "America/Sao_Paulo", timeBlocks: world.timeBlocks, vault: world.vault, now: { TestClock.now }
        )
        model.startListening()
        #expect(await Wait.untilMain { model.blocks.count == 1 && !model.isLoading })
        try await world.timeBlocks.block([makeBlock(start: TestClock.date("2026-12-24 00:00"))])
        #expect(await Wait.untilMain { model.blocks.count == 2 })
        model.stopListening()
    }
}
