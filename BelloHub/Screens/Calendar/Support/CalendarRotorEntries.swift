//
//  CalendarRotorEntries.swift
//  BelloHub
//

import Foundation

/// The stops of the calendar's custom VoiceOver rotors (accessibility-excellence.md section 3, item 1): "Visits" jumps
/// visit to visit in time order, "Free time" jumps to the free stretches still ahead (the dashed blocks), so she runs
/// her day in a few flicks instead of swiping through every hour. Pure.
enum CalendarRotorEntries {
    /// The visits shown, earliest first: "10:00, Camila Rocha, Glow Facial", with the day in front on the week
    /// ("Thursday, November 26, 10:00, …"), where the rotor crosses days.
    static func visits(
        _ appointments: [Appointment], clientName: (Appointment) -> String, formatters: Formatters, withDay: Bool
    ) -> [RotorEntry] {
        appointments
            .sorted { ($0.startsAt, $0.id.uuidString) < ($1.startsAt, $1.id.uuidString) }
            .map { appointment in
                let day = withDay ? formatters.weekdayDayMonth(appointment.startsAt) : nil
                let time = formatters.time(appointment.startsAt)
                let parts = [day, time, clientName(appointment), appointment.serviceName]
                return RotorEntry(
                    id: appointment.id.uuidString, label: SpokenLabel.join(parts, locale: formatters.locale)
                )
            }
    }

    /// The free stretches of the day (`FreeWindows`, from now on), in order: each stop is the dashed block that says
    /// "Free, 16:00 to 18:00" and books at a double tap.
    static func freeTimes(_ windows: [FreeWindow], formatters: Formatters) -> [RotorEntry] {
        windows.enumerated().map { index, window in
            RotorEntry(id: freeID(index), label: (window.interval.start..<window.interval.end).formatted(
                Date.IntervalFormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                         timeZone: formatters.timeZone).hour().minute()
            ))
        }
    }

    /// The id a free block of the day timeline carries, for the rotor.
    static func freeID(_ index: Int) -> String {
        "calendar.free.\(index)"
    }

    /// The id an hour row of the day timeline carries, for the scroll and for the rotor.
    static func hourID(_ index: Int) -> String {
        "calendar.hour.\(index)"
    }
}
