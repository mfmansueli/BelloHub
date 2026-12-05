//
//  Formatters+RecentMoment.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// "Today, 09:12", "Yesterday, 18:40" or "Dec 1, 09:12": when something arrived. In the business time zone, like
    /// every other date, so one answer never shows two times. `midSentence` writes "today" small.
    func recentMoment(_ date: Date, now: Date, midSentence: Bool = false) -> String {
        "\(relativeDay(date, now: now, midSentence: midSentence) ?? recentDate(date, now: now)), \(time(date))"
    }

    /// "Today", "Yesterday" or "Dec 1", alone; `midSentence` writes "today" small.
    func recentDay(_ date: Date, now: Date, midSentence: Bool = false) -> String {
        relativeDay(date, now: now, midSentence: midSentence) ?? recentDate(date, now: now)
    }

    /// "today" inside a sentence, or "Dec 1" on any other day.
    func todayOrRecentDate(_ date: Date, now: Date) -> String {
        let today = calendar.isDate(date, inSameDayAs: now) ? relativeDay(date, now: now, midSentence: true) : nil
        return today ?? recentDate(date, now: now)
    }

    /// iOS's own words for today and yesterday, in every language; nil for any other day.
    private func relativeDay(_ date: Date, now: Date, midSentence: Bool) -> String? {
        let days = calendar.dateComponents(
            [.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)
        ).day
        guard let days, days == 0 || days == -1,
              let sameDay = calendar.date(byAdding: .day, value: days, to: Date()) else { return nil }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        formatter.doesRelativeDateFormatting = true
        formatter.formattingContext = midSentence ? .middleOfSentence : .beginningOfSentence
        return formatter.string(from: sameDay)
    }
}
