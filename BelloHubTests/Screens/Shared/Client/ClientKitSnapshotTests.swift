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
            .sweep()
    }

    @Test("Option chips wrap between whole words in every language, theme, text size and width")
    func optionChips() async {
        await ComponentSnapshot("OptionChipsPicker")
            .state("several chosen, New option") { _ in
                OptionChipsPicker(
                    title: Text(verbatim: "Areas"),
                    options: ["Cheeks", "Forehead", "Neck and décolletage", "Around the eyes"],
                    isSelected: { $0 == "Cheeks" }, identifier: { "snapshot.\($0)" }, onTap: { _ in },
                    newOption: .init(
                        sheetTitle: Text(verbatim: "Areas"), existing: [], identifier: "snapshot.add"
                    ) { _, _ in }
                )
            }
            .sweep()
    }

    @Test("Notice levels 1 and 2 fit in every language, theme, text size and width")
    func notices() async {
        await ComponentSnapshot("NoticeLevels")
            .state("status line") { context in
                StatusLine(
                    text: Text(verbatim: context.string("visitForm.autosave.failed")), icon: .alert, tone: .attention
                )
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
