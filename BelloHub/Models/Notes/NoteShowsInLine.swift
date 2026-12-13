//
//  NoteShowsInLine.swift
//  BelloHub
//

import Foundation

/// The live line under the note for one visit (decision 6, CV-NA1, CV-NA8, D318): where she reads it again, then "Only
/// you see it." because those screens also show the message the client gets. Before a day is picked the place has no
/// date yet. A note the client wrote on the booking page (D278) says no "only you": the client wrote it. One owner for
/// New appointment and Edit appointment.
enum NoteShowsInLine {
    /// `day` as the screen formats it, nil while no time is chosen.
    static func text(day: String?, byClient: Bool, locale: Locale) -> String {
        let noDay = LocalizedStringResource(
            "newAppointment.note.live", defaultValue: "Shows in: Before you start, on the day."
        )
        let place = day.map { NotePlace.appointmentDay($0).appearsIn } ?? noDay
        var parts = [resolved(place, in: locale)]
        if !byClient {
            parts.append(resolved(LocalizedStringResource("appointment.note.onlyYou", defaultValue: "Only you see it."),
                                  in: locale))
        }
        return parts.joined(separator: " ")
    }

    private static func resolved(_ resource: LocalizedStringResource, in locale: Locale) -> String {
        var resource = resource
        resource.locale = locale
        return String(localized: resource)
    }
}
