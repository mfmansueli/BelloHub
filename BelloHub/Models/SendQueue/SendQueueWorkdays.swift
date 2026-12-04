//
//  SendQueueWorkdays.swift
//  BelloHub
//

import Foundation

/// Which days she works, for the send queue: a day with working hours (`FreeSlotsCalculator.workingWindows`, the one
/// owner of her hours and days off) that no block covers whole. A message never falls on a day off, a vacation or a
/// blocked day (canvas fila-envio-2026-12). Without any hours at all every day counts, so the queue never goes silent.
/// Pure.
struct SendQueueWorkdays: Sendable {
    let availability: AvailabilitySettings
    let blocks: [TimeBlock]
    let calendar: Calendar

    /// How far a search for a working day looks before it gives up (a long vacation).
    static let searchDays = 60

    /// No hours and no blocks: every day is a working day (previews, a workspace still being set up).
    static func always(calendar: Calendar) -> SendQueueWorkdays {
        SendQueueWorkdays(
            availability: AvailabilitySettings(
                weekly: [], breaks: [], daysOff: [], bufferMinutes: 0, minNoticeHours: 0, maxDaysAhead: 0,
                timeZoneID: calendar.timeZone.identifier
            ),
            blocks: [], calendar: calendar
        )
    }

    func isWorking(_ date: Date) -> Bool {
        guard !availability.weekly.isEmpty else { return !isBlockedWhole(date) }
        let windows = FreeSlotsCalculator.workingWindows(on: date, settings: availability)
        guard !windows.isEmpty else { return false }
        return windows.contains { window in
            !blocks.contains { $0.interval.start <= window.start && $0.interval.end >= window.end }
        }
    }

    /// The day itself when she works then, else the last working day before it; nil when none is near.
    func lastWorking(onOrBefore date: Date) -> Date? {
        let start = calendar.startOfDay(for: date)
        for offset in 0...Self.searchDays {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: start) else { return nil }
            if isWorking(day) { return day }
        }
        return nil
    }

    /// The day itself when she works then, else the first working day after it; nil when none is near.
    func firstWorking(onOrAfter date: Date) -> Date? {
        let start = calendar.startOfDay(for: date)
        for offset in 0...Self.searchDays {
            guard let day = calendar.date(byAdding: .day, value: offset, to: start) else { return nil }
            if isWorking(day) { return day }
        }
        return nil
    }

    /// A day with no hours set is blocked whole only when one block covers the whole day.
    private func isBlockedWhole(_ date: Date) -> Bool {
        let start = calendar.startOfDay(for: date)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return false }
        return blocks.contains { $0.interval.start <= start && $0.interval.end >= end }
    }
}
