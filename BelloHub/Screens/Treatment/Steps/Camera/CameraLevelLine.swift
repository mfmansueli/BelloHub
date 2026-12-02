//
//  CameraLevelLine.swift
//  BelloHub
//

import SwiftUI

/// The level line in the middle of the picture (D143g, `LevelRules`): yellow when the iPhone is straight, turned with
/// the lean otherwise, gone when she is not trying. Its dark edge keeps it visible on a light picture. It follows the
/// hand directly, with no animation, so Reduce Motion changes nothing. A view of its own so the measures, many a
/// second, redraw only this. VoiceOver hears the changes instead (`CameraViewModel.apply`).
struct CameraLevelLine: View {
    let viewModel: CameraViewModel

    private static let length: CGFloat = 132
    private static let thickness: CGFloat = 2

    var body: some View {
        switch viewModel.level {
        case .hidden: EmptyView()
        case .level: line(CameraPalette.yellow, angle: 0)
        case .tilted(let angle): line(CameraPalette.label, angle: angle)
        }
    }

    private func line(_ color: Color, angle: Double) -> some View {
        Capsule()
            .fill(color)
            .frame(width: Self.length, height: Self.thickness)
            .padding(1)
            .background(CameraPalette.lineEdge, in: Capsule())
            .rotationEffect(.degrees(angle))
            // The lean is the iPhone's, not the language's: a right-to-left layout would mirror the turn.
            .environment(\.layoutDirection, .leftToRight)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
