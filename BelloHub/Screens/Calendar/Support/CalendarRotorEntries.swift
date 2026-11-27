//
//  CalendarRotorEntries.swift
//  BelloHub
//

import Foundation

/// The stops of the calendar's custom VoiceOver rotors (accessibility-excellence.md section 3, item 1): "Visits" jumps
/// visit to visit in time order, "Free times" jumps to the whole working hours still free, so she runs her day in a
/// few flicks instead of swiping through every hour. Pure.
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

    /// The free whole working hours of the day that are not over (`CalendarDayLayout.freeHourIndices`), in order:
    /// each stop is the hour row that says "Add an appointment at 10:00".
    static func freeTimes(_ layout: CalendarDayLayout, now: Date, formatters: Formatters) -> [RotorEntry] {
        layout.freeHourIndices(now: now).sorted().compactMap { index in
            guard layout.hourMarks.indices.contains(index) else { return nil }
            return RotorEntry(id: hourID(index), label: formatters.time(layout.hourMarks[index]))
        }
    }

    /// The id an hour row of the day timeline carries, for the scroll and for the rotor.
    static func hourID(_ index: Int) -> String {
        "calendar.hour.\(index)"
    }
}
