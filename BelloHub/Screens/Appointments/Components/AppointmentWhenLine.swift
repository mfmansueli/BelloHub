//
//  AppointmentWhenLine.swift
//  BelloHub
//

import SwiftUI

/// "Today, 16:00 · Deep cleansing": when and what, under the client's name (9C).
struct AppointmentWhenLine: View {
    let appointment: Appointment
    let formatters: Formatters
    let now: Date
    @Environment(\.locale) private var locale

    var body: some View {
        Text(
            verbatim: "\(when) · \(appointment.serviceName)",
            spokenAs: [
                when, appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)
            ],
            locale: locale
        )
        .font(Typography.meta)
        .foregroundStyle(Palette.ink2)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var when: String {
        let day = formatters.visitDay(
            appointment.startsAt, now: now, today: LocalizedStringResource("appointment.today").resolved(in: locale),
            tomorrow: LocalizedStringResource("appointment.tomorrow").resolved(in: locale)
        )
        return "\(day), \(formatters.time(appointment.startsAt))"
    }
}
