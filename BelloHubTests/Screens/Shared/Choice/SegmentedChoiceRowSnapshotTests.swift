//
//  SegmentedChoiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `SegmentedChoiceRow` in every snapshot cell (`ComponentSnapshot`): the export's periods with a label and a row
/// title in a card, and the record's four sections and the patch test's three results, which take the segment grid
/// (SEG-2, D124) wherever a word would not fit its system segment. The system segmented control and the menu that
/// replaces it are UIKit, which `ImageRenderer` leaves blank: those cells check the title and the measured words; the
/// grid is SwiftUI, so its cells are drawn and held to every check (no cut, split or overlapping word, nothing past
/// the width). Whether the row picks the segments stays with `SegmentFitLayout`'s own tests and the Larger Text UI
/// tests.
@MainActor
@Suite("SegmentedChoiceRow snapshots")
struct SegmentedChoiceRowSnapshotTests {
    /// SEG-2's own cells: German, Portuguese and Arabic at the default size, AX1, AX3 and AX5, on an SE and a Pro
    /// Max, light and dark.
    private static let twoRowCells: [SnapshotConfiguration] = [375, 440].flatMap { width in
        [DynamicTypeSize.large, .accessibility1, .accessibility3, .accessibility5].flatMap { size in
            [AppLocalization.de, .ptBR, .ar].flatMap { localization in
                [SnapshotConfiguration.Theme.light, .dark].map { theme in
                    SnapshotConfiguration(localization: localization, theme: theme, typeSize: size, screenWidth: width)
                }
            }
        }
    }

    @Test("Every segmented choice fits in every language, theme, text size and width")
    func sweep() async {
        await Self.component.sweep()
    }

    @Test("Two rows instead of a menu: German, Portuguese and Arabic from the default size to AX5, SE and Pro Max")
    func twoRows() async {
        await Self.component.sweep(Self.twoRowCells)
    }

    private static var component: ComponentSnapshot {
        ComponentSnapshot("SegmentedChoiceRow")
            .state("export period, label") { context in
                SegmentedChoiceRow(
                    title: "exportRecord.period", selection: .constant(ExportPeriod.allCases[0]),
                    options: ExportPeriod.allCases, label: { $0.title.resolved(in: context.locale) },
                    identifier: "period"
                )
            }
            .state("export audience, row title in a card") { context in
                SegmentedChoiceRow(
                    title: "exportRecord.audience", selection: .constant(ExportAudience.allCases[0]),
                    options: ExportAudience.allCases, label: { $0.title.resolved(in: context.locale) },
                    identifier: "audience", titleStyle: .rowTitle, placement: .listRow
                )
                .belloCard()
            }
            .state("record sections") { context in
                SegmentedChoiceRow(
                    title: "clientRecord.section.label", selection: .constant(ClientRecordSection.allCases[2]),
                    options: ClientRecordSection.allCases, label: { $0.title.resolved(in: context.locale) },
                    // `.label` where the record has `.menuOnly`: the title is what the canary cell can draw while the
                    // words sit in the UIKit segments; it does not change which form the four words take.
                    identifier: "sections", placement: .inset
                )
            }
            .state("patch test result, three options") { context in
                SegmentedChoiceRow(
                    title: "patch.result", selection: .constant(1), options: [0, 1, 2],
                    label: { index in
                        let keys = [
                            "health.patch.result.none", "health.patch.result.mild", "health.patch.result.reaction"
                        ]
                        return context.string(keys[index])
                    },
                    identifier: "patchResult"
                )
            }
    }
}
