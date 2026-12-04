//
//  ScoreRing.swift
//  BelloHub
//

import SwiftUI

/// Points out of the most a form can add, as a ring in the forms color (D163, F1): the answer's big one with "of 10"
/// under the number, and a small one at the end of a row. The part of the points she already had the time before is
/// gray, so what changed is the part in color. It moves with `MotionChange.number` and stands still with Reduce Motion;
/// decorative, because the words beside it say the same.
struct ScoreRing: View {
    let points: Int
    let most: Int
    /// The points of the answer before; nil when there is nothing to compare.
    var previous: Int?
    /// "of 10", under the number of a big ring.
    var caption: Text?
    var size = Size.large

    enum Size {
        case large, small
        /// Around a photo, with no number: the words under it say the points.
        case face

        var lineWidth: CGFloat {
            switch self {
            case .large: 8
            case .small: 4
            case .face: 3
            }
        }

        var font: TypographyToken { self == .large ? Typography.numeral : Typography.caption }
    }

    @Environment(\.motionPolicy) private var policy
    @Environment(\.layoutDirection) private var layoutDirection
    @ScaledMetric(relativeTo: .title2) private var largeSide: CGFloat = 92
    @ScaledMetric(relativeTo: .caption) private var smallSide: CGFloat = 40

    /// The side of the ring around a photo of 56 pt.
    static let faceSide: CGFloat = 68

    private var side: CGFloat {
        switch size {
        case .large: largeSide
        case .small: smallSide
        case .face: Self.faceSide
        }
    }

    var body: some View {
        let arcs = Arcs(points: points, previous: previous, most: most)
        ZStack {
            Circle().strokeBorder(Palette.hairline, lineWidth: size.lineWidth)
            arc(to: arcs.whole).foregroundStyle(Palette.ink2)
            arc(from: arcs.sharedEnd, to: arcs.scoreEnd).foregroundStyle(IconTile.Area.forms.icon)
            if size != .face { number }
        }
        .frame(width: side, height: side)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityHidden(true)
    }

    private var number: some View {
        VStack(spacing: 0) {
            Text(points, format: .number)
                .font(size.font)
                .foregroundStyle(Palette.ink)
            if let caption {
                caption.font(Typography.caption).foregroundStyle(Palette.ink2)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .padding(size.lineWidth + Spacing.xxs)
    }

    private func arc(from start: Double = 0, to end: Double) -> some View {
        Circle()
            .inset(by: size.lineWidth / 2)
            .trim(from: start, to: end)
            .stroke(style: StrokeStyle(lineWidth: size.lineWidth, lineCap: .butt))
            .rotationEffect(.degrees(-90))
            // It fills in the reading direction (counter-clockwise in Arabic).
            .scaleEffect(x: layoutDirection == .rightToLeft ? -1 : 1)
            .animation(MotionChange.animation(.number, policy: policy), value: end)
    }

    /// Where each part of the ring starts and ends, from 0 to 1.
    struct Arcs: Equatable {
        /// The gray part ends here: the points of before, or none.
        let whole: Double
        /// The colored part goes from here...
        let sharedEnd: Double
        /// ...to the points of now. Fewer points than before: all of it is in color, and the gray goes on after it.
        let scoreEnd: Double

        init(points: Int, previous: Int?, most: Int) {
            let top = Double(max(most, 1))
            let now = min(max(Double(points) / top, 0), 1)
            let before = previous.map { min(max(Double($0) / top, 0), 1) } ?? 0
            whole = before
            sharedEnd = before < now ? before : 0
            scoreEnd = now
        }
    }
}

#if DEBUG
#Preview {
    HStack(spacing: Spacing.lg) {
        ScoreRing(points: 6, most: 10, previous: 3, caption: Text(verbatim: "of 10"))
        ScoreRing(points: 2, most: 10, previous: 5, caption: Text(verbatim: "of 10"))
        ScoreRing(points: 7, most: 10, size: .small)
    }
    .padding()
    .background(Palette.bg)
}
#endif
