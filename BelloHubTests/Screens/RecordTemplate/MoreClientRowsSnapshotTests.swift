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
    @Test("A field row fits in every language, theme, text size and width")
    func fieldRow() async {
        await ComponentSnapshot("TemplateFieldRow")
            .state("hers, every detail") { _ in
                TemplateFieldRow(
                    name: "Products and actives used during the session",
                    details: [.kind(.multiChoice), .suggestions(12), .required, .mine, .onlyFor("Peel, Lash lift")],
                    isMovable: true
                )
            }
            .state("catalog, client record") { _ in
                TemplateFieldRow(name: "Skin type", details: [.kind(.choice), .suggestions(4), .important])
            }
            .sweep()
    }

    @Test("What a field's place means fits in every language, theme, text size and width (8E, 8F)")
    func fieldPlace() async {
        await ComponentSnapshot("FieldPlaceNotice")
            .state("about the client") { _ in FieldPlaceNotice(place: .client) }
            .state("each visit") { _ in FieldPlaceNotice(place: .visit) }
            .sweep()
    }

    @Test("The kind of answer fits, as a list with a check and, once the field exists, as a field that only reads (8G)")
    func fieldKind() async {
        await ComponentSnapshot("FieldKindChoice")
            .state("new field") { _ in
                FieldKindChoice(draft: .constant(RecordFieldDraft(newIn: .visit)), isNew: true)
            }
            .state("existing field") { _ in
                FieldKindChoice(draft: .constant(RecordFieldDraft(newIn: .visit)), isNew: false)
            }
            .sweep()
    }

    @Test("A thing's preview fits in every language, theme, text size and width (MR-C4)")
    func thingPreview() async {
        await ComponentSnapshot("ThingPreview")
            .state("choice") { _ in
                ThingPreview(
                    name: "Products and actives used during the session",
                    words: ["Niacinamide 10% with zinc", "Vitamin C", "Hyaluronic acid"], offersWriting: false
                )
            }
            .state("written, no words") { _ in ThingPreview(name: "Allergies", words: []) }
            .sweep()
    }

    @Test("A built-in thing's row fits in every language, theme, text size and width (MR-C5)")
    func builtInRow() async {
        await ComponentSnapshot("TemplateFieldRow.builtIn")
            .state("allergies") { _ in
                TemplateFieldRow(
                    name: "Allergies", details: FieldDetail.parts(of: .allergy, suggestionCount: 12)
                )
            }
            .state("next session") { _ in
                TemplateFieldRow(
                    name: "Next session in", details: FieldDetail.parts(of: .nextSession, suggestionCount: 0),
                    opensSheet: false
                )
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
