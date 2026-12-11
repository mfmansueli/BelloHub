//
//  NotePlace.swift
//  BelloHub
//

import Foundation

/// Where a note she writes is read again (client-and-visit canvas CV-R8, D278): the live line "Shows in: …" under every
/// note field (`BelloNoteField(appearsIn:)`), so she knows before she types who reads it and when. One case per
/// place; the tracks add theirs (an answer's note, a correction, a plan's note) with their own words.
enum NotePlace: Hashable, Sendable {
    /// About › Important to know: on the record and at the top of Before you start, at every visit.
    case importantToKnow
    /// The appointment's own note: Before you start, on that day only (`day` as the screen formats it).
    case appointmentDay(String)
    /// A visit's notes: this visit, and "Last time" at the next one.
    case visit

    /// The live line under the note.
    var appearsIn: LocalizedStringResource {
        switch self {
        case .importantToKnow:
            LocalizedStringResource(
                "note.appearsIn.importantToKnow",
                defaultValue: "Shows in: About › Important to know, and at the top of Before you start, at every visit."
            )
        case .appointmentDay(let day):
            LocalizedStringResource(
                "note.appearsIn.appointmentDay", defaultValue: "Shows in: Before you start, only on \(day)."
            )
        case .visit:
            LocalizedStringResource(
                "note.appearsIn.visit", defaultValue: "Shows in: this visit, and in “Last time” at the next one."
            )
        }
    }
}
