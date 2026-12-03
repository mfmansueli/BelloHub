//
//  TimelineMark.swift
//  BelloHub
//

import SwiftUI

/// The dot of a timeline row and the line that joins it to the next one. The one owner of both: the dated rows of the
/// record (`TimelineRow` with a day) and the line of fields of a visit (the same row with no date) draw it.
struct TimelineMark: View {
    let dot: TimelineDot
    let metrics: Metrics
    let isLast: Bool
    /// Level with the first line of the words, whatever their size.
    let dotTop: CGFloat

    /// How big the mark is: with a day beside it, or alone.
    struct Metrics: Equatable {
        let dot: CGFloat
        let line: CGFloat
        let column: CGFloat

        static let dated = Metrics(dot: 10, line: 1, column: 10)
        static let field = Metrics(dot: 12, line: 2, column: 22)
    }

    private static let halo: CGFloat = 5

    var body: some View {
        ZStack(alignment: .top) {
            if !isLast {
                Rectangle().fill(Palette.hairline)
                    .frame(width: metrics.line)
                    // Below the dot, so a ring stays empty over any background.
                    .padding(.top, dotTop + side + Spacing.xs)
            }
            mark.padding(.top, dotTop - (side - metrics.dot) / 2)
        }
        .frame(width: max(metrics.column, side))
        .accessibilityHidden(true)
    }

    private var side: CGFloat { dot == .add ? metrics.column : metrics.dot }

    @ViewBuilder
    private var mark: some View {
        if dot == .add {
            Image(icon: .plus)
                .scaledIconFont(side * 0.6, weight: .semibold)
                .foregroundStyle(dot.color)
                .frame(width: side, height: side)
                .background(Palette.roseWash, in: Circle())
        } else if let ring = dot.ring {
            Circle().strokeBorder(dot.color, lineWidth: ring).frame(width: side, height: side)
        } else {
            Circle().fill(dot.color).frame(width: side, height: side)
                .background {
                    if dot.hasHalo { Circle().fill(dot.color.opacity(0.25)).padding(-Self.halo) }
                }
        }
    }
}
