//
//  LabelBadge.swift
//  BelloHub
//

import SwiftUI

/// One short word in a capsule of the status chip's size ("Pro", "Use", "Draft"): the tile colors of IconTile.Tint,
/// whose text and wash pairs are measured for contrast. It never truncates; a long word makes the
/// capsule wider, and the row's FlowLayout moves it to the next line.
struct LabelBadge: View {
    let text: Text
    var tint = IconTile.Tint.rose
    /// A lock before "Pro" where the tap asks for it.
    var icon: Icon?

    var body: some View {
        HStack(spacing: Spacing.xs) {
            if let icon { Image(icon: icon).font(Typography.caption).accessibilityHidden(true) }
            text
        }
            .font(Typography.caption)
            .foregroundStyle(tint.foreground)
            .padding(.horizontal, Spacing.row)
            .frame(minHeight: 26)
            .background(tint.background, in: Capsule())
            .fixedSize()
    }
}

#if DEBUG
#Preview {
    HStack {
        LabelBadge(text: Text(verbatim: "Pro"))
        LabelBadge(text: Text(verbatim: "Pro"), icon: .lock)
        LabelBadge(text: Text(verbatim: "1 response"), tint: .neutral)
    }
    .padding()
    .background(Palette.bg)
}
#endif
