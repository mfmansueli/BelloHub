//
//  RangeBand.swift
//  BelloHub
//

import SwiftUI

/// Ranges side by side on one band (D163, F5), each with its name and its span. One under the other where a word would
/// not fit whole. The colors only tell neighbors apart: none says good or bad.
struct RangeBand: View {
    struct Segment: Hashable {
        let name: String
        let span: String
    }

    let segments: [Segment]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private static let gap: CGFloat = 3

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            column
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Self.gap) { cells(wrap: false) }
                column
            }
        }
    }

    private var column: some View {
        VStack(spacing: Self.gap) { cells(wrap: true) }
    }

    private func cells(wrap: Bool) -> some View {
        ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
            VStack(spacing: Spacing.xxs) {
                Text(verbatim: segment.name).font(Typography.footnoteStrong)
                Text(verbatim: segment.span).font(Typography.footnote)
            }
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: !wrap, vertical: true)
            .padding(.horizontal, Spacing.xs)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity)
            .background((index.isMultiple(of: 2) ? IconTile.Area.clients : IconTile.Area.forms).wash)
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.block, style: .continuous))
    }
}

#if DEBUG
#Preview {
    RangeBand(segments: [.init(name: "Low", span: "0–3"), .init(name: "High", span: "4–10")])
        .padding()
        .background(Palette.bg)
}
#endif
