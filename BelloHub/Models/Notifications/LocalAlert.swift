//
//  LocalAlert.swift
//  BelloHub
//

import Foundation

/// One alert the app raises by itself outside the planner (a health form or a check-in opened from the mailbox): its
/// generic text, the payload a tap is routed by, and when it arrives (nil: now; later when quiet hours hold it).
struct LocalAlert: Equatable, Sendable {
    let id: String
    let threadID: String
    let title: String
    let body: String
    var userInfo: [String: String] = [:]
    var deliverAt: Date?
}
