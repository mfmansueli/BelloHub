//
//  CountRing.swift
//  BelloHub
//

import SwiftUI

/// A count out of a total as a ring on the dark hero surface: an orange arc on a faint track, with the count in the
/// middle and a small word under it ("6 / free"). The arc is full at the total and empty at 0, where the number dims.
/// When it appears the arc draws in from empty while the number counts up to it (`Motion.Duration.gauge`, ease-out,
/// from `Motion.gaugeDelay`), and a later change moves there the same way; with Reduce Motion, or in UI tests, it
/// simply shows the value. It fills in the reading direction (counter-clockwise in Arabic). Hidden from VoiceOver:
/// the caller says the same in words beside it.
struct CountRing: View {
    let count: Int
    let total: Int
    let caption: Text

    @Environment(\.motionPolicy) private var policy
    @Environment(\.layoutDirection) private var layoutDirection
    @ScaledMetric(relativeTo: .title2) private var side: CGFloat = 76
    /// The count the face shows; animated from 0 on appear.
    @State private var shown = 0.0
    @State private var hasAppeared = false

    static let lineWidth: CGFloat = 7

    var body: some View {
        Face(
            count: hasAppeared || policy.allowsMovement ? shown : Double(count), total: total, caption: caption,
            mirrors: layoutDirection == .rightToLeft
        )
        .frame(width: side, height: side)
        .onAppear(perform: appear)
        .onChange(of: count) { _, new in
            withAnimation(policy.allowsMovement ? Motion.ease(Motion.Duration.gauge) : nil) { shown = Double(new) }
        }
        .accessibilityHidden(true)
    }

    private func appear() {
        guard !hasAppeared else { return }
        hasAppeared = true
        if policy.allowsMovement {
            withAnimation(Motion.ease(Motion.Duration.gauge).delay(Motion.gaugeDelay)) { shown = Double(count) }
        } else {
            shown = Double(count)
        }
    }

    /// How much of the ring is filled for `count` of `total`, from 0 to 1.
    static func fraction(count: Double, total: Int) -> Double {
        guard total > 0 else { return 0 }
        return min(max(count / Double(total), 0), 1)
    }
}

extension CountRing {
    /// The ring and its number at one moment of the count; animatable, so the arc and the digits move together.
    fileprivate struct Face: View, Animatable {
        var count: Double
        let total: Int
        let caption: Text
        let mirrors: Bool

        nonisolated var animatableData: Double {
            get { count }
            set { count = newValue }
        }

        var body: some View {
            let fraction = CountRing.fraction(count: count, total: total)
            let whole = Int(count.rounded())
            ZStack {
                Circle().stroke(HeroPalette.ringTrack, lineWidth: CountRing.lineWidth)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(
                        AngularGradient(
                            colors: [HeroPalette.ringStart, HeroPalette.ringEnd], center: .center,
                            startAngle: .zero, endAngle: .degrees(360 * max(fraction, 0.01))
                        ),
                        style: StrokeStyle(lineWidth: CountRing.lineWidth, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .scaleEffect(x: mirrors ? -1 : 1)
                VStack(spacing: 0) {
                    Text(whole, format: .number)
                        .font(Typography.numeral)
                        .foregroundStyle(whole == 0 ? HeroPalette.ink2 : HeroPalette.ink)
                    caption
                        .font(Typography.caption)
                        .foregroundStyle(HeroPalette.ink2)
                }
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(CountRing.lineWidth + Spacing.xxs)
            }
        }
    }
}

#Preview {
    HStack(spacing: Spacing.md) {
        CountRing(count: 10, total: 10, caption: Text(verbatim: "free"))
        CountRing(count: 6, total: 10, caption: Text(verbatim: "free"))
        CountRing(count: 0, total: 10, caption: Text(verbatim: "free"))
    }
    .padding()
    .background(HeroPalette.gradientStart)
}
