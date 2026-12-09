//
//  TaskProgressBarSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `TaskProgressBar` where it is used, in the floating dock above Stop, in every snapshot cell (`ComponentSnapshot`):
/// the page being read, a long step, and done, so no word or percent is cut and nothing overflows in any language,
/// size or width.
@MainActor
@Suite("TaskProgressBar snapshots")
struct TaskProgressBarSnapshotTests {
    @Test("The bar and its percent fit in the dock in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("TaskProgressBar")
            .state("reading, before the first page") { context in
                Self.dock(
                    context.string("formImport.reading"), fraction: 0, stop: context.string("formImport.progress.stop")
                )
            }
            .state("a long step, a third done") { context in
                Self.dock(
                    context.string("formImport.progress.resolving"), fraction: 0.31,
                    stop: context.string("formImport.progress.stop")
                )
            }
            .state("almost done") { context in
                Self.dock(
                    context.string("formImport.progress.building"), fraction: 0.99,
                    stop: context.string("formImport.progress.stop")
                )
            }
            .sweep()
    }

    private static func dock(_ label: String, fraction: Double, stop: String) -> some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                TaskProgressBar(label: Text(verbatim: label), fraction: fraction, identifier: "snapshot.progress")
                Button {} label: { Text(verbatim: stop) }
                    .buttonStyle(.belloPrimary)
            }
        }
    }
}
