//
//  FieldDetail.swift
//  BelloHub
//

import Foundation

/// One part of the status line under a thing's name in What to record (MR-C2, D294): "Pick one · 12 suggestions ·
/// in Important to know · added by you", "Write · no suggestions yet", "Off · added by you". The rule of which parts
/// show, in which order, lives here; the row only says each part in her language and joins them with " · ".
enum FieldDetail: Equatable, Sendable {
    case kind(RecordFieldKind)
    /// When the client comes back: a date or a span ("in 4 weeks").
    case dateRange
    case suggestions(Int)
    /// A thing that offers words but has none yet (one of the app's own lists).
    case noSuggestions
    /// Her own products, the suggestions of "Products and actives" before the profession's words.
    case products(Int)
    /// Needed before a visit's record can be finalized.
    case required
    /// A field she created (the profession's and the app's are not marked).
    case mine
    /// Asked only at visits of these services, named in her language.
    case onlyFor(String)
    /// A client thing shown in "Important to know".
    case important
    /// Allergies, sensitivities and the note: always in "Important to know".
    case alwaysImportant
    /// Switched off: the record no longer asks it.
    case off

    /// The parts for `field`, given how many suggestions it offers, how many of her products it lists (products
    /// field only) and the services it is narrowed to (nil: every one). A switched-off field says only that, and
    /// whether it is hers.
    static func parts(
        of field: RecordFieldSetting, answerCount: Int, products: Int = 0, services: String?
    ) -> [FieldDetail] {
        guard field.isOn else { return field.isCustom ? [.off, .mine] : [.off] }
        var parts: [FieldDetail] = [.kind(field.kind)]
        if products > 0 { parts.append(.products(products)) }
        if FieldAnswerRules.hasAnswers(field.kind), answerCount > 0 { parts.append(.suggestions(answerCount)) }
        switch field.place {
        case .visit:
            if field.isRequired { parts.append(.required) }
            if field.isCustom { parts.append(.mine) }
            if let services { parts.append(.onlyFor(services)) }
        case .client:
            if field.showsInImportant { parts.append(.important) }
            if field.isCustom { parts.append(.mine) }
        }
        return parts
    }

    /// The parts for one of the app's own things, given how many words its list offers.
    static func parts(of thing: BuiltInThing, suggestionCount: Int) -> [FieldDetail] {
        var parts: [FieldDetail] = [thing == .nextSession ? .dateRange : .kind(.text)]
        if thing.list != nil { parts.append(suggestionCount > 0 ? .suggestions(suggestionCount) : .noSuggestions) }
        if thing.isAlwaysImportant { parts.append(.alwaysImportant) }
        return parts
    }

    /// "only Peel, Lash lift": the row shows it on its own line, under the others.
    var isServices: Bool {
        if case .onlyFor = self { true } else { false }
    }
}
