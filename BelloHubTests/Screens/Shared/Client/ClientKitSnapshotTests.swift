//
//  ClientKitSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The client kit (D126) in every snapshot cell (`ComponentSnapshot`): the compact client header with and without
/// its Important to know line (the longest one cut to "and N more"), the before → after block, and the level 1 and
/// level 2 notices, with the longest words each language gives them.
@MainActor
@Suite("Client kit snapshots")
struct ClientKitSnapshotTests {
    private static let long = ImportantToKnow(
        allergies: ["Fragrance", "Latex", "Lidocaine"], sensitivities: ["Acids over 20%", "Heat"],
        note: "Reacts to heat. Start with lukewarm water and test a small area first."
    )

    @Test("The compact client header fits in every language, theme, text size and width")
    func header() async {
        await ComponentSnapshot("ClientSummaryHeader")
            .state("with Important to know, opens the record") { _ in
                ClientSummaryHeader(
                    name: "Maria Aparecida dos Santos Oliveira", clientID: nil, important: Self.long, onOpen: {}
                )
            }
            .state("nothing to know") { _ in
                ClientSummaryHeader(
                    name: "Marina Costa", clientID: nil,
                    important: ImportantToKnow(allergies: [], sensitivities: [], note: nil), onOpen: {}
                )
            }
            .state("embedded, plain") { _ in
                ClientSummaryHeader(
                    name: "Marina Costa", clientID: nil,
                    important: ImportantToKnow(allergies: ["Latex"], sensitivities: [], note: nil), style: .embedded
                )
            }
            .sweep()
    }

    @Test("Before → after fits in every language, theme, text size and width")
    func beforeAfter() async {
        await ComponentSnapshot("BeforeAfterView")
            .state("label, long values") { _ in
                BeforeAfterView(
                    label: "Products and actives", before: "Mandelic acid, Niacinamide",
                    after: "Mandelic acid, Niacinamide, Vitamin C serum in the morning"
                )
            }
            .state("empty before") { _ in
                BeforeAfterView(before: nil, after: "Gentle cleanser")
            }
            .state("emptied") { _ in
                BeforeAfterView(label: "Aftercare", before: "Gentle cleanser", after: "")
            }
            .sweep()
    }

    @Test("The foot of a sheet with what is missing fits in every language, theme, text size and width")
    func sheetFootNote() async {
        await ComponentSnapshot("SheetPrimaryBar")
            .state("the change is missing", inset: 0) { context in Self.foot("unchanged", context) }
            .state("the reason is missing", inset: 0) { context in Self.foot("reasonMissing", context) }
            .sweep()
    }

    private static func foot(_ missing: String, _ context: SnapshotContext) -> some View {
        SheetPrimaryBar(
            title: Text(verbatim: context.string("recordHistory.correction.save")), identifier: "snapshot.save",
            isEnabled: false,
            note: SheetPrimaryBar.Note(
                text: Text(verbatim: context.string("recordHistory.correction.\(missing)")), identifier: "snapshot.note"
            )
        ) {}
    }

    @Test("A tag's colors as a list with a check fit in every language, theme, text size and width")
    func tagColors() async {
        await ComponentSnapshot("OptionCheckRow")
            .state("one color chosen") { context in
                VStack(spacing: 0) {
                    ForEach(TagColor.allCases) { color in
                        OptionCheckRow(
                            title: context.string(color.name), isOn: color == .sage, dot: color
                        ) {}
                    }
                }
            }
            .sweep()
    }

    @Test("The option list keeps its words whole in every language, theme, text size and width")
    func optionList() async {
        await ComponentSnapshot("OptionCheckList")
            .state("several chosen, New option") { _ in
                OptionCheckList(
                    title: Text(verbatim: "Areas"),
                    options: ["Cheeks", "Forehead", "Neck and décolletage", "Around the eyes"],
                    isSelected: { $0 == "Cheeks" }, identifier: { "snapshot.\($0)" }, onTap: { _ in },
                    newOption: .init(
                        sheetTitle: Text(verbatim: "Areas"), existing: [], identifier: "snapshot.add"
                    ) { _, _ in }
                )
            }
            .state("empty list, New option only") { _ in Self.emptyPicker }
            .sweep()
    }

    private static var emptyPicker: some View {
        OptionCheckList(
            title: Text(verbatim: "Allergies"), options: [], isSelected: { _ in false },
            identifier: { "snapshot.\($0)" }, onTap: { _ in },
            newOption: .init(
                sheetTitle: Text(verbatim: "Allergies"), existing: [], identifier: "snapshot.add"
            ) { _, _ in }
        )
    }

    @Test("Notice levels 1 and 2 fit in every language, theme, text size and width")
    func notices() async {
        await ComponentSnapshot("NoticeLevels")
            .state("status line") { context in
                StatusLine(
                    text: Text(verbatim: context.string("visitForm.autosave.failed")), icon: .alert, tone: .attention
                )
            }
            .state("not back", inset: 0) { context in
                WinBackStrip(counted: ClientTerm.client.countText(128, in: context.locale)) {}
            }
            .state("action line") { context in
                ActionLine(
                    text: Text(verbatim: context.string("syncNotice.iCloudFull")), tone: .attention,
                    identifier: "snapshot.actionLine"
                ) {}
            }
            .sweep()
    }
}
