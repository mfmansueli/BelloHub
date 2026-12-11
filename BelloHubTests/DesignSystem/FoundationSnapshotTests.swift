//
//  FoundationSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The shared foundation of the canvas tracks (W2, D270 to D279): the checked list (`InlineChoiceRow`), the failure
/// notice, the live line, a field's error, the state line, the one chip with "No price", the settings row with its
/// status line and the linked setting, and the note field with "Shows in", in every snapshot cell
/// (`ComponentSnapshot`): no cut, split or overlapping word, nothing past the width, in any language, theme, text size
/// or width.
@MainActor
@Suite("Foundation snapshots")
struct FoundationSnapshotTests {
    @Test("The checked list, the notices and the live line fit in every language, theme, text size and width")
    func choicesAndNotices() async {
        await ComponentSnapshot("FoundationChoices")
            .state("checked list") { context in
                ListCard(dividerInset: Spacing.md) {
                    InlineChoiceRow(
                        title: Text(verbatim: context.string("onb.service.name")),
                        subtitle: Text(verbatim: context.string("services.option.hint")), icon: .scissors,
                        isSelected: true, identifier: "chosen"
                    ) {}
                    InlineChoiceRow(
                        title: Text(verbatim: context.string("services.priceCard.priceJustForYou")),
                        isSelected: false, reservesTrailing: true, identifier: "other"
                    ) {}
                }
            }
            .state("failure notice") { context in
                FailureNotice(message: context.string("services.priceCard.offUntilValue")) {}
            }
            .state("live line and field error") { context in
                ListCard(dividerInset: Spacing.md) {
                    Text(verbatim: context.string("onb.service.name"))
                        .padding(Spacing.md)
                        .fieldError("services.editor.priceInvalid", identifier: "error")
                    LiveResultLine(
                        text: Text(verbatim: context.string("services.priceCard.appearsWhenTyped")),
                        identifier: "line"
                    )
                }
            }
            .sweep()
    }

    @Test("The rows, the chip and the note field fit in every language, theme, text size and width")
    func rowsAndNote() async {
        await ComponentSnapshot("FoundationRows")
            .state("state line and the one chip") { _ in
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    ItemStateLine(isOn: false)
                    StatusChip.valueMissing
                }
            }
            .state("settings row with a status line, lit") { context in
                ListCard(dividerInset: 72) {
                    SettingsRow(
                        icon: .bell, area: .messages, title: Text(verbatim: context.string("services.title")),
                        subtitle: Text(verbatim: context.string("services.option.hint")),
                        status: Text(verbatim: context.string("itemState.off")), showsChevron: true, isLit: true
                    )
                    LinkedSettingRow(
                        icon: .clock, area: .agenda, title: Text(verbatim: context.string("services.title")),
                        value: Text(verbatim: context.string("services.priceCard.offUntilValue")),
                        home: Text(verbatim: context.string("services.option.hint"))
                    )
                }
            }
            .state("note field with where it shows") { context in
                BelloNoteField(
                    title: Text(verbatim: context.string("clientForm.note")), text: .constant(""),
                    appearsIn: Text(verbatim: context.string("note.appearsIn.importantToKnow"))
                )
            }
            .sweep()
    }
}
