//
//  SnapshotSweep.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import SwiftUI

/// The cells a component is drawn in, worst first: the SE's 375 pt, the largest text, German (the longest words) and
/// Arabic (right to left) lead, so the first cell a finding names is the one to look at.
enum SnapshotSweep {
    static let widths: [CGFloat] = [375, 402, 440]
    /// accessibility3, the largest size the app is laid out for in full; xxxLarge, the largest before the
    /// accessibility sizes switch layouts; and the default.
    static let typeSizes: [DynamicTypeSize] = [.accessibility3, .xxxLarge, .large]
    static let localizations: [AppLocalization] = [.de, .ar]
        + AppLocalization.allCases.filter { ![.de, .ar].contains($0) }

    /// Every localization, theme, text size and width: 14 x 3 x 3 x 3 = 378 cells.
    static var full: [SnapshotConfiguration] {
        widths.flatMap { width in
            typeSizes.flatMap { size in
                localizations.flatMap { localization in
                    SnapshotConfiguration.Theme.allCases.map { theme in
                        SnapshotConfiguration(
                            localization: localization, theme: theme, typeSize: size, screenWidth: width
                        )
                    }
                }
            }
        }
    }

    /// The everyday sweep (`scripts/test.sh fast`): every localization, text size and width, with the three themes
    /// taking turns (14 x 3 x 3 = 126 cells, each theme in a third of them). A theme changes colors, never the
    /// layout, so the turns keep every check while drawing a third as much; `full` draws each cell in every theme.
    static var everyday: [SnapshotConfiguration] {
        let themes = SnapshotConfiguration.Theme.allCases
        var cells: [SnapshotConfiguration] = []
        for width in widths {
            for size in typeSizes {
                for localization in localizations {
                    let theme = themes[cells.count % themes.count]
                    cells.append(SnapshotConfiguration(
                        localization: localization, theme: theme, typeSize: size, screenWidth: width
                    ))
                }
            }
        }
        return cells
    }

    /// `full` with `BELLO_SNAPSHOT_SWEEP=full` (`scripts/test.sh snapshots`), else `everyday`.
    static var current: [SnapshotConfiguration] {
        ProcessInfo.processInfo.environment["BELLO_SNAPSHOT_SWEEP"] == "full" ? full : everyday
    }

    /// The cells of the review sheet (`BELLO_SNAPSHOT_SHEETS=1`): every axis once, the worst cases first.
    static let review: [SnapshotConfiguration] = [
        SnapshotConfiguration(localization: .de, theme: .light, typeSize: .accessibility3, screenWidth: 375),
        SnapshotConfiguration(localization: .ar, theme: .dark, typeSize: .accessibility3, screenWidth: 375),
        SnapshotConfiguration(localization: .hi, theme: .contrast, typeSize: .xxxLarge, screenWidth: 375),
        SnapshotConfiguration(localization: .de, theme: .dark, typeSize: .large, screenWidth: 375),
        SnapshotConfiguration(localization: .en, theme: .light, typeSize: .large, screenWidth: 402),
        SnapshotConfiguration(localization: .ptBR, theme: .contrast, typeSize: .xxxLarge, screenWidth: 440)
    ]

    /// Whether the run writes a review sheet per component (`TEST_RUNNER_BELLO_SNAPSHOT_SHEETS=1` on
    /// `scripts/test.sh`; xcodebuild hands the test process the variable without its `TEST_RUNNER_` prefix).
    static var writesSheets: Bool {
        ProcessInfo.processInfo.environment["BELLO_SNAPSHOT_SHEETS"] == "1"
    }
}
