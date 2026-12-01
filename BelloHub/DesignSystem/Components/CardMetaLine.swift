//
//  CardMetaLine.swift
//  BelloHub
//

import SwiftUI

/// The first line of a card or a detail header: when or what kind ("Today, 10:30", "Visit · 12 Mar") in
/// `footnoteStrong` `ink2`, with a status chip at its end (D139a "card meta" level). The words and the chip share the
/// line only while both fit whole, the chip under the words otherwise (`LabelValueLayout`, ROW-1). The timeline's
/// visits and events, incidents, the visit's own header and Home's next-visit card each built this line by hand, in
/// three sizes; it is one line now. `color` is for a card on the hero surface, whose secondary ink is its own.
struct CardMetaLine<Leading: View, Trailing: View>: View {
    let text: Text
    var color = Palette.ink2
    /// On the words, for the UI tests ("visitDetail.day").
    var identifier: String?
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs) {
            HStack(spacing: Spacing.sm) {
                leading
                text
                    .font(Typography.footnoteStrong)
                    .foregroundStyle(color)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier(identifier ?? "")
            }
            trailing
        }
    }
}

extension CardMetaLine where Leading == EmptyView {
    init(
        text: Text, color: Color = Palette.ink2, identifier: String? = nil, @ViewBuilder trailing: () -> Trailing
    ) {
        self.init(text: text, color: color, identifier: identifier, leading: { EmptyView() }, trailing: trailing)
    }
}
