//
//  PhoneFieldEdit.swift
//  BelloHub
//

/// A phone field after one edit, and where the caret goes (UTF-16 units of the new text).
struct PhoneFieldEdit: Hashable, Sendable {
    let value: PhoneFieldValue
    let caret: Int
}
