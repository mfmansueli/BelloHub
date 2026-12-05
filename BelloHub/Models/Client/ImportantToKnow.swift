//
//  ImportantToKnow.swift
//  BelloHub
//

import Foundation

/// What she must not forget about a client before the visit: her allergies, what she registered as sensitive and her
/// private important note. One owner for "Important to know" (D126): the record's card shows every part on its own
/// line, and the compact client header of every flow about one client (`ClientSummaryHeader`) shows them as one line.
///
/// Only what she wrote: nothing is inferred from other notes, and nothing is a verdict (the app organizes her records,
/// it never judges them).
struct ImportantToKnow: Hashable, Sendable {
    /// One thing to know, in the order the card and the line show them.
    enum Part: Hashable, Sendable {
        case allergies([String])
        case sensitivities([String])
        /// A field of her own client record that she marked to show in "Important to know".
        case field(FieldEntry)
        case note(String)
    }

    /// The value of one of her own client-level record fields marked "show in Important to know" (MORE-1's
    /// `showsInImportant`; RECORD-1 stores the per-client values). A plain value, so any screen can feed it.
    struct FieldEntry: Hashable, Sendable {
        /// The field's name, as she wrote it.
        let label: String
        /// The client's answer, already as text (several options joined by the caller).
        let value: String
    }

    let allergies: [String]
    let sensitivities: [String]
    let fields: [FieldEntry]
    let note: String?
    /// The dated lines she remembers always, after the note, oldest first.
    let lines: [String]

    init(
        allergies: [String], sensitivities: [String], fields: [FieldEntry] = [], note: String?, lines: [String] = []
    ) {
        self.allergies = Self.cleaned(allergies)
        self.sensitivities = Self.cleaned(sensitivities)
        self.fields = fields.compactMap { entry in
            let label = entry.label.trimmingCharacters(in: .whitespacesAndNewlines)
            let value = entry.value.trimmingCharacters(in: .whitespacesAndNewlines)
            return label.isEmpty || value.isEmpty ? nil : FieldEntry(label: label, value: value)
        }
        let trimmed = note?.trimmingCharacters(in: .whitespacesAndNewlines)
        self.note = trimmed?.isEmpty == false ? trimmed : nil
        self.lines = Self.cleaned(lines)
    }

    /// What the client's own fields say, plus `fields`: her record fields marked to show here, when the caller has
    /// them.
    init(_ client: Client, fields: [FieldEntry] = []) {
        self.init(
            allergies: client.allergies, sensitivities: client.sensitivities, fields: fields,
            note: client.importantNote, lines: RememberedLines.dated(of: client).map(\.text)
        )
    }

    /// A header that says only the name.
    static let nothing = ImportantToKnow(allergies: [], sensitivities: [], note: nil)

    /// Nothing to know: the header shows the client without the line, and the record shows no card.
    var isEmpty: Bool { parts.isEmpty }

    /// Everything, for the record's card: allergies, sensitivities, her marked fields, the note, then the lines.
    var parts: [Part] {
        var parts: [Part] = []
        if !allergies.isEmpty { parts.append(.allergies(allergies)) }
        if !sensitivities.isEmpty { parts.append(.sensitivities(sensitivities)) }
        parts.append(contentsOf: fields.map(Part.field))
        if let note { parts.append(.note(note)) }
        parts.append(contentsOf: lines.map(Part.note))
        return parts
    }

    /// The compact header's line in `locale`, nil when there is nothing to know: every part in the card's order
    /// (allergies, sensitivities, her marked fields, the note) while it fits `maxLength` characters, then "and N more"
    /// for the things left out, counted one by one (each allergy, each sensitivity, each field, the note). A list
    /// is cut between its words, never inside one; a note or a field shows whole or not at all. The first thing always
    /// shows. VoiceOver reads `fullLine(in:)`.
    func line(in locale: Locale, maxLength: Int = Self.lineLength) -> String? {
        let shown = summary(in: locale, maxLength: maxLength)
        var texts = shown.parts.map { Self.text(of: $0, in: locale) }
        guard !texts.isEmpty else { return nil }
        if shown.hidden > 0 {
            var more = LocalizedStringResource("importantToKnow.more", defaultValue: "and \(shown.hidden) more")
            more.locale = locale
            texts.append(String(localized: more))
        }
        return texts.joined(separator: Self.separator)
    }

    /// Everything, on one line: what VoiceOver reads for the header.
    func fullLine(in locale: Locale) -> String? {
        let texts = parts.map { Self.text(of: $0, in: locale) }
        return texts.isEmpty ? nil : texts.joined(separator: Self.separator)
    }

    /// Only the allergies and sensitivities, whole, in one line; nil when there are none. The coral line of a client
    /// in the bar (`ClientBarHeader`): the register screen and the record say it alike.
    func alert(in locale: Locale) -> String? {
        let texts = parts.compactMap { part -> String? in
            switch part {
            case .allergies, .sensitivities: Self.text(of: part, in: locale)
            case .field, .note: nil
            }
        }
        return texts.isEmpty ? nil : texts.joined(separator: Self.separator)
    }

    /// The parts the line shows (a list may be cut to its first words) and how many things it leaves out.
    func summary(in locale: Locale, maxLength: Int = Self.lineLength) -> (parts: [Part], hidden: Int) {
        var shown: [Part] = []
        var used = 0
        var hidden = 0
        func fits(_ part: Part) -> Bool {
            let cost = Self.text(of: part, in: locale).count + (shown.isEmpty ? 0 : Self.separator.count)
            return used + cost <= maxLength
        }
        func add(_ part: Part) {
            used += Self.text(of: part, in: locale).count + (shown.isEmpty ? 0 : Self.separator.count)
            shown.append(part)
        }
        for part in parts {
            guard hidden == 0 else { hidden += Self.count(of: part); continue }
            switch part {
            case .allergies(let names), .sensitivities(let names):
                let isAllergies = if case .allergies = part { true } else { false }
                let make: ([String]) -> Part = { isAllergies ? .allergies($0) : .sensitivities($0) }
                var taken = names.count
                // The longest prefix of the list that fits; the first word of the first part always shows.
                while taken > 0, !fits(make(Array(names.prefix(taken)))) { taken -= 1 }
                if taken == 0, shown.isEmpty { taken = 1 }
                if taken > 0 { add(make(Array(names.prefix(taken)))) }
                hidden += names.count - taken
            case .field, .note:
                // The first thing shows even when it is longer than the line; the header wraps it.
                if fits(part) || shown.isEmpty { add(part) } else { hidden += 1 }
            }
        }
        return (shown, hidden)
    }

    /// About two lines of the header at the default size on the narrowest iPhone.
    static let lineLength = 90

    private static let separator = " · "

    private static func count(of part: Part) -> Int {
        switch part {
        case .allergies(let names), .sensitivities(let names): names.count
        case .field, .note: 1
        }
    }

    /// One part as the card and the line write it. The words she typed are isolated, so an Arabic label around a
    /// Latin product name keeps its order.
    static func text(of part: Part, in locale: Locale) -> String {
        switch part {
        case .allergies(let names):
            var resource = LocalizedStringResource(
                "clientProfile.important.allergies", defaultValue: "Allergies: \(list(names))"
            )
            resource.locale = locale
            return String(localized: resource)
        case .sensitivities(let names):
            var resource = LocalizedStringResource(
                "clientProfile.important.sensitivities", defaultValue: "Sensitive: \(list(names))"
            )
            resource.locale = locale
            return String(localized: resource)
        case .field(let entry):
            var resource = LocalizedStringResource(
                "importantToKnow.field",
                defaultValue: "\(BidiIsolate.wrap(entry.label)): \(BidiIsolate.wrap(entry.value))"
            )
            resource.locale = locale
            return String(localized: resource)
        case .note(let note):
            return BidiIsolate.wrap(note)
        }
    }

    /// One part as the record's card writes it (D142a, the canvas): the localized line with its label strong and her
    /// own words regular. The words are found inside the line, so every localization keeps its own punctuation.
    static func attributed(of part: Part, in locale: Locale) -> AttributedString {
        var line = AttributedString(text(of: part, in: locale))
        let words: String? = switch part {
        case .allergies(let names), .sensitivities(let names): list(names)
        case .field(let entry): BidiIsolate.wrap(entry.value)
        case .note: nil
        }
        guard let words else { return line }
        line.inlinePresentationIntent = .stronglyEmphasized
        if let range = line.range(of: words, options: .backwards) {
            line[range].inlinePresentationIntent = nil
        }
        return line
    }

    // MARK: - Private

    private static func list(_ names: [String]) -> String {
        names.map(BidiIsolate.wrap).joined(separator: ", ")
    }

    /// Trimmed, without empty entries and without the same word twice (letter case and accents aside), in her order.
    private static func cleaned(_ names: [String]) -> [String] {
        var seen = Set<String>()
        return names.compactMap { name in
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            let key = trimmed.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            guard !trimmed.isEmpty, seen.insert(key).inserted else { return nil }
            return trimmed
        }
    }
}
