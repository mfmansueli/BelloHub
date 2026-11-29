//
//  SegmentedChoiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `SegmentedChoiceRow` in every snapshot cell (`ComponentSnapshot`): the export's periods with a label and a row
/// title in a card. The system segmented control and the menu that replaces it are UIKit, which `ImageRenderer`
/// leaves blank: these cells check the title and the measured words above the segments, and whether the row picks
/// the menu stays with `SegmentFitLayout`'s own tests and the Larger Text UI tests. The record's sections
/// (`.menuOnly`, no title) draw nothing here, so they are not swept.
@MainActor
@Suite("SegmentedChoiceRow snapshots")
struct SegmentedChoiceRowSnapshotTests {
    @Test("Every segmented choice fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("SegmentedChoiceRow")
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
