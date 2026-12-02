//
//  QuickReplyVariable.swift
//  BelloHub
//

/// The words in curly braces a message can use. The names are part of every stored message, so they never change and
/// are not translated (docs/07-LOCALIZATION.md section 6). On screen she reads them in her language
/// (`QuickReplyWords`).
enum QuickReplyVariable: String, CaseIterable, Identifiable, Sendable {
    case name
    case service
    case date
    case time
    case link
    /// Where she works ("Where you work"): the address lines, the "how to find us" note and a map link, on lines of
    /// their own. Gone, with its line, when she has no address.
    case address
    /// The professional's business name, or display name if no business name is set.
    case business
    /// The service's standard aftercare text (the same for every client of that service, never what her record says),
    /// on lines of its own. Gone, with its line, when there is none to say.
    case aftercare

    var id: String { rawValue }

    /// How it is written in a message: `{name}`.
    var token: String { "{\(rawValue)}" }
}
