//
//  ToastPillSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `ToastPill` in every snapshot cell (`ComponentSnapshot`): the longest message of any localization, alone and
/// with the longest button, and a short one with Undo. At the accessibility sizes the button goes under the words.
@MainActor
@Suite("ToastPill snapshots")
struct ToastPillSnapshotTests {
    @Test("Every toast fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("ToastPill")
            .state("longest, no button") { context in
                ToastPill(glyph: .problem, message: context.string("toast.inbox.moved.emailed"))
            }
            .state("longest, Try again") { context in
                ToastPill(
                    glyph: .problem, message: context.string("toast.onboarding.bookingSetupNotSaved"),
                    actionTitle: context.string("toast.action.tryAgain")
                )
            }
            .state("short, Undo") { context in
                ToastPill(
                    glyph: .done, message: context.string("toast.clients.archived"),
                    actionTitle: context.string("toast.action.undo")
                )
            }
            .sweep()
    }
}
