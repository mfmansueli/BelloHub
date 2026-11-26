//
//  BlockListViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The time she closed from today on (WORK-13): every block ahead in time order, live from the vault, so a block made
/// or changed in the sheet above shows at once. A block is opened to change or remove it in Block time.
@MainActor
@Observable
final class BlockListViewModel {
    private(set) var blocks: [TimeBlock] = []
    private(set) var isLoading = true
    private(set) var errorMessage: String?

    /// How far ahead the list reads: a year covers a holiday booked well ahead.
    static let horizonDays = 366

    let days: CalendarDays
    private let timeBlocks: TimeBlockService
    private let vault: VaultService
    private let now: @Sendable () -> Date
    private let listeners = TaskBag()

    init(
        timeZoneID: String, timeBlocks: TimeBlockService, vault: VaultService,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        days = CalendarDays(timeZone: TimeZone(identifier: timeZoneID) ?? .current)
        self.timeBlocks = timeBlocks
        self.vault = vault
        self.now = now
    }

    // MARK: - Listening

    func startListening() {
        guard vault.isAvailable else {
            errorMessage = String(interface: LocalizedStringResource("calendar.error.unavailable"))
            isLoading = false
            return
        }
        errorMessage = nil
        listeners.cancelAll()
        let today = days.start(of: now())
        let range = DateInterval(start: today, end: days.adding(days: Self.horizonDays, to: today))
        let stream = timeBlocks.stream(in: range)
        let moment = now()
        listeners.add([Task { [weak self] in
            for await list in stream {
                guard let self, !Task.isCancelled else { return }
                blocks = Self.ahead(list, now: moment)
                isLoading = false
            }
        }])
    }

    func stopListening() {
        listeners.cancelAll()
    }

    /// The blocks that have not ended, soonest first.
    static func ahead(_ blocks: [TimeBlock], now: Date) -> [TimeBlock] {
        blocks.filter { $0.endsAt > now }.sorted { ($0.startsAt, $0.id.uuidString) < ($1.startsAt, $1.id.uuidString) }
    }
}
