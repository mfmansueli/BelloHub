//
//  CalendarVisitText.swift
//  BelloHub
//

import Foundation

/// How the calendar says a visit in words: the time span, the status, and the one sentence VoiceOver reads for a block
/// of the grid (client, service, day, time and status, so a dense week grid is as clear as the day view).
struct CalendarVisitText {
    let formatters: Formatters

    /// "09:00 – 10:15", written the locale's way.
    func span(_ appointment: Appointment) -> String {
        let style = Date.IntervalFormatStyle(
            locale: formatters.locale, calendar: formatters.calendar, timeZone: formatters.timeZone
        ).hour().minute()
        return (appointment.startsAt..<max(appointment.endsAt, appointment.startsAt)).formatted(style)
    }

    func statusTitle(_ status: AppointmentStatus) -> LocalizedStringResource {
        switch status {
        case .booked: LocalizedStringResource("calendar.visit.status.booked", defaultValue: "Booked")
        case .confirmed: LocalizedStringResource("calendar.visit.status.confirmed", defaultValue: "Confirmed")
        case .completed: LocalizedStringResource("calendar.visit.status.completed", defaultValue: "Completed")
        case .cancelled: LocalizedStringResource("calendar.visit.status.cancelled", defaultValue: "Canceled")
        case .noShow: LocalizedStringResource("calendar.visit.status.noShow", defaultValue: "No-show")
        }
    }

    /// "Ana Costa, Brazilian Glow, Wednesday, September 30, 15:00 – 16:30, Confirmed".
    func accessibilityLabel(for appointment: Appointment, clientName: String) -> String {
        let name = clientName.isEmpty ? String(localized: LocalizedStringResource(
            "calendar.visit.unknownClient", defaultValue: "Client", locale: formatters.locale
        )) : clientName
        let status = String(localized: statusTitle(appointment.status).localized(in: formatters.locale))
        let day = formatters.weekdayDayMonth(appointment.startsAt)
        // Cleaned: in right-to-left languages the system wraps each argument in isolate marks (SpokenLabel).
        let label = SpokenLabel.clean(String(localized: LocalizedStringResource(
            "calendar.visit.accessibility",
            defaultValue: "\(name), \(appointment.serviceName), \(day), \(span(appointment)), \(status)",
            locale: formatters.locale
        )))
        // D116: the block shows a house; VoiceOver hears the chip's word.
        guard appointment.isHomeVisit else { return label }
        let homeVisit = String(localized: LocalizedStringResource(
            "appointment.homeVisit.chip", defaultValue: "Home visit", locale: formatters.locale
        ))
        return "\(label), \(homeVisit)"
    }

    /// What a visit block flags with its badge (WORK-20): the booking page refused her last move, or never received or
    /// rejected a visit she added. Nil for a visit that needs nothing, and for one that no longer holds its time.
    static func attention(of appointment: Appointment) -> LocalizedStringResource? {
        guard appointment.status.holdsTime else { return nil }
        if appointment.moveRefusal != nil { return LocalizedStringResource("appointment.moveRefused.title") }
        switch appointment.manualBookingSyncIssue {
        case .conflict: return LocalizedStringResource("appointment.manualSync.conflict.title")
        case .failed: return LocalizedStringResource("appointment.manualSync.failed.title")
        case nil: return nil
        }
    }

    /// The block's VoiceOver label with what its badge flags, so the warning is heard and not only seen, and what she
    /// wrote to remember for the visit ("Remember, ask about the new shade"), which the block only marks.
    func accessibilityLabel(
        withAttentionFor appointment: Appointment, clientName: String, reminder: String? = nil
    ) -> String {
        let base = accessibilityLabel(for: appointment, clientName: clientName)
        let attention = Self.attention(of: appointment).map { String(localized: $0.localized(in: formatters.locale)) }
        return SpokenLabel.join([base, attention, rememberLabel(reminder)], locale: formatters.locale)
    }

    /// "Remember, ask about the new shade": the mark's word, then her note.
    func rememberLabel(_ reminder: String?) -> String? {
        guard let reminder else { return nil }
        let word = String(localized: LocalizedStringResource("calendar.visit.toRemember", locale: formatters.locale))
        return SpokenLabel.join([word, reminder], locale: formatters.locale)
    }

    /// What an hour row or a free block says to VoiceOver: "Add an appointment at 10:00".
    func addLabel(at date: Date) -> String {
        SpokenLabel.clean(String(localized: LocalizedStringResource(
            "calendar.slot.add", defaultValue: "Add an appointment at \(formatters.time(date))",
            locale: formatters.locale
        )))
    }
}
