//
//  DayBriefText.swift
//  BelloHub
//

import Foundation

/// How a `DayBrief` and a day's `DayOccupancy` are said: the line under the week strip ("4 clients today · free
/// 16:00–18:00"), what VoiceOver reads for a day of the strip ("24 clients, almost full") and the heading of a day in
/// the week grid. One owner for these words, so the strip, the line and the week say a day the same way.
struct DayBriefText {
    let formatters: Formatters
    /// Her word for the people she serves: the count says "4 patients" when she chose patients.
    var term: ClientTerm = .client

    private var locale: Locale { formatters.locale }

    /// The heading VoiceOver reads for a day of the week grid:
    /// "Wednesday, November 25, 4 clients, free 16:00 to 18:00".
    func heading(_ day: Date, brief: DayBrief) -> String {
        SpokenLabel.join([formatters.weekdayDayMonth(day)] + parts(brief), locale: locale)
    }

    /// The visible line, its parts joined with " · ".
    func line(_ brief: DayBrief) -> String {
        parts(brief).joined(separator: " · ")
    }

    /// `part` as the line shows it: a stretch of time never breaks at its dash ("12:00 PM–" over "6:00 PM"), so a
    /// long line wraps between the stretches. Word joiners: nothing to see, nothing to hear.
    static func unbroken(_ part: String) -> String {
        part.replacingOccurrences(of: "–", with: "\u{2060}–\u{2060}")
    }

    /// The same line as VoiceOver reads it: the parts joined with the language's own pause.
    func spoken(_ brief: DayBrief) -> String {
        SpokenLabel.join(parts(brief), locale: locale)
    }

    /// A day of the week strip after its date: how many clients and how full ("24 clients, almost full"), "Day off",
    /// or the count alone for a day that is over.
    func occupancy(_ brief: DayBrief, reading: DayOccupancy.Reading?) -> String {
        if brief.free == .dayOff, brief.clients == 0 { return resolve(dayOffAlone) }
        let level: String? = switch (brief.free, reading?.level) {
        case (.over, _), (.dayOff, _), (_, nil), (_, .some(.empty)): nil
        case (_, .some(.full)): resolve(reading?.noRoom == true ? full : LocalizedStringResource(
            "calendar.occupancy.almostFull", defaultValue: "almost full", locale: locale
        ))
        case (_, .some(.half)): resolve(LocalizedStringResource(
            "calendar.occupancy.half", defaultValue: "about half full", locale: locale
        ))
        case (_, .some(.low)): resolve(LocalizedStringResource(
            "calendar.occupancy.low", defaultValue: "mostly free", locale: locale
        ))
        }
        let off = brief.free == .dayOff ? resolve(dayOff) : nil
        return SpokenLabel.join([count(brief), level, off], locale: locale)
    }

    // MARK: - Parts

    /// The line's parts in order: the count, then what is free (or "Day off" alone).
    func parts(_ brief: DayBrief) -> [String] {
        if brief.free == .dayOff, brief.clients == 0 { return [resolve(dayOffAlone)] }
        // Nothing booked and no room (a day she blocked whole): "fully booked" would contradict the count.
        if brief.free == .full, brief.clients == 0 { return [count(brief)] }
        return [count(brief), free(brief.free)].compactMap { $0 }
    }

    private func count(_ brief: DayBrief) -> String {
        let count = brief.clients
        if count == 0 {
            // Without her word for clients: "Nothing booked yet" reads right for patients and students too.
            return brief.free == .over
                ? resolve(LocalizedStringResource("calendar.summary.none", defaultValue: "No visits", locale: locale))
                : resolve(LocalizedStringResource(
                    "calendar.summary.noneYet", defaultValue: "Nothing booked yet", locale: locale
                ))
        }
        // The counted noun is her own word with the language's plural rules (`ClientTerm.countText`).
        let counted = term.countText(count, in: locale)
        guard brief.isToday else { return counted }
        return resolve(LocalizedStringResource(
            "calendar.summary.countToday", defaultValue: "\(counted) today", locale: locale
        ))
    }

    private func free(_ free: DayBrief.Free) -> String? {
        switch free {
        case .over: return nil
        case .dayOff: return resolve(dayOff)
        case .full: return resolve(full)
        case .allDay:
            return resolve(LocalizedStringResource(
                "calendar.summary.freeAllDay", defaultValue: "free all day", locale: locale
            ))
        case .stretches(let stretches):
            guard let first = stretches.first else { return nil }
            let start = formatters.time(first.start)
            let end = formatters.time(first.end)
            guard stretches.count > 1 else {
                return resolve(LocalizedStringResource(
                    "calendar.summary.freeOne", defaultValue: "free \(start)–\(end)", locale: locale
                ))
            }
            let secondStart = formatters.time(stretches[1].start)
            let secondEnd = formatters.time(stretches[1].end)
            return resolve(LocalizedStringResource(
                "calendar.summary.freeTwo",
                defaultValue: "free \(start)–\(end) and \(secondStart)–\(secondEnd)", locale: locale
            ))
        case .many(let count, let firstStart):
            let first = formatters.time(firstStart)
            return resolve(LocalizedStringResource(
                "calendar.summary.freeMany", defaultValue: "\(count) free slots, first at \(first)", locale: locale
            ))
        }
    }

    private var full: LocalizedStringResource {
        LocalizedStringResource("calendar.summary.full", defaultValue: "fully booked", locale: locale)
    }

    private var dayOff: LocalizedStringResource {
        LocalizedStringResource("calendar.summary.dayOff", defaultValue: "day off", locale: locale)
    }

    private var dayOffAlone: LocalizedStringResource {
        LocalizedStringResource("calendar.summary.dayOffAlone", defaultValue: "Day off", locale: locale)
    }

    /// In right-to-left languages the system wraps each argument in isolate marks, which keep a time whole inside the
    /// visible line; `SpokenLabel.join` drops them from what VoiceOver reads.
    private func resolve(_ resource: LocalizedStringResource) -> String {
        String(localized: resource)
    }
}
