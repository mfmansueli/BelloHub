//
//  SegmentedChoiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `SegmentedChoiceRow` in every snapshot cell (`ComponentSnapshot`): the record's four sections, the export's
/// periods with a label, and a settings row, so both forms show (the segments where every word fits, the menu row
/// where one does not). The system segmented control is UIKit, which `ImageRenderer` leaves blank, so a cell with
/// segments checks the title and the measured words; the menu row is SwiftUI and is checked whole.
@MainActor
@Suite("SegmentedChoiceRow snapshots")
struct SegmentedChoiceRowSnapshotTests {
    @Test("Every segmented choice fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("SegmentedChoiceRow")
            .state("record sections, menu only") { context in
                SegmentedChoiceRow(
                    title: "clientRecord.section.label", selection: .constant(ClientRecordSection.allCases[0]),
                    options: ClientRecordSection.allCases, label: { $0.title.resolved(in: context.locale) },
                    identifier: "sections", titleStyle: .menuOnly, placement: .inset
                )
            }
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
            .sweep()
    }
}
