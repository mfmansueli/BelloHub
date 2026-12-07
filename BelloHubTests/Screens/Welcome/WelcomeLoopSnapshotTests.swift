//
//  WelcomeLoopSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The welcome loop's six stills (D194, what Reduce Motion shows) with their captions, in every snapshot cell
/// (`ComponentSnapshot`): no cut text, split word, overlap or overflow in any language, theme, text size or width. The
/// stage keeps its size at every text size (it is a picture); the caption under it grows and wraps.
@MainActor
@Suite("WelcomeLoop snapshots")
struct WelcomeLoopSnapshotTests {
    @Test("Every still and its caption fit in every language, theme, text size and width")
    func sweep() async {
        var snapshot = ComponentSnapshot("WelcomeLoop")
        for beat in WelcomeLoopBeat.allCases {
            snapshot = snapshot.state("\(beat)") { context in still(beat, context: context) }
        }
        await snapshot.sweep()
    }

    private func still(_ beat: WelcomeLoopBeat, context: SnapshotContext) -> some View {
        let width = context.configuration.screenWidth - 2 * Spacing.gutter
        let unit = min(width / WelcomeLoopGeometry.width, 1)
        let scale = WelcomeLoopScale(
            unit: unit, isRightToLeft: context.locale.language.characterDirection == .rightToLeft
        )
        let viewModel = WelcomeLoopViewModel(clock: WelcomeLoopClock(position: beat.keyMoment))
        return VStack(alignment: .leading, spacing: Spacing.md) {
            // Clipped to the stage, as the screen's fade does: her phone reaches below it.
            WelcomeLoopScene(time: beat.keyMoment, sample: WelcomeLoopSample(locale: context.locale), scale: scale)
                .frame(height: scale(WelcomeLoopGeometry.height), alignment: .top)
                .clipped()
            WelcomeLoopCaptionRow(viewModel: viewModel, mode: .stills)
        }
    }
}
