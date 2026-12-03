//
//  SegmentedProgress.swift
//  BelloHub
//

import SwiftUI

/// How far along something is, one segment for each step: done in the area's color, the one she is on in the action
/// color, the rest quiet. Decorative: the words beside it say the same ("Session 5 of 6"). Past `maxSegments` the
/// segments would be too thin to tell apart, so the bar is continuous.
struct SegmentedProgress: View {
    let done: Int
    /// The step she is on, from 1; nil when every step is done.
    var current: Int?
    let total: Int
    var area = IconTile.Area.clients

    static let maxSegments = 12
    private static let height: CGFloat = 6

    var body: some View {
        Group {
            if total <= Self.maxSegments {
                HStack(spacing: Spacing.xs) {
                    ForEach(1...max(total, 1), id: \.self) { step in
                        Capsule().fill(color(of: step)).frame(height: Self.height)
                    }
                }
            } else {
                continuous
            }
        }
        .accessibilityHidden(true)
    }

    private var continuous: some View {
        GeometryReader { geometry in
            Capsule().fill(Palette.fieldBorder)
                .overlay(alignment: .leading) {
                    Capsule().fill(Self.mark(of: area)).frame(width: geometry.size.width * Self.share(done, of: total))
                }
        }
        .frame(height: Self.height)
    }

    private func color(of step: Int) -> Color {
        if step <= done { return Self.mark(of: area) }
        return step == current ? Palette.action : Palette.hairline
    }

    private static func mark(of area: IconTile.Area) -> Color { area.icon }

    static func share(_ done: Int, of total: Int) -> Double {
        total > 0 ? min(1, max(0, Double(done) / Double(total))) : 0
    }
}

#if DEBUG
#Preview {
    VStack(spacing: Spacing.md) {
        SegmentedProgress(done: 4, current: 5, total: 6)
        SegmentedProgress(done: 6, total: 6)
        SegmentedProgress(done: 9, current: 10, total: 30)
    }
    .padding()
    .background(Palette.bg)
}
#endif
