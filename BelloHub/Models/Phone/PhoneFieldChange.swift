//
//  PhoneFieldChange.swift
//  BelloHub
//

/// One change a person makes in a phone field: what, and the selection before it (UTF-16 units).
struct PhoneFieldChange: Hashable, Sendable {
    let action: PhoneEditAction
    let start: Int
    let end: Int
    let replacement: String
}
