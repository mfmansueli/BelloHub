//
//  BackgroundChoiceTileSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Appearance's two background tiles (D172) side by side, as the screen lays them out, and one over the other at the
/// accessibility sizes: no cut, split or overlapping word in any language, theme, text size or width.
@MainActor
@Suite("Background choice tile snapshots")
struct BackgroundChoiceTileSnapshotTests {
    @Test("Both tiles fit in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("BackgroundChoiceTile")
            .state("mist chosen, plain not") { context in
                Tiles(context: context, chosen: .mist)
            }
            .state("plain chosen, mist not") { context in
                Tiles(context: context, chosen: .plain)
            }
            .sweep()
    }

    /// The tiles as `AppearanceView` lays them out.
    private struct Tiles: View {
        let context: SnapshotContext
        let chosen: BackgroundChoice
        @Environment(\.dynamicTypeSize) private var dynamicTypeSize

        var body: some View {
            let layout = BackgroundChoiceTile.layout(for: dynamicTypeSize)
            return layout {
                ForEach(BackgroundChoice.allCases) { choice in
                    BackgroundChoiceTile(
                        look: choice == .mist ? .mist : .plain, title: Text(verbatim: context.string(choice.title)),
                        detail: Text(verbatim: context.string(choice.detail)), isSelected: choice == chosen,
                        identifier: choice.rawValue
                    ) {}
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}
