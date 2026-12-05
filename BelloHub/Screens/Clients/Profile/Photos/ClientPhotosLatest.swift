//
//  ClientPhotosLatest.swift
//  BelloHub
//

import SwiftUI

/// Her latest before and after, the first thing in Photos (P1): side by side, each named under it by its kind and day;
/// one under the other at the accessibility sizes.
struct ClientPhotosLatest: View {
    let photos: [Photo]
    let caption: (Photo) -> String
    let tile: (Photo, CGFloat) -> RecordPhotoTile

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.row))
            : AnyLayout(HStackLayout(alignment: .top, spacing: Spacing.sm))
        layout {
            ForEach(photos) { photo in
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    tile(photo, RecordPhotoTile.pairAspect)
                    Text(spoken: caption(photo), locale: locale)
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        // The tile above already says both.
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos.latest")
    }
}
