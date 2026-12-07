//
//  FormTextInput.swift
//  BelloHub
//

import Foundation

/// How a text answer is typed (form import fidelity, C3): a long text for a tall box, a date, a phone or an e-mail. A
/// plain one-line text has none. Published as `"input"` on a text question; the raw values are part of the wire, so
/// **never rename one**. The answer is text in every case.
enum FormTextInput: String, PersistedEnum, Identifiable {
    case long
    case date
    case phone
    case email

    static let fallback = FormTextInput.long

    var id: String { rawValue }
}
