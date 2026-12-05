//
//  HelpNoMailNoticeSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Help's "no mail app opened" notice in every snapshot cell (`ComponentSnapshot`): the whole sentence with the support
/// address, never cut (MA-76: the system alert it replaced cut the Portuguese sentence).
@MainActor
@Suite("Help no-mail notice snapshots")
struct HelpNoMailNoticeSnapshotTests {
    @Test("The notice with the address fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("HelpNoMailNotice")
            .state("address") { _ in HelpNoMailNotice {} }
            .sweep()
    }
}
