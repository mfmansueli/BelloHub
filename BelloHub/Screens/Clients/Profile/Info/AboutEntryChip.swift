//
//  AboutEntryChip.swift
//  BelloHub
//

import SwiftUI

/// One entry of a list on About ("Quiet music"): words in a thin outline, never a status color.
struct AboutEntryChip: View {
    let text: String

    var body: some View {
        Text(verbatim: text)
            .font(Typography.metaStrong)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.xs + Spacing.xxs)
            .background(Palette.surface, in: shape)
            .overlay { shape.strokeBorder(Palette.hairline) }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
    }
}
