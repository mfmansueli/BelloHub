//
//  BeforeVisitSummary.swift
//  BelloHub
//

import Foundation

/// What to read before a visit, in order: allergies (always whole), what is important, what to remember, and the last
/// time. One rule for Home, the appointment, the visit form and the client's record. It only repeats what she wrote.
struct BeforeVisitSummary: Equatable, Sendable {
    enum LastTime: Equatable, Sendable {
        /// The last visit has a finished record.
        case written(VisitSummary)
        /// The last visit has nothing written.
        case unwritten(Appointment)

        /// There is something to read that day.
        var isWritten: Bool {
            if case .written = self { true } else { false }
        }

        var date: Date {
            switch self {
            case .written(let visit): visit.visitDate.date
            case .unwritten(let booking): booking.startsAt
            }
        }

        var serviceName: String {
            switch self {
            case .written(let visit): visit.record.serviceName
            case .unwritten(let booking): booking.serviceName
            }
        }
    }

    /// The visits before this one, as the vault has them (`BeforeVisitReader`).
    struct Visits: Equatable, Sendable {
        /// The last finished visit, with its corrections applied.
        var previousVisit: VisitSummary?
        /// The last completed booking, written up or not.
        var lastBooking: Appointment?

        var isEmpty: Bool { previousVisit == nil && lastBooking == nil }
    }

    /// What the card writes: some lines whole, then as many as fit, and how many it leaves for About.
    struct Shown: Equatable, Sendable {
        var important: [ImportantToKnow.Part] = []
        var remember: [String] = []
        var hidden = 0
    }

    let important: ImportantToKnow
    /// What she left for this visit first, then the client's requests and preferences.
    let remember: [String]
    /// The latest visit before this one, and the last written one before it when the latest has nothing written.
    let last: [LastTime]

    /// How many lines each part shows, besides allergies and sensitivities.
    static let restShown = 2

    /// No visit before this one.
    var isFirstTime: Bool { last.isEmpty }
    /// Nothing about the client and no visit: the record shows no summary.
    var isEmpty: Bool { important.isEmpty && remember.isEmpty && last.isEmpty }
    /// Nothing is written about the client, whatever visits there were.
    var hasNothingNoted: Bool { important.isEmpty && remember.isEmpty }

    init(important: ImportantToKnow, remember: [String] = [], last: [LastTime] = []) {
        self.important = important
        var seen = Set<String>()
        self.remember = remember.compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty || !seen.insert(Self.key(trimmed)).inserted ? nil : trimmed
        }
        self.last = last
    }

    /// `remembersToday` is for a visit ahead: it starts with the note she left on the last one.
    init(client: Client, important: ImportantToKnow, visits: Visits, remembersToday: Bool) {
        let today = remembersToday ? visits.previousVisit?.rememberNextTime : nil
        self.init(
            important: important,
            remember: [today].compactMap { $0 } + client.recurringRequests + client.preferences,
            last: Self.last(previousVisit: visits.previousVisit, lastBooking: visits.lastBooking)
        )
    }

    /// The client's latest completed booking before `date`, for when no record was written.
    static func lastBooking(of clientID: UUID, before date: Date, in appointments: [Appointment]) -> Appointment? {
        appointments.filter { $0.clientID == clientID && $0.status == .completed && $0.startsAt < date }
            .max { $0.startsAt < $1.startsAt }
    }

    /// The card's lines. Allergies and sensitivities are whole; of the rest of each part, the first two lines. With
    /// `includesRemember` off (her record, where About is one tap away) what to remember is neither shown nor counted.
    func shown(includesRemember: Bool = true, limit: Int = Self.restShown) -> Shown {
        var shown = Shown()
        let rest = importantRest
        shown.important = alwaysWhole + rest.prefix(limit)
        shown.hidden = max(0, rest.count - limit)
        if includesRemember {
            shown.remember = Array(remember.prefix(limit))
            shown.hidden += max(0, remember.count - limit)
        }
        return shown
    }

    /// The short version (Home, the top of the visit form): allergies whole, then lines until there are `limit`.
    func brief(limit: Int, in locale: Locale) -> [String] {
        let rest = remember.map(ImportantToKnow.Part.note) + importantRest
        return (alwaysWhole + rest).prefix(limit).map { ImportantToKnow.text(of: $0, in: locale) }
    }

    /// How many of the short version's first lines are allergies and sensitivities.
    var briefAlerts: Int { alwaysWhole.count }

    /// Only the allergies and sensitivities, in one line; nil when there are none.
    func alert(in locale: Locale) -> String? {
        let parts = alwaysWhole.map { ImportantToKnow.text(of: $0, in: locale) }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// The short version starts with something to be careful about (an allergy or a sensitivity).
    var startsWithAlert: Bool { !alwaysWhole.isEmpty }

    /// One line about the last time, for Home: how the client felt, else the first thing written that day.
    func lastWords(in locale: Locale, list: ([String]) -> String) -> String? {
        guard case .written(let visit) = last.first else { return nil }
        for text in [visit.record.reaction, visit.record.resultDetail] {
            if let line = text?.split(whereSeparator: \.isNewline).first.map(String.init), !line.isEmpty { return line }
        }
        return LastVisitDetails.rows(for: visit.record, locale: locale, list: list).first?.value ?? visit.summary
    }

    // MARK: - Private

    private var alwaysWhole: [ImportantToKnow.Part] {
        important.parts.filter { part in
            switch part {
            case .allergies, .sensitivities: true
            case .field, .note: false
            }
        }
    }

    /// Her marked fields, the dated lines (the newest first), then the note's own lines.
    private var importantRest: [ImportantToKnow.Part] {
        let noteLines = (important.note ?? "").split(whereSeparator: \.isNewline)
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        return important.fields.map(ImportantToKnow.Part.field)
            + (important.lines.reversed() + noteLines).map(ImportantToKnow.Part.note)
    }

    /// The written visit; a completed booking more than a day after it, with nothing written, comes first.
    private static func last(previousVisit: VisitSummary?, lastBooking: Appointment?) -> [LastTime] {
        guard let visit = previousVisit else { return lastBooking.map { [.unwritten($0)] } ?? [] }
        let written = LastTime.written(visit)
        guard let lastBooking, visit.record.appointmentID != lastBooking.id,
              lastBooking.startsAt.timeIntervalSince(visit.visitDate.date) > 86_400 else { return [written] }
        return [.unwritten(lastBooking), written]
    }

    private static func key(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
    }
}
