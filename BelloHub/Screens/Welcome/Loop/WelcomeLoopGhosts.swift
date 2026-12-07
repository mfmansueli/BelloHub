//
//  WelcomeLoopGhosts.swift
//  BelloHub
//

import SwiftUI

/// The pieces that fly from the client's phone into the record in the welcome loop: the 10:00 she taps (into the
/// agenda's free box), the "Latex" she ticks (into the allergy flag) and her signature (into Documents' small copy).
/// Each has two tracks, one across and one down with its lift, as the canvas's nested layers had.
struct WelcomeLoopGhosts: View {
    let time: Double
    let sample: WelcomeLoopSample
    let scale: WelcomeLoopScale

    private typealias Places = WelcomeLoopGeometry

    var body: some View {
        ZStack(alignment: .topLeading) {
            let slot = combined(.slotGhost, .slotGhostLift)
            if slot.isShown {
                WelcomeLoopChosenChip(text: sample.agendaTimes[1], fontSize: 15, scale: scale)
                    .loopPiece(
                        around(Places.slotGhostCenter, width: Places.slotGhostWidth, height: 30), slot, scale: scale
                    )
            }
            let latex = combined(.latexGhost, .latexGhostLift)
            if latex.isShown {
                WelcomeLoopChosenChip(text: sample.options[1], fontSize: 12, scale: scale)
                    .fixedSize()
                    .loopPiece(around(Places.latexGhostCenter, width: 112, height: 24), latex, scale: scale)
            }
            let signature = combined(.signatureGhost, .signatureGhostShrink)
            if signature.isShown {
                let ink = Places.signatureThumbInk
                WelcomeLoopSignatureShape()
                    .stroke(Palette.ink, style: StrokeStyle(lineWidth: scale(2.6), lineCap: .round, lineJoin: .round))
                    .environment(\.layoutDirection, .leftToRight)
                    .scaleEffect(x: scale.isRightToLeft ? -1 : 1)
                    .loopPiece(
                        CGRect(origin: ink.origin, size: WelcomeLoopSignature.size), signature, anchor: .topLeading,
                        scale: scale
                    )
            }
        }
    }

    /// A ghost's place: across and fading from its first track, down and scaled from its second.
    private func combined(_ across: WelcomeLoopPart, _ down: WelcomeLoopPart) -> WelcomeLoopFrame {
        let first = WelcomeLoopTracks.frame(across, at: time)
        let second = WelcomeLoopTracks.frame(down, at: time)
        return WelcomeLoopFrame(
            dx: first.dx, dy: second.dy, scaleX: second.scaleX, scaleY: second.scaleY, opacity: first.opacity
        )
    }

    private func around(_ center: CGPoint, width: CGFloat, height: CGFloat) -> CGRect {
        CGRect(x: center.x - width / 2, y: center.y - height / 2, width: width, height: height)
    }
}
