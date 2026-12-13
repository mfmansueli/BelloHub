//
//  InlineNoticeSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `InlineNotice` in every snapshot cell (`ComponentSnapshot`), in its styles (one size since D125), with the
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
                    style: .safety, title: Text(verbatim: context.string("bookingRequest.unverified.title")),
                    message: Text(verbatim: context.string("visitDetail.missing.message"))
                )
            }
            .state("warning, title only") { context in
                InlineNotice(style: .warning, title: Text(verbatim: context.string("appointmentEdit.overlap")))
            }
            .state("done, with a link") { context in
                InlineNotice(
                    style: .done, title: Text(verbatim: context.string("clientMessage.healthForm.noLink.title")),
                    message: Text(verbatim: context.string("clientMessage.healthForm.noLink.message")),
                    action: .init(
                        title: Text(verbatim: context.string("clientRecord.remember.newField")),
                        identifier: "snapshot.link", perform: {}
                    )
                )
            }
            .sweep()
    }
}
