//
//  ConfettiFall.swift
//  BelloHub
//

import SwiftUI

/// Confetti that falls behind a celebration's words (D178: the welcome to Pro). Small rounded pieces in the areas'
/// colors fall and turn, each at its own speed, drawn in one `Canvas`. Nothing is drawn with Reduce Motion, in Low
/// Power Mode, in UI tests or in pictures, and it stops after `Motion.ambientLimit` (`AmbientTimeline`). Decorative:
/// no touch, no VoiceOver.
struct ConfettiFall: View {
    /// One piece: where it falls across the frame, how late it starts, how long one fall takes, and its color.
    private struct Piece {
        let across: CGFloat
        let delay: TimeInterval
        let duration: TimeInterval
        let color: Int
    }

    private static let count = 34
    private static let pieceSize = CGSize(width: 7, height: 12)

    private static let pieces: [Piece] = (0..<count).map { index in
        let speeds = Motion.Effect.confettiSlowest - Motion.Effect.confettiFastest
        return Piece(
            across: CGFloat((index * 29) % 100) / 100,
            delay: Double(index % 9) * 0.18,
            duration: Motion.Effect.confettiFastest + speeds * Double(index % 5) / 4,
            color: index % ProPalette.confetti.count
        )
    }

    @Environment(\.motionPolicy) private var policy
    @Environment(\.isStaticRendering) private var isStaticRendering

    var body: some View {
        if policy.allowsAmbient && !isStaticRendering {
            AmbientTimeline { elapsed in
                Canvas { context, size in
                    for piece in Self.pieces where elapsed > piece.delay {
                        let fall = Motion.Effect.cycle(elapsed - piece.delay, period: piece.duration)
                        var drawing = context
                        drawing.translateBy(
                            x: size.width * piece.across,
                            y: -Self.pieceSize.height + (size.height + Self.pieceSize.height * 2) * fall
                        )
                        drawing.rotate(by: .degrees(540 * fall))
                        drawing.fill(
                            Path(
                                roundedRect: CGRect(
                                    origin: CGPoint(x: -Self.pieceSize.width / 2, y: -Self.pieceSize.height / 2),
                                    size: Self.pieceSize
                                ),
                                cornerRadius: 2
                            ),
                            with: .color(ProPalette.confetti[piece.color].opacity(0.85))
                        )
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

#Preview {
    ConfettiFall()
        .frame(height: 300)
        .background(Palette.bg)
}
