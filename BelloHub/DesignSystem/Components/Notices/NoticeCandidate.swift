//
//  NoticeCandidate.swift
//  BelloHub
//

import Foundation

/// One notice a place could show, with its level and whether it applies now.
struct NoticeCandidate<Notice>: Sendable where Notice: Sendable {
    let notice: Notice
    let level: NoticeLevel
    let isShown: Bool

    init(_ notice: Notice, _ level: NoticeLevel, when isShown: Bool) {
        self.notice = notice
        self.level = level
        self.isShown = isShown
    }
}
