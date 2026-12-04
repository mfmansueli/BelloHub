//
//  NumberBadge.swift
//  BelloHub
//

import SwiftUI

/// The number of a row in a list that has an order (the questions of a form): a small circle in the forms' color that
/// grows with the text, and into a capsule for a longer number.
struct NumberBadge: View {
    let number: Int
    @ScaledMetric(relativeTo: .footnote) private var side: CGFloat = 28

    var body: some View {
        Text(number, format: .number)
            .font(Typography.footnoteStrong)
            .foregroundStyle(IconTile.Area.forms.icon)
            .padding(.horizontal, Spacing.xs)
            .frame(minWidth: side, minHeight: side)
            .background(IconTile.Area.forms.wash, in: Capsule())
            .fixedSize()
    }
}

#if DEBUG
#Preview {
    HStack {
        NumberBadge(number: 1)
        NumberBadge(number: 12)
    }
    .padding()
    .background(Palette.bg)
}
#endif
