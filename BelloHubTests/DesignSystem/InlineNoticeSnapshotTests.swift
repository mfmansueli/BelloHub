//
//  InlineNoticeSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `InlineNotice` in every snapshot cell (`ComponentSnapshot`), in its three styles and its compact size, with the
/// longest title and message the app gives it.
@MainActor
@Suite("InlineNotice snapshots")
struct InlineNoticeSnapshotTests {
    @Test("Every notice fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("InlineNotice")
            .state("info, longest title and message") { context in
                InlineNotice(
                    style: .info, title: Text(verbatim: context.string("clientMessage.healthForm.noLink.title")),
                    message: Text(verbatim: context.string("clientMessage.healthForm.noLink.message"))
                )
            }
            .state("safety") { context in
                InlineNotice(
                    style: .safety, title: Text(verbatim: context.string("health.minor.title")),
                    message: Text(verbatim: context.string("health.minor.message"))
                )
            }
            .state("warning, title only") { context in
                InlineNotice(style: .warning, title: Text(verbatim: context.string("appointmentEdit.overlap")))
            }
            .state("compact") { _ in
                InlineNotice(style: .info, title: "paywall.reassurance", isCompact: true)
            }
            .sweep()
    }
}
