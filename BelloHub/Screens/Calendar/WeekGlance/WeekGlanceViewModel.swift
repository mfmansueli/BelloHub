//
//  WeekGlanceViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State of the "This week" screen (2.6): the numbers `WeekSummary` computes for the week of today (or a week before or
/// after it, WORK-21), and how many clients have not been back (`FollowUpPlanner`, the one owner of that rule). It
/// reads once, again on refresh, and again when a sheet opened from it closes.
@MainActor
@Observable
final class WeekGlanceViewModel {
    private(set) var summary: WeekSummary?
    private(set) var notReturnedCount = 0
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    /// Weeks from this one: -1 is last week, 1 is next week.
    private(set) var weekOffset = 0

    let days: CalendarDays
    private let appointments: AppointmentService
    private let timeBlocks: TimeBlockService
    private let bookingSetup: BookingSetupService
    private let vault: VaultService
    private let timeZoneID: String
    private let now: @Sendable () -> Date
    private var needsAnotherLoad = false

    init(
        timeZoneID: String, firstWeekday: Int = 2,
        appointments: AppointmentService, timeBlocks: TimeBlockService, bookingSetup: BookingSetupService,
        vault: VaultService, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        days = CalendarDays(timeZone: TimeZone(identifier: timeZoneID) ?? .current, firstWeekday: firstWeekday)
        self.timeZoneID = timeZoneID
        self.appointments = appointments
        self.timeBlocks = timeBlocks
        self.bookingSetup = bookingSetup
        self.vault = vault
        self.now = now
    }

    var weekInterval: DateInterval { days.weekInterval(containing: shownDay) }

    var isThisWeek: Bool { weekOffset == 0 }

    /// The start of today in the business zone ("Left today" opens it in Calendar).
    var today: Date { days.start(of: now()) }

    /// A day of the shown week.
    private var shownDay: Date { days.adding(days: 7 * weekOffset, to: days.start(of: now())) }

    /// Moves to the week before (-1) or after (1); 0 comes back to this week.
    func showWeek(offset: Int) {
        guard offset != weekOffset else { return }
        weekOffset = offset
        summary = nil
        load()
    }

    /// The visits of the shown week were read at least once.
    var hasLoaded: Bool { summary != nil }

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else {
            needsAnotherLoad = true
            return
        }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            if needsAnotherLoad {
                // A week change while reading: read the week she asked for now.
                needsAnotherLoad = false
                load()
            }
        }
        do {
            try await bookingSetup.load(timeZoneID: timeZoneID)
            let week = weekInterval
            let visits = try await appointments.appointments(in: week)
            let blocks = try await timeBlocks.blocks(in: week)
            let vaultData = try await readVault(until: week.end)
            summary = WeekSummary.make(
                WeekSummary.Input(
                    now: now(), settings: bookingSetup.availability.inTimeZone(days.calendar.timeZone),
                    appointments: visits, blocks: blocks,
                    shortestServiceMinutes: vaultData.shortestServiceMinutes, weekOf: shownDay,
                    services: vaultData.services
                ),
                days: days
            )
            notReturnedCount = FollowUpPlanner.winBack(
                clients: vaultData.clients, appointments: vaultData.everyone, services: vaultData.services,
                marks: vaultData.marks, now: now(), calendar: days.calendar
            ).count
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "weekGlance.error.load",
                defaultValue: "Couldn't open your week. Unlock your iPhone and try again."
            ))
        }
    }

    // MARK: - Vault

    /// What the week's numbers need from the vault: her services (the shortest active one sizes the open slots), and
    /// every client, visit and record mark for "not back". Empty without a vault.
    private struct VaultData {
        var shortestServiceMinutes = 60
        var everyone: [Appointment] = []
        var clients: [Client] = []
        var marks: [RecordMark] = []
        var services: [Service] = []
    }

    private func readVault(until end: Date) async throws -> VaultData {
        guard let repository = vault.repository else { return VaultData() }
        var data = VaultData()
        data.services = try await repository.services()
        data.shortestServiceMinutes = data.services.filter(\.isActive)
            .map(ServiceOptionRules.shortestMinutes).min() ?? 60
        data.clients = try await repository.allClients()
        let history = DateInterval(start: Date(timeIntervalSince1970: 0), end: end.addingTimeInterval(31_536_000))
        data.everyone = try await appointments.appointments(in: history)
        data.marks = try await repository.recordMarks()
        return data
    }
}
