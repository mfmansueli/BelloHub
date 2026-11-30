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
}
