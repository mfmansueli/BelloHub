//
//  FillRing.swift
//  BelloHub
//

import SwiftUI

/// "3/7" in a small ring that fills as the fields do (D163, R5). It takes the color of the words around it, so it reads
/// on the orange button and on a quiet one. It moves with `MotionChange.number` and stands still with Reduce Motion;
/// decorative, because the button says the same in words.
struct FillRing: View {
    let filled: Int
    let total: Int

    @Environment(\.motionPolicy) private var policy
    @Environment(\.layoutDirection) private var layoutDirection
    @ScaledMetric(relativeTo: .caption) private var side: CGFloat = 40

    private static let lineWidth: CGFloat = 3

    private var share: Double { total == 0 ? 0 : min(Double(filled) / Double(total), 1) }

    var body: some View {
        ZStack {
            Circle().strokeBorder(.foreground.opacity(0.3), lineWidth: Self.lineWidth)
            Circle()
                .inset(by: Self.lineWidth / 2)
                .trim(from: 0, to: share)
                .stroke(.foreground, style: StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                // It fills in the reading direction (counter-clockwise in Arabic).
                .scaleEffect(x: layoutDirection == .rightToLeft ? -1 : 1)
                .animation(MotionChange.animation(.number, policy: policy), value: share)
            Text(verbatim: "\(filled)/\(total)")
                .font(Typography.caption)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(Spacing.xs)
        }
        .frame(width: side, height: side)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }
}

#if DEBUG
#Preview {
    FillRing(filled: 3, total: 7).padding()
}
#endif
