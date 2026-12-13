//
//  RecordFieldPlace.swift
//  BelloHub
//

import Foundation

/// Where a field of her template is filled in (D130): on every visit (the treatment record), or once on the client's
/// own record ("Ficha do cliente › Campos da ficha"), where it is kept up to date rather than written again each visit.
/// Every field saved before client fields existed is a visit field.
enum RecordFieldPlace: String, PersistedEnum, Identifiable {
    /// Asked when she registers a visit; the answer lives in that visit's record.
    case visit
    /// About the person, on her record; shown under "O que lembrar" and, when she marks it, in "Importante saber".
    case client

    static let fallback = RecordFieldPlace.visit

    var id: String { rawValue }

    /// "About the client" / "Each visit": the words for this kind of field on every screen that names it.
    var title: LocalizedStringResource {
        switch self {
        case .client: LocalizedStringResource("recordField.place.client", defaultValue: "About the client")
        case .visit: LocalizedStringResource("recordField.place.visit", defaultValue: "After the visit")
        }
    }

    /// What the place means and where its answers are read, said before she creates a field (F4.2).
    var meaning: LocalizedStringResource {
        switch self {
        case .client: LocalizedStringResource(
            "recordField.place.client.line", defaultValue: "Always true. Shows in About, on each client's record."
        )
        case .visit: LocalizedStringResource(
            "recordField.place.visit.line",
            defaultValue: "You fill it in each time. Shows when you register a visit and in History."
        )
        }
    }
}
