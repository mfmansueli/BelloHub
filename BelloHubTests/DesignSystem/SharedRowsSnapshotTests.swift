//
//  SharedRowsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The shared rows every screen draws its pairs with (D139a): `LabeledValueRow` (a fact and a read-only setting),
/// `SectionHeader` (with an action and with a note), `FieldHeader`, `CardMetaLine`, `LineWithAction`, and the
/// `PhotoAddTile` (D139e), in every snapshot cell (`ComponentSnapshot`), with the longest words the record and the
/// settings give them: no cut, split or overlapping word, nothing past the width, in any language, theme, text size or
/// width.
@MainActor
@Suite("Shared rows snapshots")
struct SharedRowsSnapshotTests {
    @Test("Every shared row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("SharedRows")
            .state("labeled value rows in a card") { context in
                ListCard(dividerInset: Spacing.md) {
                    LabeledValueRow(label: Text(verbatim: context.string("clientRecord.info.phone"))) {
                        Text(verbatim: "+55 11 98765-4321")
                    }
                    LabeledValueRow(label: Text(verbatim: context.string("clientProfile.habits.lateCancellations"))) {
                        Text(verbatim: "2")
                    }
                    LabeledValueRow(label: Text(verbatim: context.string("clientProfile.habits.foundYouVia"))) {
                        Text(verbatim: context.string("clientProfile.source.bookingLink"))
                    }
                    LabeledValueRow(
                        label: Text(verbatim: context.string("bookingSettings.backOn")), style: .setting
                    ) {
                        Text(verbatim: context.string("bookingSettings.backOn.none"))
                    }
                }
            }
            .sweep()
    }

    @Test("Every shared header and line fits in every language, theme, text size and width")
    func headersAndLines() async {
        await ComponentSnapshot("SharedHeaders")
            .state("section header with an action") { context in
                SectionHeader(
                    title: Text(verbatim: context.string("clientRecord.info.details")),
                    trailing: .action(
                        Text(verbatim: context.string("clientProfile.edit")), identifier: nil
                    ) {}
                )
            }
            .state("section header with a note") { context in
                SectionHeader(
                    title: Text(verbatim: context.string("clientProfile.habits.title")),
                    trailing: .note(Text(verbatim: context.string("clientProfile.habits.private")), icon: .lock)
                )
            }
            .state("field header with an action") { context in
                FieldHeader(title: Text(verbatim: context.string("clientForm.birthday"))) {
                    Button {} label: { Text(verbatim: context.string("clientForm.birthday.clear")) }
                        .buttonStyle(.belloLink)
                }
            }
            .state("card meta line with a chip") { context in
                CardMetaLine(text: Text(verbatim: context.string("clientProfile.tomorrow") + " · 10:30")) {
                    StatusChip(label: "clientProfile.next.confirmed", style: StatusPalette.confirmed)
                }
            }
            .state("line with an action") { context in
                LineWithAction(action: .button(
                    Text(verbatim: context.string("treatmentFlow.retry")), identifier: "retry", perform: {}
                )) {
                    Text(verbatim: context.string("visitForm.autosave.failed"))
                        .font(Typography.meta)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .sweep()
    }

    @Test("An answer under its question wraps between whole words, with its lock and its correction")
    func labelOverValue() async {
        await ComponentSnapshot("LabelOverValueRow")
            .state("plain and private") { context in
                ListCard(dividerInset: Spacing.md) {
                    LabelOverValueRow(label: Text(verbatim: context.string("record.field.products"))) {
                        Text(verbatim: "Mandelic acid, Niacinamide, Hyaluronic acid")
                    }
                    LabelOverValueRow(
                        label: Text(verbatim: context.string("record.field.notes")),
                        lockLabel: Text(verbatim: context.string("visitDetail.privateField")),
                        value: { Text(verbatim: "Skin a little sensitive today") },
                        detail: { Text(verbatim: context.string("clientRecord.about.fieldOff")) }
                    )
                }
            }
            .sweep()
    }

    @Test("The photo add tiles never split a word, as tiles and as rows at the accessibility sizes")
    func photoAddTiles() async {
        await ComponentSnapshot("PhotoAddTile")
            .state("take a photo and the library") { context in
                // As the visit form places them at the accessibility sizes: one under the other.
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    PhotoAddTile(icon: .camera, title: Text(verbatim: context.string("treatmentFlow.photos.take")))
                    PhotoAddTile(icon: .image, title: Text(verbatim: context.string("visitForm.photos.gallery")))
                }
            }
            .sweep()
    }
}
