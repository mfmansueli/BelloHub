//
//  NoticeLevel.swift
//  BelloHub
//

import Foundation

/// How much a notice weighs (D125, docs/plans/notice-levels.md "The levels"): a status line (level 1), an action line
/// (level 2), a card for what blocks or failed (level 3), and above it a card about a client's safety.
enum NoticeLevel: Int, Comparable, Sendable {
    case status = 1
    case action = 2
    case blocking = 3
    case safety = 4

    static func < (lhs: NoticeLevel, rhs: NoticeLevel) -> Bool { lhs.rawValue < rhs.rawValue }
}
