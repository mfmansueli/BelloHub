//
//  ManualBookingSyncIssue.swift
//  BelloHub
//

import Foundation

/// Why a manual visit saved on the phone still needs attention before it appears on the booking site.
enum ManualBookingSyncIssue: String, Codable, Hashable, Sendable {
    case conflict
    case failed
}
