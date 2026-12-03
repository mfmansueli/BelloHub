//
//  HeroSheen.swift
//  BelloHub
//

import SwiftUI

/// The highlight that crosses the hero once (docs/09-MOTION.md section 3.7): 34 % of its width, tilted 18 degrees,
/// white at 11 %, 1.5 s after a 0.55 s wait, with the same strength from edge to edge. The band is taller than the
/// card, so the tilt never shows its ends. At rest nothing is drawn.
struct HeroSheen: View {
    /// A new value makes it cross again (`EnvironmentValues.tabVisits`).
    let visit: Int

    @State private var crossedVisit: Int?
    @State private var isCrossing = false
    @State private var progress: CGFloat = 0

    static let width: CGFloat = 0.34
    static let tilt = Angle.degrees(-18)
    /// How much of the card's height the band stands out, above and below.
    static let overhang: CGFloat = 0.4

    var body: some View {
        GeometryReader { proxy in
            LinearGradient(
                colors: [.clear, .white.opacity(Motion.sheenPeakOpacity), .clear],
                startPoint: .leading, endPoint: .trailing
            )
            .frame(width: proxy.size.width * Self.width, height: proxy.size.height * (1 + 2 * Self.overhang))
            .rotationEffect(Self.tilt)
            .directionalOffset(
                x: proxy.size.width * Self.leadingEdge(progress: progress), y: -proxy.size.height * Self.overhang
            )
            .opacity(isCrossing ? 1 : 0)
        }
        .clipped()
        .task(id: visit) { await cross() }
    }

    /// Where the band's leading edge is, in card widths: from outside one side to outside the other.
    static func leadingEdge(progress: CGFloat) -> CGFloat {
        -0.5 + 1.7 * progress
    }

    /// Once per visit: coming back from a screen of the same tab, or from the background, does not play it again.
    private func cross() async {
        guard crossedVisit != visit else { return }
        try? await Task.sleep(for: .seconds(Motion.sheenDelay))
        guard !Task.isCancelled else { return }
        crossedVisit = visit
        isCrossing = true
        withAnimation(.easeInOut(duration: Motion.Duration.sheen)) {
            progress = 1
        } completion: {
            isCrossing = false
            progress = 0
        }
    }
}
