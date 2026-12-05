//
//  FreeWindows.swift
//  BelloHub
//

import Foundation

/// A free stretch of a day where her shortest service still fits, with the start times she can book in it.
struct FreeWindow: Equatable, Identifiable, Sendable {
    let interval: DateInterval
    /// The bookable starts inside it, in time order (never empty).
    let starts: [Date]

    var id: Date { interval.start }

    /// The first start she can book in it.
    var firstStart: Date { starts.first ?? interval.start }

    /// The start a tap at `time` books: the latest one at or before it, or the first.
    func start(near time: Date) -> Date {
        starts.last { $0 <= time } ?? starts.first ?? interval.start
    }
}

/// The free stretches of a day: her working hours less every visit that holds its time (and the finished ones), her
/// breaks and her blocks, kept only where at least one start of her **shortest active service** is free by the same
/// rule as her booking page (`OpenTimes`, D56: the time between clients, with the 30 minutes of a home visit, each
/// visit's extra and processing time, "Keep my day compact"). Each starts at its first bookable start (after the time
/// between clients, and from now on today); a day that is over has none. The line under the week strip says them
/// ("free 16:00–18:00") and the day timeline draws them as dashed blocks that book at a tap, so a time shown free is
/// one she can book. As in `OpenTimes`, the two
/// limits that only protect her from clients (minimum notice, how far ahead) do not apply to her own agenda. Pure.
enum FreeWindows {
    struct Input: Sendable {
        var settings: AvailabilitySettings
        var appointments: [Appointment]
        var blocks: [TimeBlock]
        var services: [Service]
        var now: Date
    }

    /// The length a free stretch must hold when she has no active service: an hour, as This week counts.
    static let fallbackMinutes = 60

    /// Her shortest active service, the visit a free stretch must hold.
    static func shortestService(_ services: [Service]) -> Service? {
        services.filter(\.isActive)
            .min { ServiceOptionRules.shortestMinutes($0) < ServiceOptionRules.shortestMinutes($1) }
    }

    static func windows(on day: Date, _ input: Input, days: CalendarDays) -> [FreeWindow] {
        let settings = input.settings.inTimeZone(days.calendar.timeZone)
        let shortest = shortestService(input.services)
        let request = OpenTimes.Request(
            durationMinutes: shortest.map(ServiceOptionRules.shortestMinutes) ?? fallbackMinutes, settings: settings,
            appointments: input.appointments, blocks: input.blocks, now: input.now, services: input.services,
            timing: shortest?.visitTiming ?? .noExtraTime
        )
        let starts = OpenTimes.slots(on: day, request)
        guard !starts.isEmpty else { return [] }
        let dayInterval = days.interval(of: day)
        let busy = busyStretches(in: dayInterval, input, settings: settings)
        var windows: [FreeWindow] = []
        for working in FreeSlotsCalculator.workingWindows(on: day, settings: settings) {
            for stretch in subtract(busy, from: working) {
                let inside = starts.filter { $0 >= stretch.start && $0 < stretch.end }
                // A stretch begins at its first bookable start: after the time between clients that follows a visit,
                // and from now on today, so the time a block says is free is time she can book.
                guard let first = inside.first else { continue }
                windows.append(FreeWindow(interval: DateInterval(start: first, end: stretch.end), starts: inside))
            }
        }
        return windows
    }

    // MARK: - Private

    /// What takes the day's time: visits that hold it or were done (a no-show's or a cancelled visit's time is free
    /// again, as in `OpenTimes`), breaks and blocks.
    private static func busyStretches(
        in day: DateInterval, _ input: Input, settings: AvailabilitySettings
    ) -> [DateInterval] {
        let visits = input.appointments
            .filter { $0.status != .cancelled && $0.status != .noShow }
            .map(\.interval)
        let breaks = FreeSlotsCalculator.breakWindows(on: day.start, settings: settings).map(\.interval)
        return (visits + breaks + input.blocks.map(\.interval))
            .filter { $0.intersection(with: day) != nil }
            .sorted { $0.start < $1.start }
    }

    /// `window` less every busy stretch, in time order.
    private static func subtract(_ busy: [DateInterval], from window: DateInterval) -> [DateInterval] {
        var free: [DateInterval] = []
        var cursor = window.start
        for stretch in busy where stretch.end > cursor && stretch.start < window.end {
            if stretch.start > cursor { free.append(DateInterval(start: cursor, end: stretch.start)) }
            cursor = max(cursor, stretch.end)
        }
        if cursor < window.end { free.append(DateInterval(start: cursor, end: window.end)) }
        return free
    }
}
