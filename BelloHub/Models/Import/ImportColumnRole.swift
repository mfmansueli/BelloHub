//
//  ImportColumnRole.swift
//  BelloHub
//

import Foundation

/// What a column of the file holds, as far as a client needs: a name (a full name, or a first name when a last-name
/// column is mapped too), the last name, a phone number and an e-mail.
enum ImportColumnRole: String, CaseIterable, Hashable, Sendable {
    case name
    case lastName
    case phone
    case email
}
