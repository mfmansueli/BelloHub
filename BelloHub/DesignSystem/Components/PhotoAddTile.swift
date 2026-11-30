//
//  PhotoAddTile.swift
//  BelloHub
//

import SwiftUI

/// A dashed tile that adds a photo ("Take photo", "Library"), the size of a photo tile beside the photos it adds to.
/// Its width grows with the text size so a word never splits inside it ("aufneh-men" in German at the larger sizes,
/// owner 2026-11-30), and at the accessibility sizes it becomes a full-width row (icon, then the words), since no tile
/// beside a photo can hold them (D139e). Every place that adds a photo uses this tile.
struct PhotoAddTile: View {
    let icon: Icon
    let title: Text

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// A photo tile's width at the default size; the words' room grows with them.
    @ScaledMetric(relativeTo: .footnote) private var width: CGFloat = PhotoAddTile.tileWidth

    /// The photo tiles' size the add tile matches at the default text size.
    static let tileWidth: CGFloat = 96
    static let tileHeight: CGFloat = 120

    /// At the accessibility sizes the tile is a row: the screen stacks the rows under the photos.
    static func isRow(_ size: DynamicTypeSize) -> Bool { size.isAccessibilitySize }

    var body: some View {
        Group {
            if Self.isRow(dynamicTypeSize) {
                HStack(spacing: Spacing.row) {
                    Image(icon: icon).font(Typography.bodyStrong).accessibilityHidden(true)
                    title.font(Typography.bodyStrong).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            } else {
                VStack(spacing: Spacing.xs) {
                    Image(icon: icon).font(Typography.bodyStrong).accessibilityHidden(true)
                    title.font(Typography.footnoteStrong).multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Spacing.xs)
                .frame(width: max(Self.tileWidth, width))
                .frame(minHeight: Self.tileHeight)
            }
        }
        .foregroundStyle(Palette.roseText)
        .background(
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .strokeBorder(Palette.ink3, style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
        )
        .contentShape(Rectangle())
    }
}

#if DEBUG
#Preview {
    HStack(alignment: .top) {
        PhotoAddTile(icon: .camera, title: Text("treatmentFlow.photos.take"))
        PhotoAddTile(icon: .image, title: Text("visitForm.photos.gallery"))
    }
    .padding()
    .background(Palette.bg)
}
#endif
