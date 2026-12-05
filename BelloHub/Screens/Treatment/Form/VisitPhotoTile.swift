//
//  VisitPhotoTile.swift
//  BelloHub
//

import SwiftUI

/// The place of the before or the after photo (D163, R7): the photo with its word over it, or a dashed tile with the
/// camera and the same word, so the next step sits where the photo goes.
struct VisitPhotoTile: View {
    let kind: PhotoKind
    let data: Data?

    private static let dash: [CGFloat] = [6, 5]
    private static let emptyAspect: CGFloat = 1.5

    var body: some View {
        if let data {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay { DataImage(data: data) }
                .clipShape(shape)
                .overlay(alignment: .bottomLeading) { PhotoKindBadge(text: Text(kind.title)) }
        } else {
            VStack(spacing: Spacing.xs) {
                Image(icon: .camera).iconFont(24).foregroundStyle(Palette.ink).accessibilityHidden(true)
                Text(kind.title).font(Typography.metaStrong).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Spacing.sm)
            .frame(maxWidth: .infinity)
            .frame(minHeight: Spacing.gloveTarget)
            .aspectRatio(Self.emptyAspect, contentMode: .fill)
            .background(Palette.roundFill, in: shape)
            .overlay {
                shape.strokeBorder(Palette.fieldBorder, style: StrokeStyle(lineWidth: 1.5, dash: Self.dash))
            }
            .contentShape(shape)
        }
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: Radius.card, style: .continuous) }
}
