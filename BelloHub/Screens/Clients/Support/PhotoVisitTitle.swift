//
//  PhotoVisitTitle.swift
//  BelloHub
//

import Foundation

/// The title of one visit's photos on the record's Photos: "Dec 3 · Lash lifting", as short as the canvas draws it
/// (ficha-2026-12, FC-08), so Filter fits on the same line. The long "Registered Dec 4 · visit day not noted" made a
/// three-line title. An old record with no visit day keeps the same short title, on the day it was written, and says
/// so on a quieter line under it, in the words History uses for the same case.
struct PhotoVisitTitle: Equatable {
    /// "Dec 3": the visit's day, or the day the record was written when the visit day was not noted.
    let day: String
    /// "Dec 3 · Lash lifting"; the day alone when the service has no name.
    let title: String
    /// "Registered that day, no visit date", only when the visit day was not noted.
    let note: String?

    static func make(
        visitDate: RecordVisitDate, service: String, formatters: Formatters, now: Date, locale: Locale
    ) -> PhotoVisitTitle {
        let day = formatters.recentDate(visitDate.date, now: now)
        let service = service.trimmingCharacters(in: .whitespacesAndNewlines)
        let note = visitDate.isVisitDay
            ? nil
            : LocalizedStringResource("clientRecord.visit.writtenThatDay").resolved(in: locale)
        return PhotoVisitTitle(day: day, title: service.isEmpty ? day : "\(day) · \(service)", note: note)
    }
}
