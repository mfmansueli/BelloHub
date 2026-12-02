//
//  QuickReplySnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The quick replies' own pieces in every snapshot cell (`ComponentSnapshot`): the chips that add a word, named in
/// each language, and the note that says what the words do.
@MainActor
@Suite("Quick replies snapshots")
struct QuickReplySnapshotTests {
    @Test("The word chips fit in every language, theme, text size and width")
    func chips() async {
        await ComponentSnapshot("QuickReplyWordChips")
            .state("all words") { _ in QuickReplyWordChips { _ in } }
            .sweep()
    }

    @Test("The note about the words fits in every language, theme, text size and width")
    func note() async {
        await ComponentSnapshot("QuickReplyNote")
            .state("note") { context in
                FooterNote(
                    Text(verbatim: QuickReplyWords.shown(context.string("quickReplies.note"), in: context.locale)),
                    icon: .info
                )
            }
            .sweep()
    }
}
