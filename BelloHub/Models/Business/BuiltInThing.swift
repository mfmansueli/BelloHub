//
//  BuiltInThing.swift
//  BelloHub
//

import Foundation

/// A thing every record has, whatever her profession and her own fields (More canvas items 19 to 23, D293): the
/// client's allergies, sensitivities, preferences, recurring requests and important note, and after each visit the
/// observations, the reaction, the aftercare and when to come back. They sit in "What to record" as rows like her own
/// fields, in the order the record and Register visit show them; their names are fixed, and the ones with words she
/// reuses keep them in their own sealed list (`list`).
enum BuiltInThing: String, CaseIterable, Identifiable, Sendable {
    case allergy
    case sensitivity
    case preference
    case recurringRequest
    case importantNote
    case notes
    case reaction
    case aftercare
    case nextSession

    var id: String { rawValue }

    /// The things of one moment, in the order the record shows them. About the client: the four lists first, the
    /// note last (her own fields go between). After the visit: all of them after the profession's and her fields.
    static func things(in place: RecordFieldPlace) -> [BuiltInThing] {
        allCases.filter { $0.place == place }
    }

    var place: RecordFieldPlace {
        switch self {
        case .allergy, .sensitivity, .preference, .recurringRequest, .importantNote: .client
        case .notes, .reaction, .aftercare, .nextSession: .visit
        }
    }

    /// The sealed list of words it offers; nil for a thing she only writes or picks a date for.
    var list: OptionContext? {
        switch self {
        case .allergy: .allergy
        case .sensitivity: .sensitivity
        case .preference: .preference
        case .recurringRequest: .recurringRequest
        case .reaction: .reaction
        case .aftercare: .aftercare
        case .importantNote, .notes, .nextSession: nil
        }
    }

    /// Always in "Important to know" (decision 23: a noted allergy never leaves the record's top). Sensitivities and
    /// the note are read there by every screen that shows it (`ImportantToKnow`), so they say so too.
    var isAlwaysImportant: Bool {
        switch self {
        case .allergy, .sensitivity, .importantNote: true
        default: false
        }
    }

    /// Whether she can switch it off (D336). The things of the visit can: the visit form follows at once. Allergies,
    /// sensitivities and the note stay on (a noted allergy never leaves the record, MR-C5); preferences and recurring
    /// requests wait for the client record to read the switch (track C1), so their rows offer none yet.
    var canSwitchOff: Bool { place == .visit }

    /// Whether the profession brings words for it (`ProfessionEntry.reactionTags`, `aftercareTags`), so its sheet
    /// can restore them.
    var hasProfessionWords: Bool { self == .reaction || self == .aftercare }

    /// The rows that open a sheet: the ones with words. The others say what they are and open nothing.
    var opensSheet: Bool { list != nil }

    var name: LocalizedStringResource {
        switch self {
        case .allergy: "options.context.allergy"
        case .sensitivity: "options.context.sensitivity"
        case .preference: "options.context.preference"
        case .recurringRequest: "options.context.recurringRequest"
        case .importantNote: "clientForm.note"
        case .notes: "treatmentFlow.field.notes"
        case .reaction: "record.field.reaction"
        case .aftercare: "record.field.aftercare"
        case .nextSession: "visitForm.followUpIn"
        }
    }
}
