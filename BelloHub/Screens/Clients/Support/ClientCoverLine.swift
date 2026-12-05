//
//  ClientCoverLine.swift
//  BelloHub
//

import Foundation

/// The one line under a client's name on her record (C3): the visit that matters now. Pure.
enum ClientCoverLine: Equatable, Sendable {
    /// Her visit is today, booked, under way or done.
    case today(at: Date, service: String)
    case next(at: Date, isConfirmed: Bool)
    /// Opens that visit, or the form when nothing is written.
    case last(BeforeVisitSummary.LastTime)
    case firstTime

    /// `visits` are the ones so far, with or without a booking: the same rule as the card before a visit.
    static func make(snapshot: ClientProfileSnapshot, visits: BeforeVisitSummary.Visits) -> ClientCoverLine {
        if let today = snapshot.todayAppointment {
            return .today(at: today.startsAt, service: today.serviceName)
        }
        if let next = snapshot.nextAppointment {
            return .next(at: next.startsAt, isConfirmed: next.status == .confirmed)
        }
        if let last = BeforeVisitSummary.last(visits).first ?? snapshot.lastVisit.map({ .unwritten($0) }) {
            return .last(last)
        }
        return .firstTime
    }

    /// The line's parts in her language; the view joins them.
    func parts(formatters: Formatters, locale: Locale, now: Date) -> [String] {
        switch self {
        case let .today(date, service):
            return [day(date, formatters: formatters, locale: locale, now: now), service]
        case let .next(date, isConfirmed):
            let state: LocalizedStringResource = isConfirmed
                ? "clientProfile.next.confirmed" : "clientProfile.next.booked"
            return [day(date, formatters: formatters, locale: locale, now: now), state.resolved(in: locale)]
        case .last(let last):
            let day = formatters.recentDate(last.date, now: now)
            let last = LocalizedStringResource("beforeVisit.lastTime", defaultValue: "Last time · \(day)")
            return [last.resolved(in: locale)]
        case .firstTime:
            return [LocalizedStringResource("beforeVisit.firstTime").resolved(in: locale)]
        }
    }

    private func day(_ date: Date, formatters: Formatters, locale: Locale, now: Date) -> String {
        formatters.dayAndTime(
            date, now: now, today: LocalizedStringResource("clientProfile.today").resolved(in: locale),
            tomorrow: LocalizedStringResource("clientProfile.tomorrow").resolved(in: locale)
        )
    }
}
