//
//  MoreClientRowsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows of Mais › Clientes (D130) in every snapshot cell (`ComponentSnapshot`): a field of Ficha e atendimento
/// with its longest detail line, an answer of Respostas salvas with its usage, and a tag with its client count, in
/// the words each language gives them.
@MainActor
@Suite("Mais Clientes rows snapshots")
struct MoreClientRowsSnapshotTests {
    /// Why the field row's two Arabic detail lines at AX3 are known issues, not defects: the measure, not the row.
    private static let wrappedRightToLeft = """
        SNAP-1 harness: the typographic box of a right-to-left line that wraps counts the space at its break past \
        the leading edge, though the glyphs end there (MORE-1 probe, 2026-11-30: every wrapped Arabic detail in \
        ListRowContent at AX3, with or without tile, chevron, digits or separator)
        """

    @Test("A field row fits in every language, theme, text size and width")
    func fieldRow() async {
        await ComponentSnapshot("TemplateFieldRow")
            .state("hers, every detail") { _ in
                TemplateFieldRow(
                    name: "Products and actives used during the session",
                    details: [.kind(.multiChoice), .answers(12), .required, .mine, .onlyFor("Peel, Lash lift")],
                    isMine: true
                )
            }
            .state("catalog, client record") { _ in
                TemplateFieldRow(name: "Skin type", details: [.kind(.choice), .answers(4), .important])
            }
            .knownIssue("من إضافتك” reaches past the edge", because: Self.wrappedRightToLeft)
            .knownIssue("«مهم معرفته»” reaches past the edge", because: Self.wrappedRightToLeft)
            .sweep()
    }

    @Test("An answer row fits in every language, theme, text size and width")
    func answerRow() async {
        await ComponentSnapshot("SavedAnswerRow")
            .state("used") { context in
                SavedAnswerRow(
                    name: "Niacinamide 10% with zinc",
                    detail: SavedAnswerEditSheet.usageText(12, countsClients: false, locale: context.locale)
                )
            }
            .state("not counted yet") { _ in
                SavedAnswerRow(name: "Vitamin C", detail: nil)
            }
            .sweep()
    }

    @Test("A tag row fits in every language, theme, text size and width")
    func tagRow() async {
        await ComponentSnapshot("TagRow")
            .state("with count") { context in
                TagRow(
                    tag: Tag(id: UUID(), name: "Sensitive skin, ask first", colorToken: "rose", position: 0),
                    countText: ClientTerm.client.countText(2, in: context.locale)
                )
            }
            .sweep()
    }
}
