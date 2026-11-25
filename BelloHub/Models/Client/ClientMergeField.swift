//
//  ClientMergeField.swift
//  BelloHub
//

import Foundation

/// A single value two profiles of the same person can disagree on when she merges them (CLI-03). Only these are
/// asked: lists, tags and notes are joined, and a value only one profile has is simply kept.
enum ClientMergeField: String, CaseIterable, Identifiable, Sendable {
    case name
    case phone
    case email
    case birthday

    var id: String { rawValue }

    /// The field's name, as the client's profile calls it.
    var title: LocalizedStringResource {
        switch self {
        case .name: "clientForm.name"
        case .phone: "clientRecord.info.phone"
        case .email: "clientRecord.info.email"
        case .birthday: "clientRecord.info.birthday"
        }
    }
}
