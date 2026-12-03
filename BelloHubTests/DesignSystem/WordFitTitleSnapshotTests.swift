//
//  WordFitTitleSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `WordFitTitle` in every snapshot cell: a title she wrote, short and with long words, is never cut or split.
@MainActor
@Suite("WordFitTitle snapshots")
struct WordFitTitleSnapshotTests {
    @Test("Her title keeps every word whole in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("WordFitTitle")
            .state("two lines") { _ in WordFitTitle(text: "Acompanhamento da pele") }
            .state("a long word") { _ in WordFitTitle(text: "Nachbehandlungsfragebogen") }
            .knownIssue("overlaps", because: SnapshotKnownCause.hiddenMeasure)
            .sweep()
    }
}
